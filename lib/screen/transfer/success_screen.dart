import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

class SuccessScreen extends ConsumerWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Spacer(),
            AppText.body(
              "Transaction Successful",
              centered: true,
              fontSize: 32.sp,
              color: black,
            ),
            SizedBox(height: 10),
            AppText.body(
              "Congratulations! Your transfer of N4,800.00 toAYOMIDE BOLUWATIFE OLAWOLE was successful",
              centered: true,
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.share, color: black, size: 20),
                      SizedBox(width: 5),
                      AppText.body(
                        "Share receipt",
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: black,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.download_for_offline_outlined,
                        color: black,
                        size: 20,
                      ),
                      SizedBox(width: 5),
                      AppText.body(
                        "Download receipt",
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: black,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: AppButton.primary(
                title: "Dismiss",
                onTap:
                    () => ref.read(currentTabIndexProvider.notifier).state = 3
              ),
            ),
          ],
        ),
      ),
    );
  }
}
