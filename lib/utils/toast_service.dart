import 'package:flutter/material.dart';
import 'package:maxplug/constants/colors.dart';
import 'dart:ui';

import 'package:maxplug/main.dart';
import 'package:maxplug/widgets/animated_toast_widget.dart';

enum ToastType { success, error, info, warning }

class ToastService {
  static final ToastService _instance = ToastService._internal();
  factory ToastService() => _instance;
  ToastService._internal();

  OverlayEntry? _overlayEntry;

  void showToast(
    String message, {
    ToastType type = ToastType.success,
    Duration duration = const Duration(seconds: 3),
  }) {
    _removeToast();

    final overlay = navigatorKey.currentState?.overlay;

    if (overlay == null) return;

    final Map<ToastType, Color> bgColor = {
      ToastType.success: Colors.green,
      ToastType.error: Colors.red,
      ToastType.info: secondary,
      ToastType.warning: Colors.orange,
    };

    final Map<ToastType, IconData> icons = {
      ToastType.success: Icons.check_circle,
      ToastType.error: Icons.error,
      ToastType.info: Icons.info,
      ToastType.warning: Icons.warning,
    };

    _overlayEntry = OverlayEntry(
      builder:
          (context) => Stack(
            children: [
              // Blur backdrop
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
                  child: Container(color: Colors.black.withOpacity(0.1)),
                ),
              ),
              // Your original toast
              Positioned(
                top: 50,
                left: 20,
                right: 20,
                child: Material(
                  color: Colors.transparent,
                  child: AnimatedToastWidget(
                    message: message,
                    backgroundColor: bgColor[type]!,
                    icon: icons[type]!,
                    duration: duration,
                    onDismiss: _removeToast,
                  ),
                ),
              ),
            ],
          ),
    );

    overlay.insert(_overlayEntry!);
  }

  void _removeToast() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}
