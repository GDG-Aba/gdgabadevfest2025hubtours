import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/loan/loan_screen_stage2.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class LoanScreen extends StatefulWidget {
  const LoanScreen({super.key});

  @override
  State<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends State<LoanScreen> {
  double loanAmount = 100000;
  int repaymentPeriod = 60;
  final TextEditingController purposeController = TextEditingController();
  bool agreeToTerms = true;

  // Loan amount range
  final double minAmount = 10000;
  final double maxAmount = 1000000;
  final double amountStep = 5000;

  // Repayment period range (in days)
  final int minPeriod = 30;
  final int maxPeriod = 365;
  final int periodStep = 30;

  void _incrementAmount() {
    setState(() {
      if (loanAmount < maxAmount) {
        loanAmount = (loanAmount + amountStep).clamp(minAmount, maxAmount);
      }
    });
  }

  void _decrementAmount() {
    setState(() {
      if (loanAmount > minAmount) {
        loanAmount = (loanAmount - amountStep).clamp(minAmount, maxAmount);
      }
    });
  }

  void _incrementPeriod() {
    setState(() {
      if (repaymentPeriod < maxPeriod) {
        repaymentPeriod = (repaymentPeriod + periodStep).clamp(
          minPeriod,
          maxPeriod,
        );
      }
    });
  }

  void _decrementPeriod() {
    setState(() {
      if (repaymentPeriod > minPeriod) {
        repaymentPeriod = (repaymentPeriod - periodStep).clamp(
          minPeriod,
          maxPeriod,
        );
      }
    });
  }

  String _formatAmount(double amount) {
    return "₦${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // Loan Amount Section
                    Center(
                      child: Column(
                        children: [
                          AppText.body(
                            "Loan Amount",
                            fontSize: 16.sp,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: _decrementAmount,
                                child: Container(
                                  width: 40.w,
                                  height: 40.h,
                                  decoration: BoxDecoration(
                                    color: secondary,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Icon(
                                    Icons.remove,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              SizedBox(width: 24.w),
                              AppText.body(
                                _formatAmount(loanAmount),
                                fontSize: 30.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                              SizedBox(width: 24.w),
                              GestureDetector(
                                onTap: _incrementAmount,
                                child: Container(
                                  width: 40.w,
                                  height: 40.h,
                                  decoration: BoxDecoration(
                                    color: secondary,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Repayment Period Section
                    Center(
                      child: Column(
                        children: [
                          AppText.body(
                            "Repayment Period",
                            fontSize: 14.sp,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: _decrementPeriod,
                                child: Container(
                                  width: 30.w,
                                  height: 30.h,
                                  decoration: BoxDecoration(
                                    color: secondary,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Icon(
                                    Icons.chevron_left,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              SizedBox(width: 32.w),
                              AppText.body(
                                "$repaymentPeriod",
                                fontSize: 30.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                              SizedBox(width: 32.w),
                              GestureDetector(
                                onTap: _incrementPeriod,
                                child: Container(
                                  width: 30.w,
                                  height: 30.h,
                                  decoration: BoxDecoration(
                                    color: secondary,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Icon(
                                    Icons.chevron_right,
                                    color: white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          AppText.body(
                            "days",
                            fontSize: 14.sp,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // Stage indicator
                    AppText.body(
                      "Stage 1/2",
                      fontSize: 14.sp,
                      color: Colors.grey.shade600,
                    ),
                    SizedBox(height: 8.h),

                    // Purpose section
                    AppText.body(
                      "Purpose",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    SizedBox(height: 8.h),
                    AppTextField2(
                      controller: purposeController,
                      maxLines: 3,
                      borderColor: scaffoldBackgroundColor,
                      hint: "Enter Purpose",
                    ),

                    SizedBox(height: 40.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              agreeToTerms = !agreeToTerms;
                            });
                          },
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color:
                                  agreeToTerms ? secondary : Colors.transparent,
                              border: Border.all(
                                color:
                                    agreeToTerms
                                        ? secondary
                                        : Colors.grey.shade400,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child:
                                agreeToTerms
                                    ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16,
                                    )
                                    : null,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(text: "I agree to the "),
                                TextSpan(
                                  text: "terms and conditions",
                                  style: TextStyle(
                                    color: secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ),

            // Apply Now Button
            Padding(
              padding: EdgeInsets.only(bottom: 40.h, left: 20.w, right: 20.w),
              child: AppButton.primary(
                title: "Apply Now",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => LoanStage2Screen(
                            loanAmount: loanAmount,
                            repaymentPeriod: repaymentPeriod,
                            purpose: purposeController.text,
                          ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    purposeController.dispose();
    super.dispose();
  }
}
