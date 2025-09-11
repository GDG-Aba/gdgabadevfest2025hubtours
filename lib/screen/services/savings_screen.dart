import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/screen/services/savings_screen2.dart';
import 'package:maxplug/screen/services/widget/savings_category_sheet.dart';
import 'package:maxplug/screen/services/widget/savings_frequency_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController targetNameController = TextEditingController();

  String? selectedCategory;
  DateTime? startDate;
  DateTime? maturityDate;
  String? selectedFrequency;

  final dateFormatter = DateFormat('dd/MM/yyyy');

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          isStartDate
              ? (startDate ?? DateTime.now())
              : (maturityDate ?? DateTime.now().add(const Duration(days: 30))),
      firstDate: isStartDate ? DateTime.now() : (startDate ?? DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: const Color(0xFF8BC34A)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          startDate = picked;
          if (maturityDate != null && maturityDate!.isBefore(picked)) {
            maturityDate = null;
          }
        } else {
          maturityDate = picked;
        }
      });
    }
  }

  void _showCategoryBottomSheet() {
    CategoryBottomSheet.show(
      context: context,
      selectedCategory: selectedCategory,
      onCategorySelected: (String category) {
        setState(() {
          selectedCategory = category;
        });
      },
    );
  }

  void _showFrequencyBottomSheet() {
    FrequencyBottomSheet.show(
      context: context,
      selectedFrequency: selectedFrequency,
      onFrequencySelected: (String frequency) {
        setState(() {
          selectedFrequency = frequency;
        });
      },
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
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
          'How much is your aim',
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
        ),
        SizedBox(height: 8.h),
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

  Widget _buildDropdownField(
    String label,
    String? value,
    String hintText,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(
          label,
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? hintText,
                    style: TextStyle(
                      fontSize: 14,
                      color: value != null ? Colors.black : Colors.grey[400],
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime? date, bool isStartDate) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.body(
            label,
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () => _selectDate(isStartDate),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      date != null ? dateFormatter.format(date) : 'Select date',
                      style: TextStyle(
                        fontSize: 14,
                        color: date != null ? Colors.black : Colors.grey[400],
                      ),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: AppText.body(
                      'Reach your financial goals with ease',
                      fontSize: 16.sp,
                      color: black,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  _buildProgressIndicator(),
                  const SizedBox(height: 32),
                  _buildAmountField(),
                  SizedBox(height: 20.h),
                  AppText.body(
                    "Target Name (optional)",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField1(
                    controller: targetNameController,
                    hint: "Enter Target Name",
                  ),
                  SizedBox(height: 20.h),
                  _buildDropdownField(
                    'Select Category',
                    selectedCategory,
                    'Select category',
                    _showCategoryBottomSheet,
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    children: [
                      _buildDateField('Start Date', startDate, true),
                      const SizedBox(width: 16),
                      _buildDateField('Maturity Date', maturityDate, false),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildDropdownField(
                    'Select Frequency',
                    selectedFrequency,
                    'Select frequency',
                    _showFrequencyBottomSheet,
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppButton.primary(
                      title: "Next",
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => SavingsScreenStep2(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
