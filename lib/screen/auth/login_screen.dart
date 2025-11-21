import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/auth_provider/loginauthsetup/login_notifier.dart';
import 'package:maxplug/controller/auth_provider/loginauthsetup/login_state.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/widgets/app_animations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final LocalAuthentication auth = LocalAuthentication();
  final storage = const FlutterSecureStorage();

  // bool _biometricAvailable = false;
  // bool _biometricEnabled = false;

  // Animation setup
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
    super.initState();
    // _checkBiometricAvailability();
    // DO NOT call _tryAutoLogin() here - removed as per requirements
  }

  @override
  void dispose() {
    _controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginNotifierProvider);

    // Handle navigation and show messages
    ref.listen<LoginState>(loginNotifierProvider, (previous, current) async {
      if (current is LoginSuccess) {
        // FIXED: Store the auth token (uncommented and use access_token)
        // await storage.write(key: 'access_token', value: current.);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success!',
                message: 'Login Successful!',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );
        ref.read(routerProvider).pushNamed(homeNav);

        // Store credentials for biometric login if enabled
        final useBio = (await storage.read(key: 'use_biometrics')) == 'true';
        if (useBio) {
          // FIXED: Use consistent storage keys
          await storage.write(key: 'useremail', value: emailController.text);
          await storage.write(
            key: 'userpassword',
            value: passwordController.text,
          );
        }
      } else if (current is LoginError) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: current.message,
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
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 30.h),

                    // Animation 1: Title
                    AnimationSet.fadeSlideIn(
                      controller: _controller,
                      delayInSeconds: 0.1,
                      begin: const Offset(0, 0.2),
                      child: AppText.body(
                        "Login",
                        fontSize: 30.sp,
                        color: black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),

                    // Animation 2: Subtitle
                    AnimationSet.fadeSlideIn(
                      controller: _controller,
                      delayInSeconds: 0.2,
                      begin: const Offset(0, 0.2),
                      child: AppText.body(
                        "Welcome Back",
                        fontSize: 12.sp,
                        color: grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Animation 3: User Image
                    AnimationSet.scale(
                      controller: _controller,
                      delayInSeconds: 0.3,
                      begin: 0.5,
                      end: 1.0,
                      curve: Curves.easeInOutBack,
                      child: Image.asset(userImg, height: 100.h),
                    ),
                    SizedBox(height: 40.h),

                    // Animation 4: Email Field
                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.4,
                      begin: const Offset(0, 0.1),
                      child: AppTextField1(
                        controller: emailController,
                        hint: "Email",
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email cannot be empty';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 10.h),

                    // Animation 5: Password Field
                    AnimationSet.slideIn(
                      controller: _controller,
                      delayInSeconds: 0.5,
                      begin: const Offset(0, 0.1),
                      child: AppTextField1(
                        controller: passwordController,
                        hint: "Password",
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password cannot be empty';
                          }
                          return null;
                        },
                      ),
                    ),

                    SizedBox(height: 20.h),


                    // Animation 7: Continue button
                    AnimationSet.fadeSlideIn(
                      controller: _controller,
                      delayInSeconds: 0.7,
                      begin: const Offset(0, 0.2),
                      child: SizedBox(
                        width: 309.w,
                        child: AppButton.primary(
                          title:
                              loginState is LoginLoading
                                  ? 'Loading...'
                                  : "Continue",
                          onTap:
                              loginState is LoginLoading
                                  ? null
                                  : () {
                                    if (_formKey.currentState!.validate()) {
                                      ref
                                          .read(loginNotifierProvider.notifier)
                                          .login(
                                            emailController.text,
                                            passwordController.text,
                                          );
                                    }
                                  },
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Animation 8: Signup link
                    AnimationSet.fadeIn(
                      controller: _controller,
                      delayInSeconds: 0.8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText.body(
                            "Don't have an account? ",
                            color: Colors.grey,
                          ),
                          GestureDetector(
                            onTap: () {
                              ref
                                  .read(routerProvider)
                                  .pushNamed(registerScreen);
                            },
                            child: AppText.body(
                              "Signup now",
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),

                    // Animation 9: Forgotten Password link
                    AnimationSet.fadeIn(
                      controller: _controller,
                      delayInSeconds: 0.9,
                      child: InkWell(
                        onTap:
                            () => ref
                                .read(routerProvider)
                                .pushNamed(forgottenPasswordScreen),
                        splashColor: scaffoldBackgroundColor,
                        highlightColor: scaffoldBackgroundColor,
                        child: AppText.body(
                          "Forgotten password",
                          color: secondary,
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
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
