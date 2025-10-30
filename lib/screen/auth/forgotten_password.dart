import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:dio/dio.dart'; // Import Dio for network requests
// Import the new password reset screen
import 'reset_password_screen.dart';

class ForgottenPasswordScreen extends StatefulWidget {
  const ForgottenPasswordScreen({super.key});

  @override
  State<ForgottenPasswordScreen> createState() =>
      _ForgottenPasswordScreenState();
}

class _ForgottenPasswordScreenState extends State<ForgottenPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = false;
  final Dio _dio = Dio(); // Dio instance for the API call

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

  // API handler function
  Future<void> _sendResetEmail() async {
    final email = emailController.text.trim();

    // Basic validation
    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      _showSnackBar("Please enter a valid email address.", Colors.red);
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoading = true; // Start loading
    });

    try {
      final response = await _dio.post(
        'https://maxplug.xyz/app/auth/request-password-otp',
        data: {"email": email},
      );

      // Assuming a successful response is 200/201
      final successMessage =
          response.data['message'] ??
          "Password reset instructions sent successfully!";

      _showSnackBar(successMessage, Colors.green);

      // --- REDIRECTION TO RESET PASSWORD PAGE ---
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResetPasswordScreen(email: email),
          ),
        );
      }
      // ----------------------------------------
    } on DioException catch (e) {
      String errorMessage = "Failed to send reset request. Please try again.";

      // Attempt to extract error message from response data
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
      // Catch all other unexpected errors
      _showSnackBar("An unexpected error occurred.", Colors.red);
      print('General Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // Stop loading
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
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
                  "Reset Password",
                  fontSize: 30.sp,
                  color: black,
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: 6.h),
                AppText.body(
                  "Enter your email, we’ll send you the reset instructions",
                  fontSize: 12.sp,
                  color: grey,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 30),
                AppTextField1(
                  controller: emailController,
                  hint: "Email",
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppButton.primary(
                    // FIX: Ensure title is always a non-null string
                    title: _isLoading ? "Loading..." : "Continue",
                    onTap: _isLoading ? null : _sendResetEmail,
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
