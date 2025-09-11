import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(title: "Help and Support"),
      backgroundColor: scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                  _buildSettingsItem(
                    'Fix Funding Issues',
                    'Deposit not reflecting? Use here',
                    Icons.chevron_right,
                  ),
                  _buildSettingsItem(
                    'Undelivered Transaction',
                    "Resolve all your transaction issues",
                    Icons.chevron_right,
                  ),
                  _buildSettingsItem(
                    'Card Related Issues',
                    "See the frequent questions",
                    Icons.chevron_right,
                  ),
                  _buildSettingsItem(
                    'Frequently Asked Questions',
                    "See the frequent questions",
                    Icons.chevron_right,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                  _buildSettingsItem(
                    'My Selfcare History',
                    'View all your created issues',
                    Icons.chevron_right,
                  ),
                ],
              ),
            ),
            Spacer(),
            AppText.body("Issue not listed above?"),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppButton.primary(title: "Chat with us"),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(String title, String subTitle, IconData icon) {
    return InkWell(
      onTap: () {
        // Handle navigation
        print('Tapped on $title');
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(title, fontSize: 15.sp, color: black),
                AppText.body(
                  subTitle,
                  fontSize: 12.sp,
                  color: black.withOpacity(.5),
                ),
              ],
            ),
            Icon(icon, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
