// firebase_service.dart (or wherever this class lives)

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:maxplug/data/local_notification.dart';
import 'package:maxplug/data/push_notification.dart';

class FirebaseService {
  // Static method to handle post-initialization setup
  static Future<void> postInitializationSetup(
    LocalNotificationService localNotifications,
  ) async {
    // Watch for fcm token change and update
    final fcmService = FCMService();
    await fcmService.initFCM();

    // Request notification permission (optional, can be done in local_notification.dart)
    await FirebaseMessaging.instance.requestPermission();

    // Note: localNotifications.initNotification() and requestNotificationPermissions()
    // are now handled in main().

    // If FirebaseMessagingService.instance().init is crucial, keep it here:
    // await FirebaseMessagingService.instance().init(
    //   localNotificationsService: localNotifications,
    // );
  }
}
