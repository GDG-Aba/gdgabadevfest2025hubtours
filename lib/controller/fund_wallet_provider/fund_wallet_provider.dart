import 'package:dio/dio.dart';
// Assuming your storage provider is named secureStorageProvider
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/fund_wallet_provider/fund_wallet_model.dart';
import 'package:maxplug/storage/remote/secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fund_wallet_provider.g.dart';

// const String getAccountDetailsUrl =
//     'https://maxplug.xyz/app/get-account-details';
const String createStaticAccount = 'https://maxplug.xyz/app/generate/account';

@Riverpod()
class AccountDetailsNotifier extends _$AccountDetailsNotifier {
  @override
  Future<AccountDetailsModel> build() async {
    final dio = ref.read(apiServiceProvider);
    final storage = ref.read(secureStorageProvider);

    try {
      // final token = await storage.read(key: 'auth_token');
      final response = await dio.post(createStaticAccount);
      print('Account Details API Response:');
      print(response.data['account']);

      // 1. Parse the account details (number and bankName) from the API
      AccountDetailsModel modelFromApi = AccountDetailsModel.fromJson(
        response.data,
      );

      // 2. Retrieve the username from local storage
      // final storedMaxPlugAccountName = await storage.read(
      //   key: 'maxplugbankaccountname',
      // );
      final storedUsername = await storage.read(key: 'username');

      // 3. Update the model with the stored username
      return modelFromApi.copyWith(accountName: storedUsername);
      // return modelFromApi.copyWith(
      //   accountName: storedMaxPlugAccountName ?? storedUsername,
      // );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return AccountDetailsModel(
          number: 'Unavailable',
          accountName: 'Unavailable',
          bankName: 'Unavailable',
        );
      }
      throw Exception(
        e.response?.data['message'] ??
            'Failed to fetch account details: Network Error',
      );
    } catch (e) {
      throw Exception('An unexpected error occurred during initial load: $e');
    }
  }
}
