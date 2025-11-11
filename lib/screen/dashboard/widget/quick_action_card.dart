import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/utils/text.dart';

class QuickActionCard extends ConsumerStatefulWidget {
  QuickActionCard({super.key});

  @override
  ConsumerState<QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends ConsumerState<QuickActionCard> {
  List<String> icons = [sendIcon, activePosIcon, receiveIcon];

  List<String> label = ["Transfer", "POS", "Fund Wallet"];

  List<VoidCallback> get actions => [
    () {
      ref.read(routerProvider).pushNamed(transferScreen);
    },
    () {
      ref.read(currentTabIndexProvider.notifier).state = 3;
    },
    () {
      ref.read(routerProvider).pushNamed(fundWalletScreen);
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, __) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          // height: 85.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (index) {
              return InkWell(
                onTap: actions[index],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SvgPicture.asset(icons[index], height: 25),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppText.body(
                      label[index],
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
