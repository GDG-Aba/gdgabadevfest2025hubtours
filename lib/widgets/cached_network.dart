import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NormalCachedImage extends StatelessWidget {
  final String url;
  final double height;
  final double width;
  final Color? backgroundColor;
  final Color? errorColor;
  final IconData? errorIcon;

  const NormalCachedImage({
    super.key,
    required this.url,
    required this.height,
    required this.width,
    this.backgroundColor,
    this.errorColor,
    this.errorIcon,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder:
            (context, url) => Center(
              child: CircularProgressIndicator(color: Colors.purple.shade300),
            ),
        errorWidget:
            (context, url, error) => Container(
              color: errorColor ?? Colors.grey[300],
              child: Center(
                child: Icon(
                  errorIcon ?? Icons.error_outline,
                  color: Colors.purple,
                  size: 40.sp,
                ),
              ),
            ),
      ),
    );
  }
}
