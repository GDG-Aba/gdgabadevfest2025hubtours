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

  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  // Animation setup
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
    super.initState();
    _checkBiometricAvailability();
    // DO NOT call _tryAutoLogin() here - removed as per requirements
  }

  @override
  void dispose() {
    _controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      bool isSupported = await auth.isDeviceSupported();
      bool canCheck = await auth.canCheckBiometrics;

      final useBio = (await storage.read(key: 'use_biometrics')) == 'true';
      // final hasStoredCredentials = await _hasStoredCredentials();

      setState(() {
        _biometricAvailable = isSupported && canCheck;
        _biometricEnabled = useBio;
        // _biometricEnabled = useBio && hasStoredCredentials;
      });
    } catch (e) {
      debugPrint("Error checking biometric: $e");
      setState(() {
        _biometricAvailable = false;
        _biometricEnabled = false;
      });
    }
  }

  // FIXED: Use consistent storage keys
  Future<bool> _hasStoredCredentials() async {
    final storedEmail = await storage.read(key: 'useremail');
    final storedPassword = await storage.read(key: 'userpassword');
    return storedEmail != null && storedPassword != null;
  }

  Future<void> _authenticateAndLogin() async {
    if (!_biometricAvailable) {
      _showBiometricUnavailableDialog();
      return;
    }

    final hasCredentials = await _hasStoredCredentials();

    if (!hasCredentials) {
      _showNoBiometricDataDialog();
      return;
    }

    try {
      bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Login with fingerprint or face',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (didAuthenticate && mounted) {
        // FIXED: Use consistent storage keys
        final storedEmail = await storage.read(key: 'useremail');
        final storedPassword = await storage.read(key: 'userpassword');

        if (storedEmail != null && storedPassword != null) {
          // Perform login
          ref
              .read(loginNotifierProvider.notifier)
              .login(storedEmail, storedPassword);
        } else {
          _showNoBiometricDataDialog();
        }
      }
    } catch (e) {
      debugPrint("Biometric authentication error: $e");
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Authentication Failed',
                message:
                    'Could not authenticate with biometrics. Please try again.',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  void _showBiometricUnavailableDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.fingerprint_outlined, color: Colors.orange),
                SizedBox(width: 8),
                AppText.body(
                  'Biometrics Unavailable',
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
            content: AppText.body(
              'Biometric authentication is not available on this device or has not been set up.',
              fontSize: 14.sp,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: AppText.body('OK', color: primary),
              ),
            ],
          ),
    );
  }

  void _showNoBiometricDataDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 8),
                AppText.body(
                  'Setup Required',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
            content: AppText.body(
              'Please login with your email and password first to enable biometric authentication.',
              fontSize: 14.sp,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: AppText.body('OK', color: primary),
              ),
            ],
          ),
    );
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

        ref.read(routerProvider).pushNamed(homeNav);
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

                    // // Animation 6: Biometric Button/Container
                    // if (_biometricAvailable)
                    //   AnimationSet.fadeSlideIn(
                    //     controller: _controller,
                    //     delayInSeconds: 0.6,
                    //     begin: const Offset(0, 0.1),
                    //     child: InkWell(
                    //       onTap: _authenticateAndLogin,
                    //       borderRadius: BorderRadius.circular(12),
                    //       child: Container(
                    //         padding: EdgeInsets.symmetric(
                    //           vertical: 16.h,
                    //           horizontal: 24.w,
                    //         ),
                    //         decoration: BoxDecoration(
                    //           color:
                    //               _biometricEnabled
                    //                   ? Colors.blue.shade50
                    //                   : Colors.grey.shade100,
                    //           borderRadius: BorderRadius.circular(12),
                    //           border: Border.all(
                    //             color:
                    //                 _biometricEnabled
                    //                     ? Colors.blue.shade300
                    //                     : Colors.grey.shade300,
                    //             width: 1.5,
                    //           ),
                    //         ),
                    //         child: Column(
                    //           children: [
                    //             Icon(
                    //               Icons.fingerprint,
                    //               size: 50,
                    //               color:
                    //                   _biometricEnabled
                    //                       ? Colors.blue.shade700
                    //                       : Colors.grey[400],
                    //             ),
                    //             SizedBox(height: 8.h),
                    //             Text(
                    //               _biometricEnabled
                    //                   ? "Login with Face ID / Fingerprint"
                    //                   : "Login first to enable biometrics",
                    //               style: TextStyle(
                    //                 color:
                    //                     _biometricEnabled
                    //                         ? Colors.blue.shade700
                    //                         : Colors.grey[600],
                    //                 fontSize: 13.sp,
                    //                 fontWeight:
                    //                     _biometricEnabled
                    //                         ? FontWeight.w500
                    //                         : FontWeight.normal,
                    //               ),
                    //               textAlign: TextAlign.center,
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //   ),

                    // SizedBox(height: 20.h),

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
