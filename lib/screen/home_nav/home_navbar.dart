import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/screen/card/card_screen.dart';
import 'package:maxplug/screen/dashboard/dashboard_screen.dart';
import 'package:maxplug/screen/pos/pos_screen.dart';
import 'package:maxplug/screen/profile/profile_screen.dart';
import 'package:maxplug/screen/referral/referral_screen.dart';

final currentTabIndexProvider = StateProvider<int>((ref) => 2);

class HomeNave extends ConsumerWidget {
  const HomeNave({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentTabIndexProvider);

    final List<String> tabLabels = ['Referral', 'Card', "", 'POS', 'Settings'];
    final List<String> activeIcons = [
      activeReferralIcon,
      activeCardIcon,
      activeHomeIcon,
      activePosIcon,
      activeSettingsIcon,
    ];

    final List<String> inactiveIcons = [
      inActiveReferralIcon,
      inActiveCardIcon,
      inActiveHomeIcon,
      inActivePosIcon,
      inActiveSettingsIcon,
    ];

    void onTabTapped(int index) {
      ref.read(currentTabIndexProvider.notifier).state = index;
    }

    List<Widget> tabs = [
      ReferralScreen(),
      CardsScreen(),
      DashboardScreen(),
      PosScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: white.withOpacity(.2),
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.delayed(Duration(milliseconds: 800));
                ref.invalidate(dashboardNotifierProvider);
              },
              child: tabs[currentIndex],
            ),
          ),
          Positioned(
            bottom: 20.h,
            left: 20.w,
            right: 20.w,
            child: Container(
              // height: 75.h,
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(70.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final isActive = currentIndex == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onTabTapped(index),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: 5.h),
                            AnimatedScale(
                              scale: 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: SvgPicture.asset(
                                isActive
                                    ? activeIcons[index]
                                    : inactiveIcons[index],
                              ),
                            ),
                            SizedBox(height: 4.h),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: GoogleFonts.urbanist(
                                fontSize: 10.sp,
                                color: isActive ? secondary : textgrey,
                                fontWeight: FontWeight.w600,
                              ),
                              child:
                                  index == 2
                                      ? SizedBox.shrink()
                                      : Text(tabLabels[index]),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
