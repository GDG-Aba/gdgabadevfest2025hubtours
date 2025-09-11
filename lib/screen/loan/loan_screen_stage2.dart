import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:timeline_tile/timeline_tile.dart';

class LoanStage2Screen extends StatefulWidget {
  final double loanAmount;
  final int repaymentPeriod;
  final String purpose;

  const LoanStage2Screen({
    super.key,
    required this.loanAmount,
    required this.repaymentPeriod,
    required this.purpose,
  });

  @override
  State<LoanStage2Screen> createState() => _LoanStage2ScreenState();
}

class _LoanStage2ScreenState extends State<LoanStage2Screen> {
  bool agreeToTerms = true;
  bool autoDebit = true;

  // Loan amount range
  final double minAmount = 10000;
  final double maxAmount = 1000000;
  final double amountStep = 5000;

  // Repayment period range (in days)
  final int minPeriod = 30;
  final int maxPeriod = 365;
  final int periodStep = 30;

  late double currentLoanAmount;
  late int currentRepaymentPeriod;

  @override
  void initState() {
    super.initState();
    currentLoanAmount = widget.loanAmount;
    currentRepaymentPeriod = widget.repaymentPeriod;
  }

  void _incrementAmount() {
    setState(() {
      if (currentLoanAmount < maxAmount) {
        currentLoanAmount = (currentLoanAmount + amountStep).clamp(
          minAmount,
          maxAmount,
        );
      }
    });
  }

  void _decrementAmount() {
    setState(() {
      if (currentLoanAmount > minAmount) {
        currentLoanAmount = (currentLoanAmount - amountStep).clamp(
          minAmount,
          maxAmount,
        );
      }
    });
  }

  void _incrementPeriod() {
    setState(() {
      if (currentRepaymentPeriod < maxPeriod) {
        currentRepaymentPeriod = (currentRepaymentPeriod + periodStep).clamp(
          minPeriod,
          maxPeriod,
        );
      }
    });
  }

  void _decrementPeriod() {
    setState(() {
      if (currentRepaymentPeriod > minPeriod) {
        currentRepaymentPeriod = (currentRepaymentPeriod - periodStep).clamp(
          minPeriod,
          maxPeriod,
        );
      }
    });
  }

  String _formatAmount(double amount) {
    return "₦${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}";
  }

  // Calculate loan breakdown
  double _calculateInterest() {
    // Simple interest calculation: (Principal * Rate * Time) / 100
    // Assuming 20% annual interest rate
    double annualRate = 20.0;
    double timeInYears = currentRepaymentPeriod / 365.0;
    return (currentLoanAmount * annualRate * timeInYears) / 100;
  }

  double _calculateTotalRepayment() {
    return currentLoanAmount + _calculateInterest();
  }

  String _calculateDueDate() {
    DateTime dueDate = DateTime.now().add(
      Duration(days: currentRepaymentPeriod),
    );
    List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return "${dueDate.day.toString().padLeft(2, '0')} ${months[dueDate.month - 1]}";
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
                                _formatAmount(currentLoanAmount),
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
                            fontSize: 15.sp,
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
                                "$currentRepaymentPeriod",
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

                    SizedBox(height: 40.h),

                    // Stage 2/2
                    AppText.body(
                      "Stage 2/2",
                      fontSize: 14.sp,
                      color: Colors.grey.shade600,
                    ),
                    SizedBox(height: 10.h),

                    Container(
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.only(left: 20, right: 20, bottom: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBreakdownItem(
                            "Original Amount",
                            _formatAmount(currentLoanAmount),
                            true,
                          ),
                          _buildBreakdownItem(
                            "Interest",
                            _formatAmount(_calculateInterest()),
                            false,
                          ),
                          _buildBreakdownItem(
                            "Repayment",
                            _formatAmount(_calculateTotalRepayment()),
                            false,
                          ),
                          _buildBreakdownItem(
                            "Due Date",
                            _calculateDueDate(),
                            false,
                            isLast: true,
                          ),

                          // Auto Debit Section
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                autoDebit = !autoDebit;
                              });
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 20.h,
                                  decoration: BoxDecoration(
                                    color:
                                        autoDebit
                                            ? secondary
                                            : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: AnimatedAlign(
                                    duration: Duration(milliseconds: 200),
                                    alignment:
                                        autoDebit
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                    child: Container(
                                      width: 15.w,
                                      height: 15.h,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                AppText.body(
                                  "Auto Debit",
                                  fontSize: 16.sp,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Loan Breakdown
                    SizedBox(height: 40.h),

                    // Terms and conditions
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
                onTap: agreeToTerms ? () {} : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownItem(
    String label,
    String value,
    bool isFirst, {
    bool isLast = false,
  }) {
    return SizedBox(
      height: 50,
      child: TimelineTile(
        alignment: TimelineAlign.start,
        lineXY: 0.1,
        isFirst: isFirst,
        isLast: isLast,
        indicatorStyle: IndicatorStyle(
          indicator: Container(
            height: 10.h,
            width: 10.w,
            decoration: BoxDecoration(
              color: primaryLight,
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(5),
            child: Container(
              height: 5,
              width: 5,
              decoration: BoxDecoration(color: white, shape: BoxShape.circle),
            ),
          ),
        ),
        beforeLineStyle: const LineStyle(color: Colors.grey, thickness: 1),
        endChild: Container(
          margin: EdgeInsets.only(left: 20.w, bottom: isLast ? 0 : 5.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.body(label, fontSize: 14.sp, color: Colors.black87),
              AppText.body(
                value,
                fontSize: 15.sp,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
