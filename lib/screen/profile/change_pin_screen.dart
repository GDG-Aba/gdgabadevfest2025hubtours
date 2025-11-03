import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart'; // Add for Riverpod ConsumerStatefulWidget
import 'package:dio/dio.dart'; // Add for making HTTP requests
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// Import necessary dependencies from the CardRelatedIssuesScreen example:
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';

// 1. Change to ConsumerStatefulWidget to access Riverpod providers
class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

// 2. Change to ConsumerState
class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  // Focus nodes and controllers
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController newPinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();

  final FocusNode passwordFocus = FocusNode();
  final FocusNode newPinFocus = FocusNode();
  final FocusNode confirmPinFocus = FocusNode();

  // State variables
  bool isPasswordVisible = false;
  bool isNewPinVisible = false;
  bool isConfirmPinVisible = false;
  bool isLoading = false;

  // PIN validation
  bool pinsMatch = false;
  bool hasValidLength = false;
  bool isNotSequential = false;
  bool isNotRepeating = false;

  static const int pinLength = 4;
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>(); // Added form key

  // API Endpoint
  static const String _pinChangeUrl = 'https://maxplug.xyz/app/change/pin';

  @override
  void initState() {
    super.initState();
    newPinController.addListener(_validateNewPin);
    confirmPinController.addListener(_checkPinMatch);
  }

  @override
  void dispose() {
    passwordController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    passwordFocus.dispose();
    newPinFocus.dispose();
    confirmPinFocus.dispose();
    super.dispose();
  }

  // --- Validation Logic (Unchanged) ---

  void _validateNewPin() {
    final pin = newPinController.text;
    setState(() {
      hasValidLength = pin.length == pinLength;
      isNotSequential = !_isSequentialPin(pin);
      isNotRepeating = !_isRepeatingPin(pin);
    });
    _checkPinMatch();
  }

  void _checkPinMatch() {
    setState(() {
      pinsMatch =
          newPinController.text.isNotEmpty &&
          newPinController.text == confirmPinController.text;
    });
  }

  bool _isSequentialPin(String pin) {
    if (pin.length != pinLength) return false;

    final sequences = [
      '0123',
      '1234',
      '2345',
      '3456',
      '4567',
      '5678',
      '6789',
      '9876',
      '8765',
      '7654',
      '6543',
      '5432',
      '4321',
      '3210',
    ];

    return sequences.contains(pin);
  }

  bool _isRepeatingPin(String pin) {
    if (pin.length != pinLength) return false;

    final firstDigit = pin[0];
    return pin.split('').every((digit) => digit == firstDigit);
  }

  bool _isFormValid() {
    return passwordController.text.isNotEmpty &&
        newPinController.text.length == pinLength &&
        confirmPinController.text.length == pinLength &&
        hasValidLength &&
        isNotSequential &&
        isNotRepeating &&
        pinsMatch;
  }

  // --- API Call Implementation (Refactored) ---
  Future<void> _changePin() async {
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            const NotificationData(
              title: 'Validation Error',
              message:
                  'Please fill all fields correctly, ensuring PINs match and meet requirements.',
              color: Colors.red,
              icon: Icons.info_outline,
            ),
          );
      return;
    }

    setState(() => isLoading = true);
    // Use the authenticated Dio client provided by Riverpod
    // final dio = ref.read(authenticatedDioProvider);
    final dio = ref.read(apiServiceProvider);

    // Payload structure matching the curl request:
    final payload = {
      "password": passwordController.text.trim(),
      "new_pin": newPinController.text.trim(),
      "new_pin_confirmation": confirmPinController.text.trim(),
    };

    try {
      // 2. Make the POST request
      final response = await dio.post(_pinChangeUrl, data: payload);

      // 3. Handle successful response (assuming 200 OK for successful update)
      if (response.statusCode == 200 || response.statusCode == 201) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success!',
                message:
                    response.data['message'] ??
                    'Your PIN has been successfully changed.',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        // Clear fields on success
        passwordController.clear();
        newPinController.clear();
        confirmPinController.clear();
        // Optionally navigate back after a short delay
        // Future.delayed(const Duration(seconds: 2), () => Navigator.pop(context));
      } else {
        // Handle unexpected success status codes
        throw Exception('Unexpected response status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // 4. Handle Dio-specific errors
      // Attempt to extract meaningful error message from the response body
      final errorMessage =
          e.response?.data?['error'] ??
          e.response?.data?['detail'] ??
          e.response?.data?['message'] ??
          'Failed to connect to server or request error.';

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'PIN change failed: $errorMessage',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      // 5. Handle all other unexpected errors
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Unexpected Error!',
              message: 'An unexpected error occurred: ${e.toString()}',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // --- UI Build Methods ---
  @override
  Widget build(BuildContext context) {
    final formValid = _isFormValid();
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: const CustomAppbar(title: "Change PIN"),
      body: Stack(
        // Wrap body in Stack to include NotificationTab
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Form(
                // Wrap fields in a Form widget
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // Account Password Field
                    AppText.body(
                      "Account Password",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 8),
                    _buildPinField(
                      controller: passwordController,
                      focusNode: passwordFocus,
                      isVisible: isPasswordVisible,
                      onVisibilityToggle: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                      hint: "Enter your account password",
                      isPin: false,
                      onCompleted: () {
                        FocusScope.of(context).requestFocus(newPinFocus);
                      },
                      validator:
                          (value) =>
                              value!.isEmpty
                                  ? 'Please enter your password'
                                  : null,
                    ),
                    SizedBox(height: 16.h),

                    // New PIN
                    AppText.body(
                      "New PIN",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 8),
                    _buildPinField(
                      controller: newPinController,
                      focusNode: newPinFocus,
                      isVisible: isNewPinVisible,
                      onVisibilityToggle: () {
                        setState(() {
                          isNewPinVisible = !isNewPinVisible;
                        });
                      },
                      hint: "Enter new PIN",
                      onCompleted: () {
                        FocusScope.of(context).requestFocus(confirmPinFocus);
                      },
                      validator: (value) {
                        if (value!.length != pinLength)
                          return 'PIN must be $pinLength digits';
                        if (!isNotRepeating)
                          return 'PIN cannot be repeating (e.g., 1111)';
                        if (!isNotSequential)
                          return 'PIN cannot be sequential (e.g., 1234)';
                        return null;
                      },
                    ),

                    const SizedBox(height: 8),
                    _buildPinStrengthIndicators(),

                    SizedBox(height: 16.h),

                    AppText.body(
                      "Confirm New PIN",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    const SizedBox(height: 8),
                    _buildPinField(
                      controller: confirmPinController,
                      focusNode: confirmPinFocus,
                      isVisible: isConfirmPinVisible,
                      onVisibilityToggle: () {
                        setState(() {
                          isConfirmPinVisible = !isConfirmPinVisible;
                        });
                      },
                      hint: "Confirm new PIN",
                      onCompleted: () {
                        if (formValid) {
                          _changePin();
                        }
                      },
                      validator: (value) {
                        if (value!.length != pinLength)
                          return 'PIN must be $pinLength digits';
                        if (!pinsMatch) return 'PINs do not match';
                        return null;
                      },
                    ),

                    // PIN Match Indicator
                    if (confirmPinController.text.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildValidationRow(
                        pinsMatch,
                        pinsMatch ? "PINs match" : "PINs don't match",
                      ),
                    ],
                    SizedBox(height: 32.h),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AppButton.primary(
                        title: isLoading ? "Changing PIN..." : "Change PIN",
                        onTap:
                            isLoading
                                ? null
                                : _changePin, // Use the Riverpod method
                        isLoading: isLoading,
                      ),
                    ),

                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ),
          const NotificationTab(), // Added NotificationTab at the root of the Stack
        ],
      ),
    );
  }

  // Helper widgets (unchanged, but moved here for completeness)

  Widget _buildValidationRow(bool isValid, String text) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle : Icons.cancel,
          color: isValid ? Colors.green : Colors.red,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: isValid ? Colors.green : Colors.red,
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildPinStrengthIndicators() {
    if (newPinController.text.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValidationRow(hasValidLength, "Must be $pinLength digits"),
        SizedBox(height: 4.h),
        _buildValidationRow(
          isNotRepeating,
          "Must not be repeating (e.g., 1111)",
        ),
        SizedBox(height: 4.h),
        _buildValidationRow(
          isNotSequential,
          "Must not be sequential (e.g., 1234, 4321)",
        ),
      ],
    );
  }

  Widget _buildPinField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isVisible,
    required VoidCallback onVisibilityToggle,
    required String hint,
    required VoidCallback onCompleted,
    String? Function(String?)? validator, // Added optional validator
    bool isPin = true,
  }) {
    final int? maxLength = isPin ? pinLength : null;
    final TextInputType keyboardType =
        isPin ? TextInputType.number : TextInputType.text;

    final List<TextInputFormatter> formatter =
        isPin ? [FilteringTextInputFormatter.digitsOnly] : [];

    return AppTextField2(
      controller: controller,
      focusNode: focusNode,
      isPassword: !isVisible,
      keyboardType: keyboardType,
      maxLength: maxLength,
      formatter: formatter,
      hint: hint,
      suffixIcon: IconButton(
        icon: Icon(
          isVisible ? Icons.visibility : Icons.visibility_off,
          color: Colors.grey,
        ),
        onPressed: onVisibilityToggle,
      ),
      onChanged: (value) {
        if (isPin) {
          if (value.length == pinLength) {
            onCompleted();
          }
        }
        setState(() {});
      },
      onSubmitted: (value) {
        onCompleted();
      },
      // Pass the validator function
      validator: validator,
    );
  }
}
