import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';

/// Enum for card actions
enum CardAction {
  fund,
  withdraw,
  freeze,
  unfreeze,
  disable;

  String get value => name;
}

/// Service class to handle card actions
class CardActionService {
  final Ref _ref;

  CardActionService(this._ref);

  /// Performs a card action (fund, withdraw, freeze, unfreeze, disable)
  Future<Map<String, dynamic>?> performCardAction({
    required String cardId,
    required CardAction action,
    String? amount,
  }) async {
    try {
      final dio = _ref.read(apiServiceProvider);

      // Build request body
      final Map<String, dynamic> requestBody = {
        'action': action.value,
        'card_id': cardId,
      };

      // Add amount for fund and withdraw actions
      if (action == CardAction.fund || action == CardAction.withdraw) {
        if (amount == null || amount.isEmpty) {
          _ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Error',
                  message: 'Amount is required for ${action.value} action',
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
          return null;
        }
        requestBody['amount'] = amount;
      }

      print('Sending card action request:');
      print('Body: $requestBody');

      final response = await dio.post(
        'https://maxplug.xyz/app/service/virtual-cards-action',
        data: requestBody,
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('Card action response:');
      print('Status: ${response.statusCode}');
      print('Data: ${response.data}');

      // Check if response is successful
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        final status = responseData['status'];
        final message = responseData['message'];

        print("responseData['status']");
        print(status);

        // Show notification based on status from API
        if (status == 'error') {
          // API returned error status - show error notification
          _ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Error!',
                  message: message ?? 'An error occurred',
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        } else if (status == 'success') {
          // API returned success status - show success notification
          _ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Success!',
                  message: message ?? 'Operation completed successfully',
                  color: Colors.green,
                  icon: Icons.check_circle_outline,
                ),
              );

          return responseData;
        } else {
          // Unknown status - show the message as is
          _ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Response',
                  message: message ?? 'Operation completed',
                  color: Colors.blue,
                  icon: Icons.info_outline,
                ),
              );
        }
      } else {
        _ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: 'Unexpected response code: ${response.statusCode}',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        throw Exception('Unexpected response code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          'Network error occurred';

      print('Card Action Dio Error: $errorMessage');
      print('Response: ${e.response?.data}');

      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );

      return null;
    } catch (e) {
      print('Card Action Unexpected Error: $e');

      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'An unexpected error occurred',
              color: Colors.red,
              icon: Icons.error,
            ),
          );

      return null;
    }
  }
}

/// Provider for the card action service
final cardActionServiceProvider = Provider<CardActionService>((ref) {
  return CardActionService(ref);
});
