import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/screen/dashboard/widget/dashboard_card.dart';
import 'package:maxplug/screen/dashboard/widget/quick_action_card.dart';
import 'package:maxplug/screen/dashboard/widget/services_card.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/utils/text.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                splashColor: scaffoldBackgroundColor,
                highlightColor: scaffoldBackgroundColor,
                onTap:
                    () => ref.read(currentTabIndexProvider.notifier).state = 4,
                child: Row(
                  children: [
                    Image.asset(userImg, height: 30.h),
                    SizedBox(width: 10.w),
                    AppText.body(
                      "Weclome Hussain!",
                      fontSize: 16.sp,
                      color: black,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15.h),
              DashBoardCard(),
              SizedBox(height: 12.h),
              AppText.body(
                "Quick Actions",
                fontSize: 16.sp,
                color: black,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 10.h),
              QuickActionCard(),
              SizedBox(height: 10.h),
              Image.asset(bannerImg),
              SizedBox(height: 10.h),
              ServicesCard(fromMorePage: false),
            ],
          ),
        ),
      ),
    );
  }
}
