import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class SavingsScreenStep3 extends StatefulWidget {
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
    this.targetName = '₦9,000',
    this.category = '₦1,200',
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
  State<SavingsScreenStep3> createState() => _SavingsScreenStep3State();
}

class _SavingsScreenStep3State extends State<SavingsScreenStep3> {
  final dateFormatter = DateFormat('dd MMM');
  final timeFormatter = DateFormat('HH:mm');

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
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:${minute}pm';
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
                          isAmount: true,
                        ),
                        _buildSummaryItem(
                          label: 'Category',
                          value: widget.category,
                          isAmount: true,
                        ),
                        _buildSummaryItem(
                          label: 'Start Date',
                          value: widget.preferredAmount,
                          isAmount: true,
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: AppButton.primary(title: "Next", onTap: () {}),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
