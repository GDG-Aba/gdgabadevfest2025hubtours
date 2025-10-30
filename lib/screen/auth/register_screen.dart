import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/auth_provider/signipauthsetup/signup_notifier.dart';
import 'package:maxplug/controller/auth_provider/signipauthsetup/signup_state.dart';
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
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final signupState = ref.watch(signupNotifierProvider);
    Map<String, List<String>> _apiErrors = {};

    // Use a listener to handle side effects and update the local error map
    ref.listen<SignupState>(signupNotifierProvider, (previous, current) {
      if (current is SignupSuccess) {
        // ref.read(routerProvider).pushNamed(otpVerificationScreen);
        ref.read(routerProvider).pushNamed(homeNav);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully!')),
        );
      } else if (current is SignupError) {
        // Update the local error map to trigger a rebuild
        setState(() {
          _apiErrors =
              current.validationErrors?.map(
                (key, value) => MapEntry(key, List<String>.from(value)),
              ) ??
              {};
        });
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(SnackBar(content: Text(current.message)));
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Form(
            key: _formKey,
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
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'First name is required';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 10.h),
                AppTextField1(
                  controller: lastNameController,
                  hint: "Last name",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Last name is required';
                    }

                    if (_apiErrors.containsKey('name')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(_apiErrors['name']!.first)),
                      );
                    }
                    return null;
                  },
                ),
                SizedBox(height: 10.h),
                AppTextField1(
                  controller: phoneNumberController,
                  hint: "Phone number",
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone number is required';
                    }

                    if (_apiErrors.containsKey('phone')) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(_apiErrors['phone']!.first)),
                      );
                    }
                    return null;
                  },
                ),
                SizedBox(height: 10.h),
                AppTextField1(
                  controller: emailController,
                  hint: "Email",
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    }

                    if (_apiErrors.containsKey('email')) {
                      print('_apiErrors');
                      print(_apiErrors);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(_apiErrors['email']!.first)),
                      );
                    }
                    if (!value.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),

                SizedBox(height: 30.h),

                // Continue button
                SizedBox(
                  width: 309.w,
                  child: AppButton.primary(
                    title:
                        signupState is SignupLoading
                            ? "loading ... "
                            : "Continue",
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        // Save the data to the notifier before navigating
                        ref
                            .read(signupNotifierProvider.notifier)
                            .setFirstPageData(
                              firstName: firstNameController.text,
                              lastName: lastNameController.text,
                              phoneNumber: phoneNumberController.text,
                              email: emailController.text,
                            );
                        ref.read(routerProvider).pushNamed(registerScreen2);
                      }
                    },
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText.body(
                      "Already have an account? ",
                      color: Colors.grey,
                    ),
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
      ),
    );
  }
}
