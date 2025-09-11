import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 30.h),
              AppText.body(
                "Register",
                fontSize: 30.sp,
                color: black,
                fontWeight: FontWeight.w700,
              ),

              SizedBox(height: 6.h),
              AppText.body(
                "Sign in to continue",
                fontSize: 12.sp,
                color: grey,
                fontWeight: FontWeight.w500,
              ),

              SizedBox(height: 10.h),

              // Step indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 6,
                    width: 30,
                    decoration: BoxDecoration(
                      color: secondary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 6,
                    width: 30,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 40.h),

              AppTextField1(
                controller: firstNameController,
                hint: "First name",
              ),
              SizedBox(height: 10.h),
              AppTextField1(controller: lastNameController, hint: "Last name"),
              SizedBox(height: 10.h),
              AppTextField1(
                controller: phoneNumberController,
                hint: "Phone number",
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 10.h),
              AppTextField1(
                controller: emailController,
                hint: "Email",
                keyboardType: TextInputType.emailAddress,
              ),

              SizedBox(height: 30.h),

              // Continue button
              SizedBox(
                width: 309.w,
                child: AppButton.primary(
                  title: "Continue",
                  onTap: () {
                    ref.read(routerProvider).pushNamed(registerScreen2);
                  },
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText.body("Already have an account? ", color: Colors.grey),
                  GestureDetector(
                    onTap: () {
                      ref.read(routerProvider).pushNamed(loginScreen);
                    },
                    child: AppText.body(
                      "Login Now",
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
