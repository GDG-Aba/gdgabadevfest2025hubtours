// lib/controller/dashboard_provider.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
part 'dashboard_provider.g.dart';

@Riverpod(keepAlive: true)
class DashboardNotifier extends _$DashboardNotifier {
  final storage = const FlutterSecureStorage();

  @override
  Future<DashboardData> build() async {
    final dio = ref.read(apiServiceProvider);

    try {
      final response = await dio.get(
        'https://maxplug.xyz/app/account/dashboard',
      );

      return DashboardData.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to load dashboard data',
      );
    } catch (e) {
      throw Exception('An unknown error occurred');
    }
  }
}

final apiServiceProvider = Provider((ref) {
  final storage = const FlutterSecureStorage();
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        print('INTERCEPTOR: Adding auth token to request');
        print('Request: ${options.method} ${options.path}');

        final token = await storage.read(key: 'auth_token');

        if (token != null && token.isNotEmpty) {
          print('Token found: ${token.substring(0, 20)}...');
          options.headers['Authorization'] = 'Bearer $token';
        } else {
          print('No auth token found - request will proceed without token');
          // Don't redirect here - let the server respond with 401 if needed
        }

        // CRITICAL: Always call next() to continue the request
        return handler.next(options);
      },

      onResponse: (response, handler) {
        print(
          'Response: ${response.statusCode} from ${response.requestOptions.path}',
        );
        // Continue with the response
        return handler.next(response);
      },

      onError: (DioException e, handler) async {
        final statusCode = e.response?.statusCode;
        final path = e.requestOptions.path;

        print('❌ ERROR INTERCEPTOR: Status $statusCode on $path');
        print('❌ Error Type: ${e.type}');
        print('❌ Error Message: ${e.message}');

        // CRITICAL: Only handle authentication errors (401, 403)
        // All other errors should pass through to the calling code
        if (statusCode == 401 || statusCode == 403) {
          print('🚨 AUTHENTICATION ERROR DETECTED');
          print('🔓 Clearing invalid/expired token');

          // Delete the invalid token
          await storage.delete(key: 'auth_token');
          await storage.delete(key: 'access_token');
          await storage.delete(key: 'refresh_token');

          // Navigate to login screen
          try {
            ref.read(routerProvider).pushReplacementNamed(loginScreen);
            print('🔄 Redirected to login screen');
          } catch (e) {
            print('⚠️ Could not redirect to login: $e');
          }

          // Reject the request with the error
          return handler.reject(e);
        }
        // For validation errors (400, 422), just pass them through
        else if (statusCode == 400 || statusCode == 422) {
          print('VALIDATION ERROR - Passing to calling code');
          print('Validation Details: ${e.response?.data}');

          // CRITICAL: Pass the error to the calling code
          // This allows your UI to handle validation errors properly
          return handler.next(e);
        }
        // For all other errors (404, 500, network errors, etc.)
        else {
          print('OTHER ERROR ($statusCode) - Passing to calling code');

          // Pass error to calling code
          return handler.next(e);
        }
      },
    ),
  );

  return dio;
});
