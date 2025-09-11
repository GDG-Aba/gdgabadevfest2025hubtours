import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/locator.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';


class TimeoutBottomSheet extends StatelessWidget {
  const TimeoutBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, __) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: 80.w,
                height: 80.h,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error, size: 40, color: primary),
              ),
              AppText.body(
                'Session Expired',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: black,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              AppText.body(
                'Your session has timed out for security reasons. Please log in again to continue using the app.',
                fontSize: 14.sp,
                color: textgrey,
                fontWeight: FontWeight.w600,
                height: 1.5,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: AppButton.primary(
                  title: "Login again",
                  onTap: () {
                    localCache.saveAuthStatus(false);
                    ref.read(routerProvider).goNamed(loginScreen);
                  },
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        );
      },
    );
  }
}
