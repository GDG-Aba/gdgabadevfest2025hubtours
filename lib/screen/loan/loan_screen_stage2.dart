import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/loan_provider/loan_application_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class LoanStage2Screen extends ConsumerStatefulWidget {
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
  ConsumerState<LoanStage2Screen> createState() => _LoanStage2ScreenState();
}

class _LoanStage2ScreenState extends ConsumerState<LoanStage2Screen> {
  // Form controllers
  final TextEditingController monthlyIncomeController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController accountNameController = TextEditingController();

  // Focus nodes
  final FocusNode monthlyIncomeFocus = FocusNode();
  final FocusNode accountNumberFocus = FocusNode();
  final FocusNode accountNameFocus = FocusNode();

  bool agreeToTerms = false;

  // Dropdown selections
  String? selectedEmploymentStatus;
  String? selectedLoanDuration;
  String? selectedRepaymentFrequency;
  String? selectedBankName;

  // Dropdown options
  final List<String> employmentStatusOptions = [
    'Employed',
    'Self-Employed',
    'Business Owner',
    'Contract Worker',
    'Unemployed',
  ];

  final List<String> loanDurationOptions = [
    '3 months',
    '6 months',
    '9 months',
    '12 months',
    '18 months',
    '24 months',
  ];

  final List<String> repaymentFrequencyOptions = [
    'Weekly',
    'Bi-Weekly',
    'Monthly',
  ];

  final List<String> bankNameOptions = [
    'Access Bank',
    'First Bank',
    'GTBank',
    'UBA',
    'Zenith Bank',
    'Ecobank',
    'Fidelity Bank',
    'FCMB',
    'Stanbic IBTC',
    'Sterling Bank',
    'Union Bank',
    'Wema Bank',
    'Polaris Bank',
    'Keystone Bank',
  ];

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

  @override
  void dispose() {
    monthlyIncomeController.dispose();
    accountNumberController.dispose();
    accountNameController.dispose();
    monthlyIncomeFocus.dispose();
    accountNumberFocus.dispose();
    accountNameFocus.dispose();
    super.dispose();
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

  bool _validateForm() {
    if (selectedEmploymentStatus == null) {
      _showError('Please select employment status');
      return false;
    }
    if (monthlyIncomeController.text.trim().isEmpty) {
      _showError('Please enter monthly income');
      return false;
    }
    if (selectedLoanDuration == null) {
      _showError('Please select loan duration');
      return false;
    }
    if (selectedRepaymentFrequency == null) {
      _showError('Please select repayment frequency');
      return false;
    }
    if (accountNumberController.text.trim().isEmpty) {
      _showError('Please enter account number');
      return false;
    }
    if (accountNumberController.text.trim().length != 10) {
      _showError('Account number must be 10 digits');
      return false;
    }
    if (selectedBankName == null) {
      _showError('Please select bank name');
      return false;
    }
    if (accountNameController.text.trim().isEmpty) {
      _showError('Please enter account name');
      return false;
    }
    if (!agreeToTerms) {
      _showError('Please agree to terms and conditions');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: 'Validation Error',
            message: message,
            color: Colors.red,
            icon: Icons.error,
          ),
        );
  }

  Future<void> _submitLoanApplication() async {
    if (!_validateForm()) return;

    final monthlyIncome = double.tryParse(monthlyIncomeController.text.trim());
    if (monthlyIncome == null || monthlyIncome <= 0) {
      _showError('Please enter a valid monthly income');
      return;
    }

    final response = await ref
        .read(loanApplicationProvider.notifier)
        .submitLoanApplication(
          loanAmount: currentLoanAmount,
          loanPurpose: widget.purpose,
          employmentStatus: selectedEmploymentStatus!,
          monthlyIncome: monthlyIncome,
          loanDuration: selectedLoanDuration!,
          repaymentFrequency: selectedRepaymentFrequency!,
          accountNumber: accountNumberController.text.trim(),
          bankName: selectedBankName!,
          accountName: accountNameController.text.trim(),
        );

    if (mounted) {
      if (response.isSuccess) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success!',
                message: response.message,
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        // Navigate to success screen or back
        await Future.delayed(Duration(seconds: 2));
        if (mounted) {
          ref.read(routerProvider).pushNamed(successScreen, extra: response);
        }
      } else {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Application Failed',
                message: response.message,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loanState = ref.watch(loanApplicationProvider);

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Loan Application"),
      body: Stack(
        children: [
          Padding(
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
                                "Repayment Period (Days)",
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

                        // Employment Status
                        AppText.body(
                          "Employment Status",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        _buildDropdown(
                          value: selectedEmploymentStatus,
                          items: employmentStatusOptions,
                          hint: "Select Employment Status",
                          onChanged:
                              (value) => setState(
                                () => selectedEmploymentStatus = value,
                              ),
                        ),

                        SizedBox(height: 16.h),

                        // Monthly Income
                        AppText.body(
                          "Monthly Income",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        AppTextField2(
                          controller: monthlyIncomeController,
                          focusNode: monthlyIncomeFocus,
                          keyboardType: TextInputType.number,
                          hint: "Enter monthly income",
                        ),

                        SizedBox(height: 16.h),

                        // Loan Duration
                        AppText.body(
                          "Loan Duration",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        _buildDropdown(
                          value: selectedLoanDuration,
                          items: loanDurationOptions,
                          hint: "Select Loan Duration",
                          onChanged:
                              (value) =>
                                  setState(() => selectedLoanDuration = value),
                        ),

                        SizedBox(height: 16.h),

                        // Repayment Frequency
                        AppText.body(
                          "Repayment Frequency",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        _buildDropdown(
                          value: selectedRepaymentFrequency,
                          items: repaymentFrequencyOptions,
                          hint: "Select Repayment Frequency",
                          onChanged:
                              (value) => setState(
                                () => selectedRepaymentFrequency = value,
                              ),
                        ),

                        SizedBox(height: 16.h),

                        // Account Number
                        AppText.body(
                          "Account Number",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        AppTextField2(
                          controller: accountNumberController,
                          focusNode: accountNumberFocus,
                          keyboardType: TextInputType.number,
                          hint: "Enter 10-digit account number",
                          maxLength: 10,
                        ),

                        SizedBox(height: 16.h),

                        // Bank Name
                        AppText.body(
                          "Bank Name",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        _buildDropdown(
                          value: selectedBankName,
                          items: bankNameOptions,
                          hint: "Select Bank",
                          onChanged:
                              (value) =>
                                  setState(() => selectedBankName = value),
                        ),

                        SizedBox(height: 16.h),

                        // Account Name
                        AppText.body(
                          "Account Name",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 8.h),
                        AppTextField2(
                          controller: accountNameController,
                          focusNode: accountNameFocus,
                          keyboardType: TextInputType.name,
                          hint: "Enter account name",
                        ),

                        SizedBox(height: 32.h),

                        // Terms and conditions
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap:
                                  () => setState(
                                    () => agreeToTerms = !agreeToTerms,
                                  ),
                              child: Container(
                                width: 24.w,
                                height: 24.h,
                                decoration: BoxDecoration(
                                  color:
                                      agreeToTerms
                                          ? secondary
                                          : Colors.transparent,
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
                  padding: EdgeInsets.only(
                    bottom: 40.h,
                    left: 20.w,
                    right: 20.w,
                  ),
                  child: AppButton.primary(
                    title:
                        loanState.isSubmitting ? "Submitting..." : "Apply Now",
                    onTap:
                        loanState.isSubmitting ? null : _submitLoanApplication,
                  ),
                ),
              ],
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: black, width: 0.8),
        borderRadius: BorderRadius.circular(10),
        color: scaffoldBackgroundColor,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: AppText.body(hint, fontSize: 14.sp, color: Colors.grey),
          items:
              items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: AppText.body(item, fontSize: 14.sp),
                );
              }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
