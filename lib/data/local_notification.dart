import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:maxplug/main.dart';
import 'package:path_provider/path_provider.dart';

class LocalNotificationService {
  final notificationPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // Notification channel (for Android)
  final AndroidNotificationChannel _androidChannel =
      const AndroidNotificationChannel(
        'daily_channel_id',
        'Daily Notifications',
        description: 'Daily notifications and updates',
        importance: Importance.max,
      );

  /// Initialize notifications
  Future<void> initNotification() async {
    if (_isInitialized) return;

    // Android initialization (icon must be in drawable or mipmap folder)
    const initializationAndroid = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS initialization
    const initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: initializationAndroid,
      iOS: initializationSettingsIOS,
    );

    // Create Android channel
    await notificationPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);

    // Initialize notification plugin
    await notificationPlugin.initialize(
      initSettings,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        print('Foreground notification tapped: ${response.payload}');
      },
    );

    _isInitialized = true;
  }

  /// 🖼️ Converts asset image into a file path for local notifications
  Future<String> _getImageFilePath(String assetPath, String fileName) async {
    final byteData = await rootBundle.load(assetPath);
    final file = File('${(await getTemporaryDirectory()).path}/$fileName');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file.path;
  }

  /// Shows a notification with an image
  Future<void> showNotification(
    int id,
    String title,
    String body, {
    String? imageAssetPath,
    String? payload,
  }) async {
    await initNotification();

    AndroidNotificationDetails androidDetails;

    // If an image is provided, use BigPicture style
    if (imageAssetPath != null && imageAssetPath.isNotEmpty) {
      final imagePath = await _getImageFilePath(
        imageAssetPath,
        'notification_image.png',
      );
      final bigPictureStyle = BigPictureStyleInformation(
        FilePathAndroidBitmap(imagePath),
        largeIcon: FilePathAndroidBitmap(imagePath),
        contentTitle: title,
        summaryText: body,
      );

      androidDetails = AndroidNotificationDetails(
        _androidChannel.id,
        _androidChannel.name,
        channelDescription: _androidChannel.description,
        importance: Importance.max,
        priority: Priority.high,
        styleInformation: bigPictureStyle,
      );
    } else {
      // Fallback if no image
      androidDetails = AndroidNotificationDetails(
        _androidChannel.id,
        _androidChannel.name,
        channelDescription: _androidChannel.description,
        importance: Importance.max,
        priority: Priority.high,
      );
    }

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    await notificationPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }
}
