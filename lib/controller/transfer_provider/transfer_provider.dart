import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';

class BankModel {
  final String name;
  final String code;
  final String icon;
  final String bgUrl;

  BankModel({
    required this.name,
    required this.code,
    required this.icon,
    required this.bgUrl,
  });

  factory BankModel.fromJson(Map<String, dynamic> json) {
    return BankModel(
      name: json['bankName'] ?? '',
      code: json['bankCode'] ?? '',
      icon: json['bankUrl'] ?? '',
      bgUrl: json['bgUrl'] ?? '',
    );
  }
}

class TransactionResponse {
  final String status;
  final String message;
  final String? accountName;
  final double? amount;
  final String? bankName;

  TransactionResponse({
    required this.status,
    required this.message,
    this.accountName,
    this.amount,
    this.bankName,
  });

  factory TransactionResponse.fromTransferSuccess(
    Map<String, dynamic> json,
    double amount,
    String bankName,
    String accountName,
  ) {
    return TransactionResponse(
      status: json['status'] ?? 'failed',
      message: json['message'] ?? 'Transfer successful.',
      amount: amount,
      bankName: bankName,
      accountName: accountName,
    );
  }

  factory TransactionResponse.fromTransferFailure(Map<String, dynamic> json) {
    return TransactionResponse(
      status: json['status'] ?? 'failed',
      message: json['message'] ?? 'Transfer failed due to an unknown error.',
    );
  }
}

// --- State & Provider ---

class TransferState {
  final String? verifiedAccountName;
  final bool isVerifying;
  final String? verificationError;
  final bool isTransferring;

  TransferState({
    this.verifiedAccountName,
    this.isVerifying = false,
    this.verificationError,
    this.isTransferring = false,
  });

  TransferState copyWith({
    String? verifiedAccountName,
    bool? isVerifying,
    String? verificationError,
    bool? isTransferring,
  }) {
    return TransferState(
      verifiedAccountName: verifiedAccountName,
      isVerifying: isVerifying ?? this.isVerifying,
      verificationError: verificationError,
      isTransferring: isTransferring ?? this.isTransferring,
    );
  }
}

final transferProvider = StateNotifierProvider<TransferNotifier, TransferState>(
  (ref) {
    // final dio = ref.read(apiServiceProvider);
    return TransferNotifier(ref);
  },
);

// Provider for fetching and caching the bank list
final bankListProvider = FutureProvider.autoDispose<List<BankModel>>((
  ref,
) async {
  print('bankListProvider CALLED');
  try {
    // Use the custom Dio instance from apiServiceProvider
    final dio = ref.read(apiServiceProvider);
    final response = await dio.get('https://maxplug.xyz/bank.json?v1.1.2');
    print('Bank List Response:');
    print(response.data);

    // Parse the response structure which is a Map with a 'data' key
    if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
      final Map<String, dynamic> responseMap = response.data;
      if (responseMap.containsKey('data') && responseMap['data'] is List) {
        final List<dynamic> jsonList = responseMap['data'];
        return jsonList.map((json) => BankModel.fromJson(json)).toList();
      }
    }

    throw Exception('Failed to load banks: Invalid data structure received.');
  } on DioException catch (e) {
    throw Exception('Network Error: Failed to fetch banks. ${e.message}');
  } catch (e) {
    throw Exception('An unexpected error occurred while loading banks.');
  }
});

class TransferNotifier extends StateNotifier<TransferState> {
  final Ref ref;

  TransferNotifier(this.ref) : super(TransferState());

  void resetState() {
    state = TransferState();
  }

  // --- Account Verification ---
  Future<void> verifyAccount({
    required String bankCode,
    required String accountNumber,
  }) async {
    print('verifyAccount CALLED');
    print('Bank Code: $bankCode');
    print('Account Number: $accountNumber');
    final dio = ref.read(apiServiceProvider);

    state = state.copyWith(
      isVerifying: true,
      verificationError: null,
      verifiedAccountName: null,
    );

    try {
      const url = 'https://maxplug.xyz/app/verify-account';
      final body = {"bankCode": bankCode, "accountNumber": accountNumber};

      final response = await dio.post(url, data: body);
      print('Verification Response:');
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      if (response.statusCode == 200 && jsonResponse?['status'] == 'success') {
        state = state.copyWith(
          isVerifying: false,
          verifiedAccountName: jsonResponse!['accountName'] as String?,
          verificationError: null,
        );
      } else {
        state = state.copyWith(
          isVerifying: false,
          verifiedAccountName: null,
          verificationError:
              jsonResponse?['message'] ?? 'Account verification failed.',
        );
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['message'] ?? e.message;
      state = state.copyWith(
        isVerifying: false,
        verifiedAccountName: null,
        verificationError: 'Verification Error: $errorMsg',
      );
    } catch (e) {
      state = state.copyWith(
        isVerifying: false,
        verifiedAccountName: null,
        verificationError: 'An unknown error occurred.',
      );
    }
  }

  // --- Fund Transfer ---
  Future<TransactionResponse> fundTransfer({
    required String bankCode,
    required String accountNumber,
    required double amount,
    required String bankName,
    required String accountName,
  }) async {  
    print('fundTransfer CALLED');
    print('Amount: $amount, Bank: $bankName, Account: $accountNumber');
    final dio = ref.read(apiServiceProvider);

    state = state.copyWith(isTransferring: true);

    try {
      print('transferType: wallet_to_bank');
      print('source: main_wallet');
      print('amount: $amount');
      print('bankCode: $bankCode');
      print('accountNumber: $accountNumber');
      const url = 'https://maxplug.xyz/app/fund-transfer';
      final body = {
        "transferType": "wallet_to_bank",
        "source": "main_wallet",
        "amount": amount,
        "bankCode": bankCode,
        "accountNumber": accountNumber,
      };

      final response = await dio.post(url, data: body);
      print('Transfer Response:');
      print(response);
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      state = state.copyWith(isTransferring: false);

      if (response.statusCode == 200 && jsonResponse?['status'] == 'success') {
        return TransactionResponse.fromTransferSuccess(
          jsonResponse!,
          amount,
          bankName,
          accountName,
        );
      } else {
        return TransactionResponse.fromTransferFailure(jsonResponse ?? {});
      }
    } on DioException catch (e) {
      state = state.copyWith(isTransferring: false);
      print('e.response');
      print(e.response);
      final errorMsg = e.response?.data?['message'] ?? e.message;
      return TransactionResponse(
        status: 'failed',
        message: 'Transfer failed. Error: $errorMsg',
      );
    } catch (e) {
      state = state.copyWith(isTransferring: false);
      return TransactionResponse(
        status: 'failed',
        message: 'An unknown error prevented the transfer.',
      );
    }
  }
}
