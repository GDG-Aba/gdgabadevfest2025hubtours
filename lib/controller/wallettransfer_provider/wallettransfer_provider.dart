import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';

// --- Models ---

class WalletUserInfo {
  final String fullName;
  final String phoneNumber;
  final String email;

  WalletUserInfo({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
  });

  factory WalletUserInfo.fromJson(Map<String, dynamic> json) {
    return WalletUserInfo(
      fullName: json['fullName'] ?? json['accountName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class WalletTransferResponse {
  final String status;
  final String message;
  final double? amount;
  final String? recipientName;
  final String? recipientEmail;

  WalletTransferResponse({
    required this.status,
    required this.message,
    this.amount,
    this.recipientName,
    this.recipientEmail,
  });

  factory WalletTransferResponse.success({
    required Map<String, dynamic> json,
    required double amount,
    required String recipientName,
    required String recipientEmail,
  }) {
    return WalletTransferResponse(
      status: json['status'] ?? 'success',
      message: json['message'] ?? 'Transfer successful',
      amount: amount,
      recipientName: recipientName,
      recipientEmail: recipientEmail,
    );
  }

  factory WalletTransferResponse.failure(Map<String, dynamic> json) {
    return WalletTransferResponse(
      status: json['status'] ?? 'failed',
      message: json['message'] ?? 'Transfer failed',
    );
  }
}

// --- State ---

class WalletTransferState {
  final WalletUserInfo? verifiedUser;
  final bool isVerifying;
  final String? verificationError;
  final bool isTransferring;

  WalletTransferState({
    this.verifiedUser,
    this.isVerifying = false,
    this.verificationError,
    this.isTransferring = false,
  });

  WalletTransferState copyWith({
    WalletUserInfo? verifiedUser,
    bool? isVerifying,
    String? verificationError,
    bool? isTransferring,
  }) {
    return WalletTransferState(
      verifiedUser: verifiedUser,
      isVerifying: isVerifying ?? this.isVerifying,
      verificationError: verificationError,
      isTransferring: isTransferring ?? this.isTransferring,
    );
  }
}

// --- Provider ---

final walletTransferProvider =
    StateNotifierProvider<WalletTransferNotifier, WalletTransferState>((ref) {
      return WalletTransferNotifier(ref);
    });

// --- Notifier ---

class WalletTransferNotifier extends StateNotifier<WalletTransferState> {
  final Ref ref;
  // final Dio _dio;

  WalletTransferNotifier(this.ref) : super(WalletTransferState());

  void resetState() {
    state = WalletTransferState();
  }

  // Verify wallet user by email
  Future<void> verifyWalletUser(String email) async {
    if (email.trim().isEmpty) {
      state = state.copyWith(
        verificationError: 'Please enter an email address',
        verifiedUser: null,
      );
      return;
    }

    print('verifyWalletUser CALLED');
    print('Email: $email');

    state = state.copyWith(
      isVerifying: true,
      verificationError: null,
      verifiedUser: null,
    );
    final dio = ref.read(apiServiceProvider);

    try {
      const url = 'https://maxplug.xyz/app/verify-account';

      // Send as query parameter for GET request
      final response = await dio.get(
        url,
        queryParameters: {'email': email.trim()},
      );

      print('Verification Response:');
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      if (response.statusCode == 200 && jsonResponse?['status'] == 'success') {
        final userInfo = WalletUserInfo.fromJson(
          jsonResponse!['data'] ?? jsonResponse,
        );

        state = state.copyWith(
          isVerifying: false,
          verifiedUser: userInfo,
          verificationError: null,
        );
      } else {
        state = state.copyWith(
          isVerifying: false,
          verifiedUser: null,
          verificationError: jsonResponse?['message'] ?? 'User not found',
        );
      }
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['message'] ?? e.message ?? 'Verification failed';
      state = state.copyWith(
        isVerifying: false,
        verifiedUser: null,
        verificationError: errorMsg,
      );
    } catch (e) {
      state = state.copyWith(
        isVerifying: false,
        verifiedUser: null,
        verificationError: 'An unknown error occurred',
      );
    }
  }

  // Perform wallet-to-wallet transfer
  Future<WalletTransferResponse> transferToWallet({
    required String recipientEmail,
    required double amount,
    String? narration,
  }) async {
    print('transferToWallet CALLED');
    print('Amount: $amount, Recipient: $recipientEmail');

    state = state.copyWith(isTransferring: true);

    try {
      const url = 'https://maxplug.xyz/app/fund-transfer';
      final body = {
        "transferType": "wallet_to_wallet",
        "source": "main_wallet",
        "amount": amount,
        "recipientEmail": recipientEmail,
        if (narration != null && narration.isNotEmpty) "narration": narration,
      };

      print('body');
      print(body);

      final dio = ref.read(apiServiceProvider);
      final response = await dio.post(url, data: body);
      print('Transfer Response:');
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      state = state.copyWith(isTransferring: false);

      if (response.statusCode == 200 && jsonResponse?['status'] == 'success') {
        return WalletTransferResponse.success(
          json: jsonResponse!,
          amount: amount,
          recipientName: state.verifiedUser?.fullName ?? 'Unknown',
          recipientEmail: recipientEmail,
        );
      } else {
        return WalletTransferResponse.failure(jsonResponse ?? {});
      }
    } on DioException catch (e) {
      state = state.copyWith(isTransferring: false);
      final errorMsg =
          e.response?.data?['message'] ?? e.message ?? 'Transfer failed';
      return WalletTransferResponse(status: 'failed', message: errorMsg);
    } catch (e) {
      state = state.copyWith(isTransferring: false);
      return WalletTransferResponse(
        status: 'failed',
        message: 'An unknown error prevented the transfer',
      );
    }
  }
}
