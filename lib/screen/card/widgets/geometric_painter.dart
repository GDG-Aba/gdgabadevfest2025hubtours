import 'package:flutter/material.dart';

class GeometricPatternPainter extends CustomPainter {
  final bool isDarkTheme;

  const GeometricPatternPainter({this.isDarkTheme = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    if (isDarkTheme) {
      // Darker theme patterns for USD cards
      final path1 =
          Path()
            ..moveTo(size.width * 0.2, 0)
            ..lineTo(size.width * 0.8, 0)
            ..lineTo(size.width * 0.6, size.height * 0.5)
            ..lineTo(size.width * 0.3, size.height * 0.4)
            ..close();

      paint.color = Colors.grey.withOpacity(0.15);
      canvas.drawPath(path1, paint);

      final path2 =
          Path()
            ..moveTo(size.width * 0.7, size.height * 0.2)
            ..lineTo(size.width, size.height * 0.0)
            ..lineTo(size.width, size.height * 0.7)
            ..lineTo(size.width * 0.8, size.height * 0.8)
            ..close();

      paint.color = Colors.white.withOpacity(0.08);
      canvas.drawPath(path2, paint);

      final path3 =
          Path()
            ..moveTo(0, size.height * 0.5)
            ..lineTo(size.width * 0.3, size.height * 0.3)
            ..lineTo(size.width * 0.1, size.height)
            ..lineTo(0, size.height)
            ..close();

      paint.color = Colors.grey.withOpacity(0.1);
      canvas.drawPath(path3, paint);
    } else {
      // Original patterns for NGN cards
      final path1 =
          Path()
            ..moveTo(size.width * 0.3, 0)
            ..lineTo(size.width * 0.7, 0)
            ..lineTo(size.width * 0.9, size.height * 0.4)
            ..lineTo(size.width * 0.5, size.height * 0.6)
            ..close();

      paint.color = Colors.green.withOpacity(0.3);
      canvas.drawPath(path1, paint);

      final path2 =
          Path()
            ..moveTo(size.width * 0.6, size.height * 0.3)
            ..lineTo(size.width, size.height * 0.1)
            ..lineTo(size.width, size.height * 0.8)
            ..lineTo(size.width * 0.7, size.height * 0.9)
            ..close();

      paint.color = Colors.red.withOpacity(0.2);
      canvas.drawPath(path2, paint);

      final path3 =
          Path()
            ..moveTo(0, size.height * 0.6)
            ..lineTo(size.width * 0.4, size.height * 0.4)
            ..lineTo(size.width * 0.2, size.height)
            ..lineTo(0, size.height)
            ..close();

      paint.color = Colors.blue.withOpacity(0.2);
      canvas.drawPath(path3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
