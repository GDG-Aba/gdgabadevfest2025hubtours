import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/fund_wallet_provider/fund_wallet_model.dart';
import 'package:maxplug/storage/remote/secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fund_wallet_provider.g.dart';

const String createStaticAccount = 'https://maxplug.xyz/app/generate/account';
const String createDynamicAccount = 'https://maxplug.xyz/app/generate/account';

// Model for Dynamic Account Response
class DynamicAccountModel {
  final String status;
  final String message;
  final DynamicAccountDetails account;

  DynamicAccountModel({
    required this.status,
    required this.message,
    required this.account,
  });

  factory DynamicAccountModel.fromJson(Map<String, dynamic> json) {
    return DynamicAccountModel(
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      account: DynamicAccountDetails.fromJson(json['account'] ?? {}),
    );
  }
}

class DynamicAccountDetails {
  final String name;
  final String accountName;
  final String number;
  final String note;

  DynamicAccountDetails({
    required this.name,
    required this.accountName,
    required this.number,
    required this.note,
  });

  factory DynamicAccountDetails.fromJson(Map<String, dynamic> json) {
    return DynamicAccountDetails(
      name: json['name'] ?? '',
      accountName: json['account_name'] ?? '',
      number: json['number'] ?? '',
      note: json['note'] ?? '',
    );
  }
}

// Static Account Provider (existing)
@Riverpod()
class AccountDetailsNotifier extends _$AccountDetailsNotifier {
  @override
  Future<AccountDetailsModel> build() async {
    final dio = ref.read(apiServiceProvider);
    final storage = ref.read(secureStorageProvider);

    try {
      final response = await dio.post(createStaticAccount);
      print('Account Details API Response:');
      print(response.data['account']);

      // 1. Parse the account details (number and bankName) from the API
      AccountDetailsModel modelFromApi = AccountDetailsModel.fromJson(
        response.data,
      );

      // 2. Retrieve the username from local storage
      final storedUsername = await storage.read(key: 'username');

      // 3. Update the model with the stored username
      return modelFromApi.copyWith(accountName: storedUsername);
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

// Dynamic Account Provider (new)
@riverpod
class DynamicAccountNotifier extends _$DynamicAccountNotifier {
  @override
  Future<DynamicAccountModel?> build() async {
    // Initial state is null, user hasn't generated account yet
    return null;
  }

  // Method to generate dynamic account with amount
  Future<void> generateDynamicAccount(double amount) async {
    // Set loading state
    state = const AsyncValue.loading();

    final dio = ref.read(apiServiceProvider);

    try {
      final response = await dio.post(
        createDynamicAccount,
        data: {'amount': amount},
      );

      print('Dynamic Account API Response:');
      print(response.data);

      // Parse the response
      final dynamicAccount = DynamicAccountModel.fromJson(response.data);

      // Update state with the generated account
      state = AsyncValue.data(dynamicAccount);
    } on DioException catch (e) {
      String errorMessage = 'Failed to generate dynamic account';

      if (e.response?.statusCode == 401) {
        errorMessage = 'Unauthorized. Please login again.';
      } else if (e.response?.data != null &&
          e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout. Please check your internet.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Request timeout. Please try again.';
      }

      state = AsyncValue.error(errorMessage, StackTrace.current);
      throw Exception(errorMessage);
    } catch (e) {
      final errorMessage = 'An unexpected error occurred: $e';
      state = AsyncValue.error(errorMessage, StackTrace.current);
      throw Exception(errorMessage);
    }
  }

  // Method to reset the dynamic account
  void reset() {
    state = const AsyncValue.data(null);
  }
}
