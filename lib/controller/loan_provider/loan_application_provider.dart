import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';

// --- Models ---

class LoanApplicationResponse {
  final String status;
  final String message;
  final Map<String, dynamic>? data;

  LoanApplicationResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory LoanApplicationResponse.fromJson(Map<String, dynamic> json) {
    // Check for 'message' first, then 'error' for the main response text.
    final responseMessage =
        json['message'] ?? json['error'] ?? 'Unknown response';

    return LoanApplicationResponse(
      status: json['status']?.toString() ?? 'error',
      message: responseMessage.toString(),
      data: json['data'],
    );
  }

  bool get isSuccess {
    final statusLower = status.toLowerCase();
    return statusLower == 'success' || statusLower == '200' || status == '200';
  }
}

// --- State ---

class LoanApplicationState {
  final bool isSubmitting;
  final String? error;

  LoanApplicationState({this.isSubmitting = false, this.error});

  LoanApplicationState copyWith({bool? isSubmitting, String? error}) {
    return LoanApplicationState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}

// --- Provider ---

final loanApplicationProvider =
    StateNotifierProvider<LoanApplicationNotifier, LoanApplicationState>((ref) {
      // final dio = ref.read(apiServiceProvider);
      return LoanApplicationNotifier(ref);
    });

// --- Notifier ---

class LoanApplicationNotifier extends StateNotifier<LoanApplicationState> {
  final Ref ref;
  // final Dio _dio;

  LoanApplicationNotifier(this.ref) : super(LoanApplicationState());

  void resetState() {
    state = LoanApplicationState();
  }

  Future<LoanApplicationResponse> submitLoanApplication({
    required double loanAmount,
    required String loanPurpose,
    required String employmentStatus,
    required double monthlyIncome,
    required String loanDuration,
    required String repaymentFrequency,
    required String accountNumber,
    required String bankName,
    required String accountName,
  }) async {
    print('submitLoanApplication CALLED');
    print('Loan Amount: $loanAmount');
    print('Purpose: $loanPurpose');
    print('Employment: $employmentStatus');

    state = state.copyWith(isSubmitting: true, error: null);
    final maxplugdio = ref.read(apiServiceProvider);

    try {
      const url = 'https://maxplug.xyz/app/service/apply-loan';

      // {
      //   "loan_amount": 50000,
      //   "loan_purpose": "Business expansion",
      //   "employment_status": "Employed",
      //   "monthly_income": 120000,
      //   "loan_duration": "12 months",
      //   "repayment_frequency": "Monthly",
      //   "account_number": "1234567890",
      //   "bank_name": "First Bank"
      // }

      final payload = {
        "loan_amount": loanAmount,
        "loan_purpose": loanPurpose,
        "employment_status": employmentStatus,
        "monthly_income": monthlyIncome,
        "loan_duration": loanDuration,
        "repayment_frequency": repaymentFrequency,
        "account_number": accountNumber,
        "bank_name": bankName,
        // "account_name": accountName,
      };

      print('Loan Application Payload:');
      print(payload);

      final response = await maxplugdio.post(url, data: payload);

      print('Loan Application Response:');
      print(response.data);

      state = state.copyWith(isSubmitting: false);

      final loanResponse = LoanApplicationResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      return loanResponse;
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          e.message ??
          'Loan application failed';

      print('Loan Application Error: $errorMsg');
      print('Error Response: ${e.response?.data}');

      state = state.copyWith(isSubmitting: false, error: errorMsg);

      return LoanApplicationResponse(status: 'error', message: errorMsg);
    } catch (e) {
      print('Unexpected Loan Application Error: $e');

      state = state.copyWith(
        isSubmitting: false,
        error: 'An unexpected error occurred',
      );

      return LoanApplicationResponse(
        status: 'error',
        message: 'An unexpected error occurred during loan application',
      );
    }
  }
}
