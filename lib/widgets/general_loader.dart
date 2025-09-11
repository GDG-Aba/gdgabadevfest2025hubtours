import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';

class LoadingOverlay extends StatelessWidget {
  final Color overlayColor;
  final double opacity;
  final String loadingText;

  const LoadingOverlay({
    super.key,
    this.overlayColor = darkPurple,
    this.opacity = 0.75,
    this.loadingText = 'Loading, please wait a minute',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: overlayColor.withOpacity(opacity),
      child: Center(
        child: Container(
          transform: Matrix4.translationValues(0, -330.h, 0),
          width: 320.w,
          padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 5.w),
          decoration: BoxDecoration(
            color: secondaryLight,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: secondary,
                  borderRadius: BorderRadius.circular(11),
                ),
                padding: EdgeInsets.all(13),
                child: CircularProgressIndicator(
                  strokeWidth: 5.w,
                  valueColor: AlwaysStoppedAnimation<Color>(white),
                ),
              ),
              SizedBox(width: 14.w),
              Text(
                loadingText,
                style: GoogleFonts.urbanist(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
