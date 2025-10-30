import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:dio/dio.dart'; // Import Dio for network requests

class ResetPasswordScreen extends StatefulWidget {
  // Requires the email from the previous screen
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController otpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  final Dio _dio = Dio();

  static const String resetPasswordUrl =
      'https://maxplug.xyz/app/auth/reset-password';

  // Helper function to show notifications
  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText.body(message, color: white),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  // API handler function to update the password
  Future<void> _resetPassword() async {
    final otp = otpController.text.trim();
    final password = passwordController.text;
    final confirmation = confirmPasswordController.text;

    // Basic validation
    if (otp.isEmpty || password.isEmpty || confirmation.isEmpty) {
      _showSnackBar("Please fill in all fields.", Colors.red);
      return;
    }
    if (password != confirmation) {
      _showSnackBar("New passwords do not match.", Colors.red);
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final payload = {
        "email": widget.email, // Use the email passed to this widget
        "otp": otp,
        "password": password,
        "password_confirmation": confirmation,
      };

      final response = await _dio.post(resetPasswordUrl, data: payload);

      // Handle successful password reset
      final successMessage =
          response.data['message'] ??
          "Password updated successfully! Please log in.";
      _showSnackBar(successMessage, Colors.green);

      // Navigate back to the very first screen (e.g., login screen)
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on DioException catch (e) {
      String errorMessage =
          "Failed to reset password. Please check your OTP and try again.";

      if (e.response != null &&
          e.response!.data != null &&
          e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? errorMessage;
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = "Connection timed out. Check your network.";
      }

      _showSnackBar(errorMessage, Colors.red);
      print('Password Reset Dio Error: $errorMessage');
    } catch (e) {
      _showSnackBar("An unexpected error occurred.", Colors.red);
      print('General Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(),
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 30.h),
                AppText.body(
                  "Set New Password",
                  fontSize: 30.sp,
                  color: black,
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: 6.h),
                AppText.body(
                  "Enter the **OTP** sent to **${widget.email}** and choose a new password.",
                  fontSize: 12.sp,
                  color: grey,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 30),
                // OTP Field
                AppTextField1(
                  controller: otpController,
                  hint: "OTP Code (e.g., 240203)",
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20),
                // New Password Field
                AppTextField1(
                  controller: passwordController,
                  hint: "New Password",
                  isPassword: true,
                ),
                SizedBox(height: 20),
                // Confirm Password Field
                AppTextField1(
                  controller: confirmPasswordController,
                  hint: "Confirm New Password",
                  isPassword: true,
                ),
                SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppButton.primary(
                    title: _isLoading ? "Processing..." : "Reset Password",
                    onTap: _isLoading ? null : _resetPassword,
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
