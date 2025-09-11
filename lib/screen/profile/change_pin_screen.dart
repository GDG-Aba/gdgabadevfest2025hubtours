import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final TextEditingController currentPinController = TextEditingController();
  final TextEditingController newPinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();

  final FocusNode currentPinFocus = FocusNode();
  final FocusNode newPinFocus = FocusNode();
  final FocusNode confirmPinFocus = FocusNode();

  bool isCurrentPinVisible = false;
  bool isNewPinVisible = false;
  bool isConfirmPinVisible = false;
  bool isLoading = false;

  // PIN validation
  bool pinsMatch = false;
  bool hasValidLength = false;
  bool isNotSequential = false;
  bool isNotRepeating = false;

  static const int pinLength = 4;

  @override
  void initState() {
    super.initState();
    newPinController.addListener(_validateNewPin);
    confirmPinController.addListener(_checkPinMatch);
  }

  @override
  void dispose() {
    currentPinController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    currentPinFocus.dispose();
    newPinFocus.dispose();
    confirmPinFocus.dispose();
    super.dispose();
  }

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
      // '2345',
      // '3456',
      // '4567',
      // '5678',
      // '6789',
      // '9876',
      // '8765',
      // '7654',
      // '6543',
      // '5432',
      // '4321',
      // '3210',
    ];

    return sequences.contains(pin);
  }

  bool _isRepeatingPin(String pin) {
    if (pin.length != pinLength) return false;

    final firstDigit = pin[0];
    return pin.split('').every((digit) => digit == firstDigit);
  }

  bool _isFormValid() {
    return currentPinController.text.length == pinLength &&
        newPinController.text.length == pinLength &&
        confirmPinController.text.length == pinLength &&
        hasValidLength &&
        isNotSequential &&
        isNotRepeating &&
        pinsMatch;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Change PIN"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              AppText.body(
                "Current PIN",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              _buildPinField(
                controller: currentPinController,
                focusNode: currentPinFocus,
                isVisible: isCurrentPinVisible,
                onVisibilityToggle: () {
                  setState(() {
                    isCurrentPinVisible = !isCurrentPinVisible;
                  });
                },
                hint: "Enter current PIN",
                onCompleted: () {
                  FocusScope.of(context).requestFocus(newPinFocus);
                },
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
              ),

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
                  if (_isFormValid()) {}
                },
              ),

              // PIN Match Indicator
              if (confirmPinController.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      pinsMatch ? Icons.check_circle : Icons.cancel,
                      color: pinsMatch ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      pinsMatch ? "PINs match" : "PINs don't match",
                      style: TextStyle(
                        color: pinsMatch ? Colors.green : Colors.red,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 32.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(title: "Change PIN", onTap: null),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPinField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isVisible,
    required VoidCallback onVisibilityToggle,
    required String hint,
    required VoidCallback onCompleted,
  }) {
    return AppTextField2(
      controller: controller,
      focusNode: focusNode,
      isPassword: true,
      keyboardType: TextInputType.number,
      maxLength: pinLength,
      formatter: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        if (value.length == pinLength) {
          onCompleted();
        }
      },
    );
  }
}
