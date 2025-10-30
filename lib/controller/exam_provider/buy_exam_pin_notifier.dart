import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/exam_provider/buy_exam_pin_state.dart';
import 'package:maxplug/controller/exam_provider/examdataoptionmodel.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:flutter/material.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';

/// Notifier to handle the purchase logic and state management.
class BuyExamPinNotifier extends StateNotifier<BuyExamPinState> {
  final Ref _ref;

  // Updated constructor: Only takes Ref and initializes the state via super().
  BuyExamPinNotifier(this._ref) : super(const BuyExamPinInitial());

  /// Resets the state back to initial.
  void resetState() {
    state = const BuyExamPinInitial();
  }

  /// Handles the API call to purchase the exam pin.
  Future<void> submitOrder({
    required ExamDataOption selectedOption,
    required int quantity,
    required String pin,
  }) async {
    // 1. Set state to Loading
    state = const BuyExamPinLoading();

    // Check for plan ID conversion (assuming it should be int)
    final planId = int.tryParse(selectedOption.id) ?? 0;

    final requestBody = {
      "plan": planId,
      "quantity": quantity,
      "pin": pin,
      "service": "exam",
    };
    print('requestBody');
    print(requestBody);

    try {
      final dio = _ref.read(apiServiceProvider);
      // 2. Perform actual API Call using the injected Dio instance
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: requestBody,
      );

      final responseMessage =
          response.data?['message'] ?? 'Pin purchase complete.';
      // print('responseMessage');
      // print(responseMessage);
      // print('response');
      // print(response);
      // print(response.data);
      // print(response.data['status']);
      if (response.data['status'] == 'fail') {
        state = BuyExamPinError(responseMessage);
        return _ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Purchase Failed!',
                message: responseMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }

      // 3. Handle Success
      final successMessage =
          "Successfully purchased $quantity x ${selectedOption.name} pin(s).";

      state = BuyExamPinSuccess(successMessage);

      // Send success notification
      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Success!',
              message: successMessage,
              color: Colors.green,
              icon: Icons.check_circle_outline,
            ),
          );
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ??
          'Network error occurred. Please try again.';
      state = BuyExamPinError(errorMessage);

      // Send error notification
      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Purchase Failed!',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      const genericError =
          'An unexpected error occurred during the order process.';
      state = const BuyExamPinError(genericError);

      // Send error notification
      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Purchase Failed!',
              message: genericError,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }
}

/// The Riverpod provider for the purchase logic.
final buyExamPinNotifierProvider =
    StateNotifierProvider<BuyExamPinNotifier, BuyExamPinState>((ref) {
      return BuyExamPinNotifier(ref);
    });
