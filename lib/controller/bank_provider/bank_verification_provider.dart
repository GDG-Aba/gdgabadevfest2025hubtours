import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bank_verification_provider.g.dart';

/// Model for bank data from the API
class BankData {
  final String bankUrl;
  final String name;
  final String code;

  BankData({required this.name, required this.code, required this.bankUrl});

  factory BankData.fromJson(Map<String, dynamic> json) {
    return BankData(
      name: json['bankName'] ?? '',
      code: json['bankCode'] ?? '',
      bankUrl: json['bankUrl'] ?? '',
    );
  }
}

/// Model for account verification response
class AccountVerificationResult {
  final bool isSuccess;
  final String? accountName;
  final String? errorMessage;

  AccountVerificationResult({
    required this.isSuccess,
    this.accountName,
    this.errorMessage,
  });

  factory AccountVerificationResult.success(String accountName) {
    return AccountVerificationResult(isSuccess: true, accountName: accountName);
  }

  factory AccountVerificationResult.error(String message) {
    return AccountVerificationResult(isSuccess: false, errorMessage: message);
  }
}

/// Provider to fetch the list of banks from the API
@riverpod
Future<List<BankData>> bankList(BankListRef ref) async {
  final dio = Dio();

  try {
    final response = await dio.get('https://maxplug.xyz/bank.json?v1.1.2');
    // final List<dynamic> banksJson = response.data as List<dynamic>;
    // print('Bank List Response:');
    // print(response.data);

    // Parse the response structure which is a Map with a 'data' key
    if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
      final Map<String, dynamic> responseMap = response.data;
      if (responseMap.containsKey('data') && responseMap['data'] is List) {
        final List<dynamic> banksJson = responseMap['data'];
        return banksJson.map((json) => BankData.fromJson(json)).toList();
      }
    }
    throw Exception('Failed to load banks: Invalid data structure received.');

    // return banksJson
    //     .map((json) => BankData.fromJson(json as Map<String, dynamic>))
    //     .toList();
  } on DioException catch (e) {
    throw Exception('Failed to load banks: ${e.message}');
  } catch (e) {
    throw Exception('Unexpected error loading banks: $e');
  }
}

/// Notifier for managing account verification state
@riverpod
class AccountVerification extends _$AccountVerification {
  static const String _verifyUrl = 'https://maxplug.xyz/app/verify-account';

  @override
  AccountVerificationResult? build() {
    return null;
  }

  /// Verifies account number with the selected bank
  Future<void> verifyAccount({
    required String bankCode,
    required String accountNumber,
  }) async {
    // print('verifyAccount CALLED');
    // print(bankCode);
    // print(accountNumber);
    // Reset state to show loading
    state = null;

    final dio = ref.read(apiServiceProvider);

    final payload = {'bankCode': bankCode, 'accountNumber': accountNumber};

    try {
      final response = await dio.post(_verifyUrl, data: payload);
      final data = response.data;
      print('data');
      print(data);

      if (data['status'] == 'success') {
        state = AccountVerificationResult.success(
          data['accountName'] as String,
        );
      } else {
        state = AccountVerificationResult.error(
          data['message'] ?? 'Verification failed',
        );
      }
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          e.message ??
          'Failed to verify account';
      state = AccountVerificationResult.error(errorMsg);
    } catch (e) {
      state = AccountVerificationResult.error(
        'An unexpected error occurred: $e',
      );
    }
  }

  /// Resets the verification state
  void reset() {
    state = null;
  }
}
