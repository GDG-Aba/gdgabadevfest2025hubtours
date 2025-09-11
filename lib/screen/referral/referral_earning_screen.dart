import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

class ReferralEarningScreen extends StatelessWidget {
  const ReferralEarningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios, color: black),
                  ),
                  AppText.body("Refer a friend", fontSize: 20),
                  Row(
                    children: [
                      AppText.body("Rules", fontWeight: FontWeight.w700),
                      Icon(Icons.info, color: Colors.grey[400], size: 15),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppText.body("www.maxplug.com.ng/hussain...."),
                    SizedBox(width: 10),
                    SvgPicture.asset(copyIcon2),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        AppText.body("Commission earned", fontSize: 12.sp),
                        SizedBox(height: 5),
                        AppText.body("₦4,200", fontSize: 30),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 45,
                      color: black.withOpacity(.2),
                    ),
                    Column(
                      children: [
                        AppText.body("Total referrals", fontSize: 12.sp),
                        SizedBox(height: 5),
                        AppText.body("6", fontSize: 30),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: secondary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AppText.body("Withdraw", fontSize: 18.sp, color: white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(40),
              child: Image.asset(referralImg),
            ),
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: AppButton.primary(title: "Continue"),
            ),
          ],
        ),
      ),
    );
  }
}
