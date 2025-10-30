// lib/controller/notification/notification_state.dart

import 'package:flutter/material.dart';

// Represents the data for a single notification tab
class NotificationData {
  final String title;
  final String message;
  final Color color;
  final IconData icon;
  final Duration duration;

  const NotificationData({
    required this.title,
    required this.message,
    required this.color,
    required this.icon,
    this.duration = const Duration(seconds: 4),
  });
}
