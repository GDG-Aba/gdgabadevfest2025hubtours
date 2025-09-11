import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final FocusNode currentPasswordFocus = FocusNode();
  final FocusNode newPasswordFocus = FocusNode();
  final FocusNode confirmPasswordFocus = FocusNode();

  bool isCurrentPasswordVisible = false;
  bool isNewPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isLoading = false;

  // Password strength indicators
  bool hasMinLength = false;
  bool hasUppercase = false;
  bool hasLowercase = false;
  bool hasNumbers = false;
  bool hasSpecialChar = false;
  bool passwordsMatch = false;

  @override
  void initState() {
    super.initState();
    newPasswordController.addListener(_checkPasswordStrength);
    confirmPasswordController.addListener(_checkPasswordMatch);
  }

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    currentPasswordFocus.dispose();
    newPasswordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.dispose();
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

  bool _isFormValid() {
    return currentPasswordController.text.isNotEmpty &&
        newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        hasMinLength &&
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Change Password"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Current Password
              AppText.body(
                "Current Password",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              _buildPasswordField(
                controller: currentPasswordController,
                focusNode: currentPasswordFocus,
                isVisible: isCurrentPasswordVisible,
                onVisibilityToggle: () {
                  setState(() {
                    isCurrentPasswordVisible = !isCurrentPasswordVisible;
                  });
                },
                hint: "Enter current password",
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
              _buildPasswordField(
                controller: newPasswordController,
                focusNode: newPasswordFocus,
                isVisible: isNewPasswordVisible,
                onVisibilityToggle: () {
                  setState(() {
                    isNewPasswordVisible = !isNewPasswordVisible;
                  });
                },
                hint: "Enter new password",
                onSubmitted: (_) {
                  FocusScope.of(context).requestFocus(confirmPasswordFocus);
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
              _buildPasswordField(
                controller: confirmPasswordController,
                focusNode: confirmPasswordFocus,
                isVisible: isConfirmPasswordVisible,
                onVisibilityToggle: () {
                  setState(() {
                    isConfirmPasswordVisible = !isConfirmPasswordVisible;
                  });
                },
                hint: "Confirm new password",
                onSubmitted: (_) {
                  if (_isFormValid()) {}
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
                  title: isLoading ? "Changing..." : "Change Password",
                  onTap: null,
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isVisible,
    required VoidCallback onVisibilityToggle,
    required String hint,
    required Function(String) onSubmitted,
  }) {
    return AppTextField2(
      controller: controller,
      focusNode: focusNode,
      isPassword: true,
      onSubmitted: onSubmitted,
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
