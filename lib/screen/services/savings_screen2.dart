import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/services/savings_screen3.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class SavingsScreenStep2 extends ConsumerStatefulWidget {
  const SavingsScreenStep2({super.key});

  @override
  ConsumerState<SavingsScreenStep2> createState() => _SavingsScreenStep2State();
}

class _SavingsScreenStep2State extends ConsumerState<SavingsScreenStep2> {
  final TextEditingController amountController = TextEditingController();
  bool disableInterest = false;
  bool agreeToTerms = false;

  Widget _buildProgressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            shape: BoxShape.circle,
          ),
        ),
        Container(width: 40, height: 2, color: Colors.grey[300]),
        Container(
          padding: EdgeInsets.all(2),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: primaryLight,
            shape: BoxShape.circle,
          ),
          child: Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(color: white, shape: BoxShape.circle),
          ),
        ),
        Container(width: 40, height: 2, color: Colors.grey[300]),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(
          'Preferred Amount to save',
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
        const SizedBox(height: 8),
        AppTextField1(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 8, right: 4),
            child: Container(
              width: 30.w,
              height: 30.h,
              decoration: BoxDecoration(
                color: primaryLight,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(child: AppText.amount("₦", color: white)),
            ),
          ),
          controller: amountController,
          keyboardType: TextInputType.number,
          hint: "Enter Amount",
        ),
      ],
    );
  }

  Widget _buildCustomToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 40,
        height: 20,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color:
              value
                  ? const Color(0xFF8BC34A).withOpacity(0.3)
                  : Colors.grey[300],
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              left: value ? 20 : 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? const Color(0xFF8BC34A) : Colors.grey[400],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterestOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCustomToggle(
          value: disableInterest,
          onChanged: (value) {
            setState(() {
              disableInterest = value;
            });
          },
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Disable interest on your savings',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              agreeToTerms = !agreeToTerms;
            });
          },
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: agreeToTerms ? Colors.grey[400] : Colors.transparent,
              border: Border.all(color: Colors.grey[400]!, width: 1.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child:
                agreeToTerms
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              AppText.body('I agree to the '),
              InkWell(
                splashColor: scaffoldBackgroundColor,
                highlightColor: scaffoldBackgroundColor,
                onTap: () {
                  ref.read(routerProvider).pushNamed(termsAndConditonScreen);
                },
                child: AppText.body(
                  'terms and conditions',
                  color: primaryLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Savings"),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      'Reach your financial goals with ease',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildProgressIndicator(),
                  const SizedBox(height: 32),
                  _buildAmountField(),
                  const SizedBox(height: 20),
                  _buildInterestOption(),
                  const SizedBox(height: 24),
                  _buildTermsCheckbox(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: AppButton.primary(
              title: "Next",
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SavingsScreenStep3()),
                );
              },
            ),
          ),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }
}
