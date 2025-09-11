import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/svg_url.dart';
import 'package:maxplug/screen/dashboard/widget/transaction_action_button.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(
        title: "Transaction History",
        trailing: InkWell(onTap: () {}, child: SvgPicture.asset(searchIcon)),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TransactionActionButton(onTap: () {}, text: "Categories"),
                SizedBox(width: 20),
                TransactionActionButton(onTap: () {}, text: "Status"),
              ],
            ),
            SizedBox(height: 20),
            buildTransactionHeader(),
            SizedBox(height: 10),
            buildRecentTransactions(),
          ],
        ),
      ),
    );
  }

  Widget buildTransactionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText.body("August 14, 2025", fontSize: 14.sp),
        AppText.body(
          "Download",
          fontSize: 14.sp,
          color: secondary,
          fontWeight: FontWeight.w800,
        ),
      ],
    );
  }

  Widget buildRecentTransactions() {
    return Container(
      padding: EdgeInsets.all(10),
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
        children: List.generate(10, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: 20.h),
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
                    AppText.body("+₦20,000", fontSize: 14.sp),
                    AppText.body(
                      "89a5a0dbea8fe0cc3364dca25182f6",
                      color: textgrey,
                      fontSize: 10.sp,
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
