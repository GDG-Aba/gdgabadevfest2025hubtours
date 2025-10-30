import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/controller/dashboard_provider/referral_data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
part 'referral_provider.g.dart';

@riverpod
Future<ReferralData> referralNotifier(Ref ref) async {
  print('referralNotifier function CALLED');
  final dio = ref.read(apiServiceProvider);
  // final response = await dio.get('https://maxplug.xyz/app/account/referral');
  // print('response');
  // print(response);

  try {
    final response = await dio.get('https://maxplug.xyz/app/account/referral');
    print('response');
    // print(response.data);
    return ReferralData.fromJson(response.data);
  } on DioException catch (e) {
    throw Exception(
      e.response?.data['message'] ?? 'Failed to load referral data',
    );
  } catch (e) {
    print(e);
    throw Exception('An unknown error occurred');
  }
}

final apiServiceProvider = Provider((ref) {
  final dio = Dio();
  // final loginNotifier = ref.read(loginNotifierProvider.notifier);
  final storage = const FlutterSecureStorage();

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ),
  );
  return dio;
});
