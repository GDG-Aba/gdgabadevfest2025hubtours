import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart'; // Assuming apiServiceProvider is here

// --- Models ---

class SavingsCreationResponse {
  final String status;
  final String message;
  final Map<String, dynamic>? data;

  SavingsCreationResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory SavingsCreationResponse.fromJson(Map<String, dynamic> json) {
    // Check for 'message' first, then 'error' for the main response text.
    final responseMessage =
        json['message'] ?? json['error'] ?? 'Unknown response';
    return SavingsCreationResponse(
      status: json['status']?.toString() ?? 'error',
      message: responseMessage.toString(),
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  bool get isSuccess {
    final statusLower = status.toLowerCase();
    return statusLower == 'success' || statusLower == '200' || status == '200';
  }
}

// --- State (Using sealed class/Union type similar to PurchaseState) ---

sealed class SavingsCreationState {
  const SavingsCreationState();

  factory SavingsCreationState.initial() = Initial;
  factory SavingsCreationState.loading() = Loading;
  factory SavingsCreationState.success(String message) = Success;
  factory SavingsCreationState.error(String message) = Error;

  T when<T>({
    required T Function() initial,
    required T Function() loading,
    required T Function(String message) success,
    required T Function(String message) error,
  }) {
    return switch (this) {
      Initial() => initial(),
      Loading() => loading(),
      Success(message: final message) => success(message),
      Error(message: final message) => error(message),
    };
  }
}

class Initial extends SavingsCreationState {}

class Loading extends SavingsCreationState {}

class Success extends SavingsCreationState {
  final String message;
  const Success(this.message);
}

class Error extends SavingsCreationState {
  final String message;
  const Error(this.message);
}

// --- Notifier ---

final savingsCreationNotifierProvider =
    StateNotifierProvider<SavingsCreationNotifier, SavingsCreationState>((ref) {
      return SavingsCreationNotifier(ref);
    });

class SavingsCreationNotifier extends StateNotifier<SavingsCreationState> {
  final Ref ref;

  SavingsCreationNotifier(this.ref) : super(SavingsCreationState.initial());

  void resetState() {
    state = SavingsCreationState.initial();
  }

  Future<void> createSavingsPlan(Map<String, dynamic> payload) async {
    print('createSavingsPlan CALLED with payload: $payload');
    state = SavingsCreationState.loading();
    final maxplugdio = ref.read(apiServiceProvider);

    try {
      const url = 'https://maxplug.xyz/app/service/save-money';

      final response = await maxplugdio.post(url, data: payload);

      print('Savings Creation Response:');
      print(response.data);

      final savingsResponse = SavingsCreationResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      if (savingsResponse.isSuccess) {
        state = SavingsCreationState.success(savingsResponse.message);
      } else {
        // If status is not success but API returned a message/error
        state = SavingsCreationState.error(savingsResponse.message);
      }
    } on DioException catch (e) {
      // Logic to handle structured validation errors like the one received
      String errorMsg;

      final responseData = e.response?.data;
      if (responseData != null && responseData is Map<String, dynamic>) {
        // 1. Check for the nested 'errors' map for validation details
        if (responseData.containsKey('errors') &&
            responseData['errors'] is Map) {
          final errors = responseData['errors'] as Map<String, dynamic>;

          final List<String> errorMessages = [];
          errors.forEach((key, value) {
            // Format the key (e.g., 'withdrawal_date' -> 'Withdrawal Date')
            String formattedKey = key
                .replaceAll('_', ' ')
                .split(' ')
                .map((word) => word[0].toUpperCase() + word.substring(1))
                .join(' ');

            // Validation errors are typically arrays of strings
            if (value is List && value.isNotEmpty) {
              for (var msg in value) {
                // Combine formatted key and specific error message
                errorMessages.add('$formattedKey: ${msg.toString().trim()}');
              }
            } else if (value is String) {
              errorMessages.add('$formattedKey: ${value.trim()}');
            }
          });

          if (errorMessages.isNotEmpty) {
            // Join all detailed error messages with a main message prefix
            final mainMessage = responseData['message'] ?? 'Validation failed:';
            // Format the message nicely for the user, one error per line
            errorMsg =
                '$mainMessage\n\nPlease fix the following:\n- ${errorMessages.join('\n- ')}';
          } else {
            // Fallback to the main message if 'errors' map exists but is empty
            errorMsg =
                responseData['message'] ??
                'Validation failed with unknown details.';
          }
        } else {
          // 2. Fallback to the top-level 'message' key
          errorMsg = responseData['message'] ?? e.message ?? 'Request failed.';
        }
      } else {
        // 3. Fallback for non-structured errors or network issues
        errorMsg =
            e.message ?? 'Savings plan creation failed due to network error.';
      }

      print('Savings Creation Error: $errorMsg');
      print('Error Response: ${e.response?.data}');

      state = SavingsCreationState.error(errorMsg);
    } catch (e) {
      print('Unexpected Savings Creation Error: $e');

      state = SavingsCreationState.error(
        'An unexpected error occurred: ${e.runtimeType}',
      );
    }
  }
}
