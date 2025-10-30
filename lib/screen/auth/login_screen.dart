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
import 'package:maxplug/widgets/back_button.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final LocalAuthentication auth = LocalAuthentication();
  final storage = FlutterSecureStorage();

  Future<void> _authenticateAndLogin() async {
    bool useBio = (await storage.read(key: 'use_biometrics')) == 'true';
    if (!useBio) return;
    try {
      bool isSupported = await auth.isDeviceSupported();
      bool canCheck = await auth.canCheckBiometrics;
      if (!isSupported || !canCheck) return;
      bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Login with fingerprint or face',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (didAuthenticate) {
        ref.read(routerProvider).pushNamed(homeNav);
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
    _authenticateAndLogin();
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginNotifierProvider);

    // handle navigation and show messages
    ref.listen<LoginState>(loginNotifierProvider, (previous, current) {
      if (current is LoginSuccess) {
        // You can also show a success message if needed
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
        // Future.delayed(const Duration(seconds: 2));
        ref.read(routerProvider).pushNamed(homeNav);
      } else if (current is LoginError) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: current.message,
                color: Colors.red,
                icon: Icons.check_circle,
              ),
            );
      }
    });

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBackgroundColor,
        elevation: 0,
        leading: CustomBackButton(),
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
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password cannot be empty';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 30.h),

                    // Continue button
                    SizedBox(
                      width: 309.w,
                      child: AppButton.primary(
                        title:
                            loginState is LoginLoading
                                ? 'loading...'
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

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText.body(
                          "Dont have an account? ",
                          color: Colors.grey,
                        ),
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
                      child: AppText.body(
                        "Forgotten password",
                        color: secondary,
                      ),
                    ),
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
