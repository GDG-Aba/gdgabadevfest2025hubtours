import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart'; // Added: Riverpod import
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/savings_provider/savings_notifier.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

// Changed to ConsumerStatefulWidget
class SavingsScreenStep3 extends ConsumerStatefulWidget {
  final String targetAmount;
  final String targetName;
  final String category;
  final DateTime startDate;
  final DateTime maturityDate;
  final TimeOfDay time;
  final String frequency;
  final bool disableInterest;
  final String paymentMethod;
  final String preferredAmount;

  SavingsScreenStep3({
    super.key,
    this.targetAmount = '₦20,000.00',
    this.targetName = 'Car Savings Plan',
    this.category = 'Fixed',
    DateTime? startDate,
    DateTime? maturityDate,
    TimeOfDay? time,
    this.frequency = 'Weekly',
    this.disableInterest = true,
    this.paymentMethod = 'MaxPlug Wallet',
    this.preferredAmount = '₦10,200',
  }) : startDate = startDate ?? DateTime.now(),
       maturityDate =
           maturityDate ?? DateTime.now().add(const Duration(days: 30)),
       time = time ?? const TimeOfDay(hour: 21, minute: 0);

  @override
  ConsumerState<SavingsScreenStep3> createState() => _SavingsScreenStep3State();
}

// Changed to ConsumerState
class _SavingsScreenStep3State extends ConsumerState<SavingsScreenStep3> {
  final dateFormatter = DateFormat('dd MMM');

  // Helper function to clean the targetAmount string and convert it to an integer
  int _cleanAmountString(String amountString) {
    // 1. Remove currency symbols (like ₦) and commas (,)
    // 2. Remove decimal part (if present, e.g., .00)
    final cleanedString =
        amountString
            .replaceAll(
              RegExp(r'[^\d\.]'),
              '',
            ) // Remove non-digit, non-dot characters
            .split('.') // Split by decimal point
            .first; // Take only the integer part

    return int.tryParse(cleanedString) ?? 0;
  }

  // Refactored to catch the generic Exception thrown by the Notifier safely
  void _handleContinue(String pin) async {
    // Data preparation
    final savingName = widget.targetName;
    final interestCategory = widget.category;
    final amount = _cleanAmountString(widget.targetAmount);
    // Format maturityDate to required "YYYY-MM-DD" string
    final withdrawalDate = DateFormat('yyyy-MM-dd').format(widget.maturityDate);

    // Basic validation check (ensure mandatory fields are plausible)
    if (savingName.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Target name and amount must be valid."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show a loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Creating your savings plan..."),
            ],
          ),
        );
      },
    );

    try {
      // Ensure the provider name matches what build_runner generated
      // assuming the provider name is savingsNotifierProvider
      final savingsNotifier = ref.read(savingsNotifierProvider.notifier);

      // API call to create the savings plan
      final result = await savingsNotifier.createSavingsPlan(
        savingName: savingName,
        interestCategory: interestCategory,
        amount: amount,
        pin: pin,
        withdrawalDate: withdrawalDate,
      );

      // Dismiss the loading dialog
      Navigator.pop(context);

      // Show the final result in a success dialog
      print('result');
      print(result);
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Success!"),
              content: Text(
                result['message'] ??
                    "Your savings plan has been successfully created.",
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Optionally navigate the user away from this screen
                  },
                  child: const Text("OK"),
                ),
              ],
            ),
      );
    } catch (e) {
      // This catches the Exception thrown by the SavingsNotifier.
      // The Notifier safely extracted the error message and wrapped it.

      // Dismiss the loading dialog
      Navigator.pop(context);

      // Clean up the error message from the Exception wrapper (e.g., removing 'Exception: ')
      String errorMessage = e.toString().replaceFirst('Exception: ', '');

      _showErrorDialog(errorMessage);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Error"),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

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
      ],
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    bool isAmount = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText.body(
            label,
            fontSize: 14.sp,
            color: Colors.black,
            fontWeight: FontWeight.w400,
          ),
          AppText.body(
            value,
            fontSize: 14.sp,
            color: isAmount ? primaryLight : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    // Format TimeOfDay to a 12-hour string (e.g., 09:00 PM)
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('h:mm a').format(dt);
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
                  AppText.body(
                    'Reach your financial goals with ease',
                    fontSize: 15.sp,
                    color: Colors.black,
                  ),
                  const SizedBox(height: 24),
                  _buildProgressIndicator(),
                  const SizedBox(height: 30),
                  AppText.body(
                    widget.targetAmount,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryLight,
                  ),

                  const SizedBox(height: 20),

                  // Summary Details
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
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
                    child: Column(
                      children: [
                        _buildSummaryItem(
                          label: 'Target Name',
                          value: widget.targetName,
                        ),
                        _buildSummaryItem(
                          label: 'Category',
                          value: widget.category,
                        ),
                        _buildSummaryItem(
                          label: 'Start Date',
                          value: dateFormatter.format(widget.startDate),
                        ),
                        _buildSummaryItem(
                          label: 'Maturity Date',
                          value: dateFormatter.format(widget.maturityDate),
                        ),
                        _buildSummaryItem(
                          label: 'Time',
                          value: _formatTime(widget.time),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Additional Details
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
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
                    child: Column(
                      children: [
                        _buildSummaryItem(
                          label: 'Frequency',
                          value: widget.frequency,
                        ),
                        _buildSummaryItem(
                          label: 'Disable interest',
                          value: widget.disableInterest ? 'Off' : 'On',
                        ),
                        _buildSummaryItem(
                          label: 'Payment Method',
                          value: widget.paymentMethod,
                        ),
                        _buildSummaryItem(
                          label: 'Preferred Amount',
                          value: widget.preferredAmount,
                          isAmount: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: AppButton.primary(
              title: "Confirm and Start Saving",
              onTap: () async {
                String? pin = await PinKeypad.show(
                  context,
                  title: 'Secure Access',
                  subtitle: 'Please enter your 4-digit PIN to continue',
                  accentColor: primary,
                );

                // Check if a PIN was entered. If not, the user likely canceled.
                if (pin != null && pin.isNotEmpty) {
                  print('pin: $pin');

                  // Now passing the pin to the handler
                  _handleContinue(pin);
                }
              },
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
