import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/back_button.dart';

class OTPVerificationScreen extends ConsumerStatefulWidget {
  const OTPVerificationScreen({super.key});

  @override
  ConsumerState<OTPVerificationScreen> createState() =>
      _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends ConsumerState<OTPVerificationScreen> {
  final TextEditingController otpController = TextEditingController();
  bool isLoading = false;
  bool canResend = false;
  int countdown = 30;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    setState(() {
      canResend = false;
      countdown = 30;
    });

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          countdown--;
        });
        return countdown > 0;
      }
      return false;
    }).then((_) {
      if (mounted) {
        setState(() {
          canResend = true;
        });
      }
    });
  }

  void _resendOTP() {
    if (canResend) {
      // Add resend OTP logic here
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('OTP has been resent'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _changePhoneNumber() {
    Navigator.pop(context);
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: CustomBackButton(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText.body(
                      "OTP",
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w700,
                      color: black,
                    ),
                    AppText.body(
                      "Verification",
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w700,
                      color: black,
                    ),
                    SizedBox(height: 16.h),
                    AppText.body(
                      "We have sent a verification code to your number",
                      textAlign: TextAlign.center,
                      fontSize: 13.sp,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      width: 30.w,
                      height: 3.h,
                      decoration: BoxDecoration(
                        color: secondary,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    PinCodeField(
                      otpController: otpController,
                      length: 4,
                      onCompleted: (value) {
                        if (value.length == 4) {}
                      },
                      onSubmitted: (value) {},
                    ),

                    SizedBox(height: 24.h),

                    // Phone number with edit option
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText.body(
                          "+2349036256429",
                          fontSize: 14.sp,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(width: 8.w),
                        GestureDetector(
                          onTap: _changePhoneNumber,
                          child: Icon(
                            Icons.edit,
                            color: secondary,
                            size: 18.sp,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 32.h),

                    if (!canResend)
                      AppText.body(
                        "Resend code in ${countdown}s",
                        fontSize: 14.sp,
                        color: Colors.grey.shade500,
                      )
                    else
                      GestureDetector(
                        onTap: _resendOTP,
                        child: AppText.body(
                          "Resend OTP",
                          fontSize: 14.sp,
                          color: secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),

                SizedBox(height: 300.h),
                SizedBox(
                  width: 309.w,
                  child: AppButton.primary(
                    title: "Continue",
                    onTap: () {
                      ref.read(routerProvider).pushNamed(homeNav);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
