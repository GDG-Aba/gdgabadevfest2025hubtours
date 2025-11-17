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

      // Parse the JSON response into your data model
      return DashboardData.fromJson(response.data);
    } on DioException catch (e) {
      // Re-throw the exception to be handled by the FutureProvider
      throw Exception(
        e.response?.data['message'] ?? 'Failed to load dashboard data',
      );
    } catch (e) {
      throw Exception('An unknown error occurred');
    }
  }
}

final apiServiceProvider = Provider((ref) {
  // final dio = Dio();
  final storage = const FlutterSecureStorage();
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(
        seconds: 30,
      ), // timeout for establishing connection
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        print('INTERCEPTOR CALLED TO ADD TOKEN TO HEADER');
        final token = await storage.read(key: 'auth_token');

        if (token != null) {
          print('token: $token');
          options.headers['Authorization'] = 'Bearer $token';
        } else {
          // Token missing → Redirect immediately
          ref.read(routerProvider).pushReplacementNamed(loginScreen);
        }

        return handler.next(options);
      },

      onError: (DioException e, handler) async {
        // Detect invalid or expired token
        if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
          print("TOKEN INVALID OR EXPIRED");

          // Delete the old token
          await storage.delete(key: 'auth_token');

          // If you want to redirect to biometric screen:
          // ref.read(routerProvider).pushReplacementNamed(faceIdScreen);

          // Otherwise redirect to login:
          ref.read(routerProvider).pushReplacementNamed(loginScreen);

          // You can also stop the failed request here:
          return;
        }

        // If error is not auth-related → continue normally
        return handler.next(e);
      },
    ),
  );
  return dio;
});
