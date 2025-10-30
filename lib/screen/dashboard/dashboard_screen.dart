import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/referral_provider.dart';
import 'package:maxplug/screen/dashboard/widget/dashboard_card.dart';
import 'package:maxplug/screen/dashboard/widget/quick_action_card.dart';
import 'package:maxplug/screen/dashboard/widget/services_card.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/utils/text.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // This is the correct place to invalidate the provider
    ref.invalidate(referralNotifierProvider);
  }

  @override
  Widget build(BuildContext context) {
    final asyncUsername = ref.watch(usernameProvider);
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
                    asyncUsername.when(
                      data: (username) {
                        return SizedBox(
                          width: 300,
                          child: AppText.body(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // Display the username from storage
                            "Welcome ${username ?? 'User'}!",
                            fontSize: 16.sp,
                            color: black,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                      loading:
                          () => AppText.body(
                            "Loading...",
                            fontSize: 16.sp,
                            color: black,
                            fontWeight: FontWeight.w600,
                          ),
                      error:
                          (err, stack) => AppText.body(
                            "Welcome back!",
                            fontSize: 16.sp,
                            color: black,
                            fontWeight: FontWeight.w600,
                          ),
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
