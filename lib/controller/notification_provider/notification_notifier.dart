// lib/controller/notification/notification_notifier.dart

import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'notification_state.dart';

part 'notification_notifier.g.dart';

@Riverpod(keepAlive: true)
class NotificationNotifier extends _$NotificationNotifier {
  Timer? _hideTimer;

  @override
  NotificationData? build() {
    return null; // Initial state is null (no notification is shown)
  }

  // Method to show a new notification
  void show(NotificationData data) {
    // Cancel any existing timer to prevent hiding a new notification prematurely
    _hideTimer?.cancel();

    // Update the state with the new notification data
    state = data;

    // Start a new timer to hide the notification after the specified duration
    _hideTimer = Timer(data.duration, hide);
  }

  // Method to hide the current notification
  void hide() {
    _hideTimer?.cancel();
    state = null;
  }

  // Method to keep the notification visible (e.g., on hover/tap)
  void keepVisible() {
    _hideTimer?.cancel();
  }

  // Method to resume the auto-hide timer
  void resumeAutoHide() {
    if (state != null) {
      _hideTimer = Timer(state!.duration, hide);
    }
  }
}
