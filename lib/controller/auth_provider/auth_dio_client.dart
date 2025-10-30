// ignore_for_file: constant_identifier_names

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_dio_client.g.dart';

// --- Global Constants for Secure Storage Keys ---
const String ACCESS_TOKEN_KEY = 'access_token';
const String REFRESH_TOKEN_KEY = 'refresh_token';

// --- AuthInterceptor: Handles token injection and refreshing ---

class AuthInterceptor extends Interceptor {
  final Dio dio;
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  AuthInterceptor(this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await storage.read(key: ACCESS_TOKEN_KEY);

    // Attach the access token to the request header if it exists
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    return super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Check if the error is a 401 Unauthorized error
    print('401 ERROR OCCURED');
    if (err.response?.statusCode == 401) {
      final oldRefreshToken = await storage.read(key: REFRESH_TOKEN_KEY);

      // 1. Check for Refresh Token
      if (oldRefreshToken == null) {
        // If refresh token is missing, we can't refresh. Log out user or proceed with error.
        return handler.reject(err);
      }

      try {
        // 2. Attempt to refresh the token
        final refreshResponse = await dio.post(
          'http://127.0.0.1:8000/api/token/refresh', // <-- UPDATE THIS URL
          data: {'refresh': oldRefreshToken},
          options: Options(
            // Ensure the refresh request does NOT use this interceptor to avoid loops
            headers: {'Authorization': null},
          ),
        );

        final newAccessToken = refreshResponse.data['access'];
        final newRefreshToken = refreshResponse.data['refresh'];

        // 3. Save the new tokens
        await storage.write(key: ACCESS_TOKEN_KEY, value: newAccessToken);
        await storage.write(key: REFRESH_TOKEN_KEY, value: newRefreshToken);
        print('Tokens refreshed successfully.');

        // 4. Retry the original request with the new access token
        final requestOptions = err.response!.requestOptions;
        requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        // Re-run the request
        final response = await dio.fetch(requestOptions);

        // Resolve the original request with the new successful response
        return handler.resolve(response);
      } on DioException catch (e) {
        // Refresh failed (e.g., refresh token is expired/invalid)
        print('Token refresh failed: ${e.response?.statusCode}');
        // TODO: Optionally clear tokens and force user logout/re-login here
        await storage.delete(key: ACCESS_TOKEN_KEY);
        await storage.delete(key: REFRESH_TOKEN_KEY);
        return handler.reject(err); // Reject the original request error
      }
    }

    // For all other errors, proceed as normal
    return handler.reject(err);
  }
}

// --- Riverpod Provider for the Authenticated Dio Instance ---

@Riverpod(keepAlive: true)
Dio authenticatedDio(AuthenticatedDioRef ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000/',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  // Add the custom interceptor to the Dio instance
  dio.interceptors.add(AuthInterceptor(dio));

  return dio;
}
