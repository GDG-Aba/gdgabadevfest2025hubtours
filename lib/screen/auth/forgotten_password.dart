import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ForgottenPasswordScreen extends StatelessWidget {
  ForgottenPasswordScreen({super.key});

  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(),
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 30.h),
                AppText.body(
                  "Reset Password",
                  fontSize: 30.sp,
                  color: black,
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: 6.h),
                AppText.body(
                  "Enter your email, we’ll send you the reset instuctions",
                  fontSize: 12.sp,
                  color: grey,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 30),
                AppTextField1(
                  controller: emailController,
                  hint: "Email",
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppButton.primary(title: "Continue"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
