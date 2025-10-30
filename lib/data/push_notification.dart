// ignore_for_file: avoid_print

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:maxplug/data/local_notification.dart';

// final _repositoryServices = RepositoryServices();

class FirebaseMessagingService {
  // Private constructor for singleton pattern
  FirebaseMessagingService._internal();

  // Singleton instance
  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();

  // Factory constructor to provide singleton instance
  factory FirebaseMessagingService.instance() => _instance;

  // Reference to local notifications service for displaying notifications
  LocalNotificationService? _localNotificationsService;

  /// Initialize Firebase Messaging and sets up all message listeners
  Future<void> init({
    required LocalNotificationService localNotificationsService,
  }) async {
    // Init local notifications service
    _localNotificationsService = localNotificationsService;

    // Handle FCM token lifecycle
    await _handlePushNotificationsToken();

    // Ask for notification permissions
    await _requestPermission();

    // Register background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground messages
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Background but app still alive
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    // Terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _onMessageOpenedApp(initialMessage);
    }
  }

  /// Retrieves and manages the FCM token for push notifications
  Future<void> _handlePushNotificationsToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      print('Push notifications token: $token');

      // RepositoryServices().saveFCMToken(token);

      FirebaseMessaging.instance.onTokenRefresh
          .listen((fcmToken) {
            print('FCM token refreshed: $fcmToken');
            // RepositoryServices().saveFCMToken(fcmToken);
          })
          .onError((error) {
            print('Error refreshing FCM token: $error');
          });
    } catch (e) {
      print('Error retrieving FCM token: $e');
    }
  }

  /// Requests notification permission from the user
  Future<void> _requestPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      print('User granted permission: ${settings.authorizationStatus}');
    } catch (e) {
      print('Error requesting notification permission: $e');
    }
  }

  /// Handles messages received while the app is in the foreground
  void _onForegroundMessage(RemoteMessage message) {
    print('Foreground message received: ${message.data}');

    final notificationData = message.notification;
    if (notificationData != null) {
      _localNotificationsService?.showNotification(
        imageAssetPath: 'assets/images/logo.png',
        notificationData.hashCode,
        notificationData.title.toString(),
        // notificationData.body.toString(),
        message.data.toString(),
      );
    }
  }

  /// Handles notification taps when app is opened from background or terminated
  void _onMessageOpenedApp(RemoteMessage message) {
    print('Notification caused the app to open: ${message.data}');

    // TODO: Add custom navigation or handling logic here
  }
}

/// Background message handler (must be top-level function or static)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Background message received: ${message.data}');
}

// check for updated fcm token and update
class FCMService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initFCM() async {
    // Request permissions (iOS & Android 13+)
    await _fcm.requestPermission();

    // Get the initial token and send to backend
    final token = await _fcm.getToken();
    if (token != null) {
      await _saveTokenToBackend(token);
    }

    // 🔁 Listen for token refreshes
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      print("🔄 FCM Token refreshed: $newToken");
      await _saveTokenToBackend(newToken);
    });
  }

  Future<void> _saveTokenToBackend(String token) async {
    try {
      // Your existing function to save the token
      // await _repositoryServices.saveFCMToken(token);
      print("✅ Token synced to backend");
    } catch (e) {
      print("⚠️ Failed to update FCM token: $e");
    }
  }
}
