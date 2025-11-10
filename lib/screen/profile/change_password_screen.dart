import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final FocusNode otpFocus = FocusNode();
  final FocusNode newPasswordFocus = FocusNode();
  final FocusNode confirmPasswordFocus = FocusNode();

  bool isNewPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isRequestingOtp = false;
  bool isChangingPassword = false;
  bool otpSent = false;
  String? userEmail;

  // Password strength indicators
  bool hasMinLength = false;
  bool hasUppercase = false;
  bool hasLowercase = false;
  bool hasNumbers = false;
  bool hasSpecialChar = false;
  bool passwordsMatch = false;

  static const String requestOtpUrl =
      'https://maxplug.xyz/app/auth/request-password-otp';
  static const String resetPasswordUrl =
      'https://maxplug.xyz/app/auth/reset-password';

  @override
  void initState() {
    super.initState();
    newPasswordController.addListener(_checkPasswordStrength);
    confirmPasswordController.addListener(_checkPasswordMatch);
    _loadUserEmail();
  }

  @override
  void dispose() {
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    otpFocus.dispose();
    newPasswordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _loadUserEmail() async {
    const storage = FlutterSecureStorage();
    final email = await storage.read(key: 'useremail');

    if (mounted) {
      setState(() {
        userEmail = email;
      });
    }

    if (email == null || email.isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'User email not found. Please login again.',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  void _checkPasswordStrength() {
    final password = newPasswordController.text;
    setState(() {
      hasMinLength = password.length >= 8;
      hasUppercase = password.contains(RegExp(r'[A-Z]'));
      hasLowercase = password.contains(RegExp(r'[a-z]'));
      hasNumbers = password.contains(RegExp(r'[0-9]'));
      hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
    _checkPasswordMatch();
  }

  void _checkPasswordMatch() {
    setState(() {
      passwordsMatch =
          newPasswordController.text.isNotEmpty &&
          newPasswordController.text == confirmPasswordController.text;
    });
  }

  bool _isPasswordValid() {
    return hasMinLength &&
        hasUppercase &&
        hasLowercase &&
        hasNumbers &&
        hasSpecialChar &&
        passwordsMatch;
  }

  double _getPasswordStrength() {
    int score = 0;
    if (hasMinLength) score++;
    if (hasUppercase) score++;
    if (hasLowercase) score++;
    if (hasNumbers) score++;
    if (hasSpecialChar) score++;
    return score / 5.0;
  }

  Color _getStrengthColor() {
    final strength = _getPasswordStrength();
    if (strength < 0.3) return Colors.red;
    if (strength < 0.6) return Colors.orange;
    if (strength < 0.8) return Colors.yellow.shade700;
    return Colors.green;
  }

  String _getStrengthText() {
    final strength = _getPasswordStrength();
    if (strength < 0.3) return "Weak";
    if (strength < 0.6) return "Fair";
    if (strength < 0.8) return "Good";
    return "Strong";
  }

  Future<void> _requestOtp() async {
    if (userEmail == null || userEmail!.isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Email address not found. Please login again.',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() => isRequestingOtp = true);

    final dio = ref.read(apiServiceProvider);
    final payload = {"email": userEmail};

    print('Requesting OTP for: $userEmail');

    try {
      final response = await dio.post(requestOtpUrl, data: payload);

      print('OTP Request Response:');
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      if (response.statusCode == 200 && jsonResponse != null) {
        final message = jsonResponse['message'] ?? 'OTP sent if account exists';

        if (mounted) {
          setState(() {
            otpSent = true;
          });

          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Success!',
                  message: message,
                  color: Colors.green,
                  icon: Icons.check_circle,
                ),
              );
        }
      } else {
        throw Exception('Unexpected response');
      }
    } on DioException catch (e) {
      print('OTP Request Error: ${e.response?.data ?? e.message}');

      final errorMsg =
          e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          'Failed to send OTP. Please try again.';

      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: errorMsg,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } catch (e) {
      print('Unexpected Error: $e');

      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: 'An unexpected error occurred. Please try again.',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() => isRequestingOtp = false);
      }
    }
  }

  Future<void> _changePassword() async {
    if (!_isPasswordValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Invalid Password',
              message: 'Please ensure your password meets all requirements.',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (otpController.text.trim().isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Please enter the OTP code.',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() => isChangingPassword = true);

    const storage = FlutterSecureStorage();
    final dio = ref.read(apiServiceProvider);
    final payload = {
      "email": userEmail,
      "otp": otpController.text.trim(),
      "password": newPasswordController.text.trim(),
      "password_confirmation": confirmPasswordController.text.trim(),
    };

    print('Changing Password with payload:');
    print(payload);

    try {
      final response = await dio.post(resetPasswordUrl, data: payload);

      print('Password Change Response:');
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      if (response.statusCode == 200 && jsonResponse != null) {
        final message =
            jsonResponse['message'] ?? 'Password changed successfully!';

        // Save the new token to secure storage
        final token = jsonResponse['token'];
        if (token != null) {
          await storage.write(key: 'auth_token', value: token);
          print('New auth token saved: $token');
        }

        if (mounted) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Success!',
                  message: message,
                  color: Colors.green,
                  icon: Icons.check_circle,
                ),
              );

          // Clear fields and reset state
          otpController.clear();
          newPasswordController.clear();
          confirmPasswordController.clear();

          setState(() {
            otpSent = false;
          });

          // Navigate back after 2 seconds
          await Future.delayed(Duration(seconds: 2));
          if (mounted) {
            Navigator.pop(context);
          }
        }
      } else {
        throw Exception('Unexpected response');
      }
    } on DioException catch (e) {
      print('Password Change Error: ${e.response?.data ?? e.message}');

      final errorMsg =
          e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          'Failed to change password. Please try again.';

      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: errorMsg,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } catch (e) {
      print('Unexpected Error: $e');

      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: 'An unexpected error occurred. Please try again.',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() => isChangingPassword = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Change Password"),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Display Email
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.email_outlined,
                          color: Colors.blue.shade700,
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText.body(
                                'Email Address',
                                fontSize: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(height: 4),
                              AppText.body(
                                userEmail ?? 'Loading...',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue.shade900,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Request OTP Button
                  if (!otpSent)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AppButton.primary(
                        title:
                            isRequestingOtp
                                ? "Requesting OTP..."
                                : "Request OTP",
                        onTap:
                            isRequestingOtp || userEmail == null
                                ? null
                                : _requestOtp,
                      ),
                    ),

                  // OTP and Password Form (shown after OTP sent)
                  if (otpSent) ...[
                    // Success message
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: AppText.body(
                              'OTP sent! Check your email and enter the code below.',
                              fontSize: 12.sp,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // OTP Field
                    AppText.body(
                      "OTP Code",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 8),
                    AppTextField2(
                      controller: otpController,
                      focusNode: otpFocus,
                      keyboardType: TextInputType.number,
                      hint: "Enter 6-digit OTP",
                      onSubmitted: (_) {
                        FocusScope.of(context).requestFocus(newPasswordFocus);
                      },
                    ),

                    SizedBox(height: 24.h),

                    // New Password
                    AppText.body(
                      "New Password",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 8),
                    AppTextField2(
                      controller: newPasswordController,
                      focusNode: newPasswordFocus,
                      isPassword: true,
                      hint: "Enter new password",
                      onSubmitted: (_) {
                        FocusScope.of(
                          context,
                        ).requestFocus(confirmPasswordFocus);
                      },
                    ),

                    // Password Strength Indicator
                    if (newPasswordController.text.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildPasswordStrengthIndicator(),
                    ],

                    SizedBox(height: 24.h),

                    // Confirm Password
                    AppText.body(
                      "Confirm New Password",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 8),
                    AppTextField2(
                      controller: confirmPasswordController,
                      focusNode: confirmPasswordFocus,
                      isPassword: true,
                      hint: "Confirm new password",
                      onSubmitted: (_) {
                        if (_isPasswordValid()) {
                          _changePassword();
                        }
                      },
                    ),

                    // Password Match Indicator
                    if (confirmPasswordController.text.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            passwordsMatch ? Icons.check_circle : Icons.cancel,
                            color: passwordsMatch ? Colors.green : Colors.red,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            passwordsMatch
                                ? "Passwords match"
                                : "Passwords don't match",
                            style: TextStyle(
                              color: passwordsMatch ? Colors.green : Colors.red,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ],

                    SizedBox(height: 32.h),

                    // Password Requirements
                    _buildPasswordRequirements(),

                    SizedBox(height: 32.h),

                    // Change Password Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AppButton.primary(
                        title:
                            isChangingPassword
                                ? "Changing..."
                                : "Change Password",
                        onTap:
                            isChangingPassword || !_isPasswordValid()
                                ? null
                                : _changePassword,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Resend OTP Button
                    Center(
                      child: TextButton(
                        onPressed: isRequestingOtp ? null : _requestOtp,
                        child: AppText.body(
                          'Resend OTP',
                          fontSize: 14.sp,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Password Strength",
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                _getStrengthText(),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: _getStrengthColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _getPasswordStrength(),
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(_getStrengthColor()),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                "Password Requirements",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRequirementItem("At least 8 characters", hasMinLength),
          _buildRequirementItem("One uppercase letter", hasUppercase),
          _buildRequirementItem("One lowercase letter", hasLowercase),
          _buildRequirementItem("One number", hasNumbers),
          _buildRequirementItem("One special character", hasSpecialChar),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isMet ? Colors.green : Colors.grey.shade400,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.sp,
              color: isMet ? Colors.green.shade700 : Colors.grey.shade600,
              fontWeight: isMet ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
