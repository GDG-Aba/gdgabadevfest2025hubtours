import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/widgets/app_button.dart';

// Placeholder theme (use your actual theme/colors)
const Color primary = Color(0xFF00C853);
const Color secondary = Color(0xFF1E88E5);
const Color lightGreen = Color(0xFFE8F5E9);
const Color scaffoldBackgroundColor = Color(0xFFFAFAFA);
const Color black = Color(0xFF000000);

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
            const Spacer(),

            /// SUCCESS ICON
            Icon(
              Icons.check_circle_outline,
              color: Colors.green.shade600,
              size: 90.h,
            ),
            SizedBox(height: 20.h),

            /// TITLE
            Text(
              "Transfer Successful",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: black,
              ),
            ),

            SizedBox(height: 20.h),

            /// MESSAGE BOX
            Container(
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Your transfer was completed successfully!",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15.sp,
                  color: Colors.green.shade900,
                ),
              ),
            ),

            const Spacer(),

            /// DISMISS BUTTON
            SizedBox(
              width: double.infinity,
              child: AppButton.primary(
                onTap: () {
                  // Back to dashboard (replace with your route)
                  ref.read(routerProvider).pushNamed(homeNav);
                },
                title: "Go to Dashboard",
              ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}
