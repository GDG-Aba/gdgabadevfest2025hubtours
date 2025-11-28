import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/auth_provider/signipauthsetup/signup_notifier.dart';
import 'package:maxplug/controller/auth_provider/signipauthsetup/signup_state.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/back_button.dart';
import 'package:maxplug/widgets/app_animations.dart';

class RegisterScreen2 extends ConsumerStatefulWidget {
  const RegisterScreen2({super.key});

  @override
  ConsumerState<RegisterScreen2> createState() => _RegisterScreen2State();
}

class _RegisterScreen2State extends ConsumerState<RegisterScreen2>
    with SingleTickerProviderStateMixin {
  String? selectedState;
  final TextEditingController pinController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController referralController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late AnimationController _controller;
  Map<String, List<String>> _apiErrors = {};

  final List<String> nigerianStates = [
    "Abia",
    "Adamawa",
    "Akwa Ibom",
    "Anambra",
    "Bauchi",
    "Bayelsa",
    "Benue",
    "Borno",
    "Cross River",
    "Delta",
    "Ebonyi",
    "Edo",
    "Ekiti",
    "Enugu",
    "FCT - Abuja",
    "Gombe",
    "Imo",
    "Jigawa",
    "Kaduna",
    "Kano",
    "Katsina",
    "Kebbi",
    "Kogi",
    "Kwara",
    "Lagos",
    "Nasarawa",
    "Niger",
    "Ogun",
    "Ondo",
    "Osun",
    "Oyo",
    "Plateau",
    "Rivers",
    "Sokoto",
    "Taraba",
    "Yobe",
    "Zamfara",
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..forward();

    // Clear field-specific errors when user types
    pinController.addListener(() {
      if (_apiErrors.containsKey('accesspin')) {
        setState(() => _apiErrors.remove('accesspin'));
      }
    });

    passwordController.addListener(() {
      if (_apiErrors.containsKey('password')) {
        setState(() => _apiErrors.remove('password'));
      }
    });

    confirmPasswordController.addListener(() {
      if (_apiErrors.containsKey('password_confirmation')) {
        setState(() => _apiErrors.remove('password_confirmation'));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    pinController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    referralController.dispose();
    super.dispose();
  }

  void _showStatePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: AppText.body(
                  "Select Your State",
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: black,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: nigerianStates.length,
                  itemBuilder: (context, index) {
                    final state = nigerianStates[index];
                    final isSelected = selectedState == state;
                    return Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? secondary.withOpacity(0.1)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                        border:
                            isSelected
                                ? Border.all(color: secondary, width: 1.5)
                                : null,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 0,
                        ),
                        title: AppText.body(
                          state,
                          fontSize: 16.sp,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? secondary : black,
                        ),
                        trailing:
                            isSelected
                                ? Icon(
                                  Icons.check_circle,
                                  color: secondary,
                                  size: 24.sp,
                                )
                                : Icon(
                                  Icons.radio_button_unchecked,
                                  color: Colors.grey.shade400,
                                  size: 24.sp,
                                ),
                        onTap: () {
                          setState(() => selectedState = state);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final signupState = ref.watch(signupNotifierProvider);

    ref.listen<SignupState>(signupNotifierProvider, (previous, current) {
      if (current is SignupSuccess) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success! 🎉',
                message: 'Account created successfully! Welcome to MaxPlug.',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        // Navigation is handled in the notifier
      } else if (current is SignupError) {
        setState(() {
          _apiErrors =
              current.validationErrors?.map(
                (key, value) => MapEntry(key, List<String>.from(value)),
              ) ??
              {};
        });

        // Build error message
        String errorMessage = current.message;

        if (_apiErrors.isNotEmpty) {
          final errorList = <String>[];
          _apiErrors.forEach((key, messages) {
            errorList.addAll(messages);
          });

          if (errorList.isNotEmpty) {
            errorMessage = errorList.join('\n');
          }
        }

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Registration Failed',
                message: errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    });

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBackgroundColor,
        elevation: 0,
        leading: AnimationSet.fadeIn(
          controller: _controller,
          delayInSeconds: 0.0,
          child: CustomBackButton(),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 30.h),

                    AnimationSet.fadeSlideIn(
                      controller: _controller,
                      delayInSeconds: 0.1,
                      begin: const Offset(0, 0.2),
                      child: AppText.body(
                        "Register",
                        fontSize: 30.sp,
                        color: black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),

                    AnimationSet.fadeSlideIn(
                      controller: _controller,
                      delayInSeconds: 0.2,
                      begin: const Offset(0, 0.2),
                      child: AppText.body(
                        "Complete your registration",
                        fontSize: 12.sp,
                        color: grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    AnimationSet.fadeIn(
                      controller: _controller,
                      delayInSeconds: 0.3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 6.h,
                            width: 30.w,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            height: 6.h,
                            width: 30.w,
                            decoration: BoxDecoration(
                              color: secondary,
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40.h),

                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.4,
                      begin: const Offset(0, 0.1),
                      child: GestureDetector(
                        onTap: _showStatePicker,
                        child: Container(
                          height: 53.h,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: lightGrey,
                            borderRadius: BorderRadius.circular(15.r),
                            border: Border.all(
                              color:
                                  selectedState != null
                                      ? secondary.withOpacity(0.5)
                                      : lightGrey,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: AppText.body(
                                  selectedState ?? "Select State",
                                  fontSize: 14.sp,
                                  color:
                                      selectedState != null
                                          ? black
                                          : Colors.grey,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down,
                                color:
                                    selectedState != null
                                        ? secondary
                                        : Colors.grey,
                                size: 24.sp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.5,
                      begin: const Offset(0, 0.1),
                      child: AppTextField1(
                        controller: pinController,
                        hint: "4-Digit Access PIN",
                        isPassword: true,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'PIN is required';
                          }
                          if (value.length != 4) {
                            return 'PIN must be exactly 4 digits';
                          }
                          if (_apiErrors.containsKey('accesspin')) {
                            return _apiErrors['accesspin']!.first;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 16.h),

                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.6,
                      begin: const Offset(0, 0.1),
                      child: AppTextField1(
                        controller: passwordController,
                        hint: "Password",
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          if (_apiErrors.containsKey('password')) {
                            return _apiErrors['password']!.first;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 16.h),

                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.7,
                      begin: const Offset(0, 0.1),
                      child: AppTextField1(
                        controller: confirmPasswordController,
                        hint: "Confirm Password",
                        isPassword: true,
                        validator: (value) {
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          if (_apiErrors.containsKey('password_confirmation')) {
                            return _apiErrors['password_confirmation']!.first;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 16.h),

                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.8,
                      begin: const Offset(0, 0.1),
                      child: AppTextField1(
                        controller: referralController,
                        hint: "Referral Code (Optional)",
                        validator: (value) {
                          if (_apiErrors.containsKey('refer_by')) {
                            return _apiErrors['refer_by']!.first;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 30.h),

                    AnimationSet.fadeSlideIn(
                      controller: _controller,
                      delayInSeconds: 0.9,
                      begin: const Offset(0, 0.2),
                      child: SizedBox(
                        width: 309.w,
                        child: AppButton.primary(
                          title:
                              signupState is SignupLoading
                                  ? "Creating Account..."
                                  : "Create account",
                          onTap:
                              signupState is SignupLoading
                                  ? null
                                  : () {
                                    if (_formKey.currentState!.validate()) {
                                      if (selectedState == null) {
                                        ref
                                            .read(
                                              notificationNotifierProvider
                                                  .notifier,
                                            )
                                            .show(
                                              NotificationData(
                                                title: 'Missing Information',
                                                message:
                                                    'Please select your state',
                                                color: Colors.orange,
                                                icon: Icons.warning,
                                              ),
                                            );
                                        return;
                                      }

                                      ref
                                          .read(signupNotifierProvider.notifier)
                                          .submitSignup(
                                            selectedState: selectedState!,
                                            pin: pinController.text,
                                            password: passwordController.text,
                                            confirmPassword:
                                                confirmPasswordController.text,
                                            referralCode:
                                                referralController.text.isEmpty
                                                    ? null
                                                    : referralController.text,
                                          );
                                    }
                                  },
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    AnimationSet.fadeIn(
                      controller: _controller,
                      delayInSeconds: 1.0,
                      child: Row(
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
                    ),

                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }
}
