import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/card_provider/card_model.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';

/// Handles fetching and managing the list of virtual cards.
class VirtualCardNotifier
    extends StateNotifier<AsyncValue<List<VirtualCardModel>>> {
  final Ref _ref;

  VirtualCardNotifier(this._ref) : super(const AsyncValue.data([])) {
    // Automatically fetch cards when the provider is first accessed
    fetchCards();
  }

  /// Fetches the list of virtual cards from the API endpoint.
  Future<void> fetchCards() async {
    print('fetchCards CALLED');

    // Set state to loading while fetching
    state = const AsyncValue.loading();

    try {
      final dio = _ref.read(apiServiceProvider);

      final response = await dio.get(
        'https://maxplug.xyz/app/service/virtual-card',
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('response.data');
      print(response.data);
      print('response');
      print(response);

      final List rawCards = response.data['data'] as List;

      if (rawCards.isEmpty) {
        state = const AsyncValue.data([]);

        // Show a notification specifically for no cards
        _ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Information',
                message: 'No virtual cards available in your account.',
                color: Colors.blue,
                icon: Icons.info_outline,
              ),
            );
        return; // Stop execution here
      }

      final List<VirtualCardModel> cards =
          rawCards
              .map(
                (json) =>
                    VirtualCardModel.fromJson(json as Map<String, dynamic>),
              )
              .toList();

      state = AsyncValue.data(cards);

      // ✅ Show success notification
      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Success!',
              message: 'Virtual cards loaded successfully.',
              color: Colors.green,
              icon: Icons.check_circle_outline,
            ),
          );
    } on DioException catch (e) {
      final errorMessage =
          (e.type == DioExceptionType.connectionTimeout ||
                  e.type == DioExceptionType.receiveTimeout ||
                  e.type == DioExceptionType.sendTimeout)
              ? 'Request timed out. Please try again.'
              : e.response?.data?['message'] ??
                  'Network error. Could not load cards.';

      print('VirtualCardNotifier Dio Error: $errorMessage');

      // ✅ Fallback to empty list
      state = const AsyncValue.data([]);

      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Card Load Failed',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      const genericError =
          'An unexpected error occurred while fetching cards. Please try again.';
      print('VirtualCardNotifier Unexpected Error: $e');

      // ✅ Fallback to empty list
      state = const AsyncValue.data([]);

      _ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Card Load Failed',
              message: genericError,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }
}

/// The Riverpod provider for the virtual card list.
final virtualCardProvider = StateNotifierProvider<
  VirtualCardNotifier,
  AsyncValue<List<VirtualCardModel>>
>((ref) {
  return VirtualCardNotifier(ref);
});
