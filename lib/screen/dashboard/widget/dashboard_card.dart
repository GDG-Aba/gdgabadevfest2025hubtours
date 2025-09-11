import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';

class DashBoardCard extends StatelessWidget {
  const DashBoardCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 10.h),
      width: double.infinity,
      height: 240.h,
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
      child: Column(
        children: [
          // buildKycInfo(),
          buildAccountSection(),
          SizedBox(height: 10.h),
          buildBalanceCard(),
          SizedBox(height: 10.h),
          buildTransactionHeader(),
          SizedBox(height: 10.h),
          buildRecentTransactions(),
        ],
      ),
    );
  }

  Widget buildKycInfo() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: black),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: AppText.body(
        "Upgrade KYC to get account number",
        fontSize: 10.sp,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget buildBalanceCard() {
    return Consumer(
      builder: (_, ref, __) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          height: 62.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText.body(
                      "Available Balance",
                      fontSize: 10.sp,
                      color: white,
                    ),
                    AppText.body(
                      "4,000.00",
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: white,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    ref.read(routerProvider).pushNamed(transactionScreen);
                  },
                  child: Row(
                    children: [
                      AppText.body("History", fontSize: 11.sp, color: white),
                      SizedBox(width: 5.w),
                      Icon(Icons.arrow_forward_ios, size: 13.sp),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildAccountSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 30.h,
          width: 220.w,
          decoration: BoxDecoration(
            border: Border.all(width: .5, color: black),
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Row(
            children: [
              Image.asset(maxplugLogo),
              SizedBox(width: 5.w),
              AppText.body(
                "HUSSIAN ZUBIR...",
                fontSize: 10.sp,
                color: black,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(width: 5.w),
              Container(height: 10, width: .5, color: black),
              SizedBox(width: 5.w),
              AppText.body(
                "9035363738",
                fontSize: 10.sp,
                color: black,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),

        SvgPicture.asset(copyIcon),
      ],
    );
  }

  Widget buildTransactionHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText.body("Recent Transactions", fontSize: 10.sp),
          AppText.body("See more", fontSize: 10.sp, color: secondary),
        ],
      ),
    );
  }

  Widget buildRecentTransactions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: List.generate(2, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.arrow_circle_down_rounded, color: black),
                    SizedBox(width: 5),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.body(
                          "Anna Bello",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        AppText.body(
                          "Transfer",
                          color: textgrey,
                          fontSize: 10.sp,
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AppText.body("+₦20,000", fontSize: 12.sp),
                    AppText.body(
                      "89a5a0dbea8fe0cc3364dca25182f6",
                      color: textgrey,
                      fontSize: 8.sp,
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
