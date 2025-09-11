import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/back_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBackgroundColor,
        elevation: 0,
        leading: CustomBackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 30.h),
              AppText.body(
                "Login",
                fontSize: 30.sp,
                color: black,
                fontWeight: FontWeight.w700,
              ),

              SizedBox(height: 6.h),
              AppText.body(
                "Welcome Back",
                fontSize: 12.sp,
                color: grey,
                fontWeight: FontWeight.w500,
              ),

              SizedBox(height: 20.h),

              Image.asset(userImg, height: 100.h),
              SizedBox(height: 40.h),

              AppTextField1(controller: emailController, hint: "Email"),
              SizedBox(height: 10.h),
              AppTextField1(
                controller: passwordController,
                hint: "Password",
                isPassword: true,
              ),

              SizedBox(height: 30.h),

              // Continue button
              SizedBox(
                width: 309.w,
                child: AppButton.primary(
                  title: "Continue",
                  onTap: () {
                    ref.read(routerProvider).pushNamed(homeNav);
                  },
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText.body("Dont have an account? ", color: Colors.grey),
                  GestureDetector(
                    onTap: () {
                      ref.read(routerProvider).pushNamed(registerScreen);
                    },
                    child: AppText.body(
                      "Signup now",
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              InkWell(
                onTap:
                    () => ref
                        .read(routerProvider)
                        .pushNamed(forgottenPasswordScreen),
                splashColor: scaffoldBackgroundColor,
                highlightColor: scaffoldBackgroundColor,
                child: AppText.body("Forgotten password", color: secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
