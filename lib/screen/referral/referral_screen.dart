import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppText.body("Refer a friend", fontSize: 20),
                  SizedBox(width: 55.w),
                  Row(
                    children: [
                      AppText.body("Rules", fontWeight: FontWeight.w700),
                      Icon(Icons.info, color: Colors.grey[400], size: 15),
                    ],
                  ),
                ],
              ),
            ),
            Image.asset(referralImg),
            SizedBox(height: 20),
            AppText.body("Invite friends to help you win", fontSize: 16),
            AppText.body(
              "upto ₦5,000 cash",
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: 20),
            AppText.body("How to get Bonus?", fontSize: 14, color: secondary),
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
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: AppButton.primary(
                title: "Continue",
                onTap: () {
                  ref.read(routerProvider).pushNamed(referralEarningScreen);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
