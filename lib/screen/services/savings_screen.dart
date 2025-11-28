import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/controller/savings_provider/savings_notifier_new.dart';
import 'package:maxplug/screen/services/widget/view_savings_screen.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class SavingsScreen extends ConsumerStatefulWidget {
  const SavingsScreen({super.key});

  @override
  ConsumerState<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends ConsumerState<SavingsScreen> {
  final TextEditingController savingNameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final dateFormatter = DateFormat('yyyy-MM-dd');

  String? selectedInterestCategory;
  DateTime? selectedWithdrawalDate;

  final List<String> interestCategories = ['Fixed', 'Flexible'];

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          selectedWithdrawalDate ??
          DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedWithdrawalDate = picked;
      });
    }
  }

  void _showCategorySelectionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                'Select Interest Category',
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
              SizedBox(height: 16.h),
              ...interestCategories
                  .map(
                    (category) => ListTile(
                      title: AppText.body(category),
                      trailing:
                          selectedInterestCategory == category
                              ? Icon(Icons.check, color: primary)
                              : null,
                      onTap: () {
                        setState(() {
                          selectedInterestCategory = category;
                        });
                        Navigator.pop(context);
                      },
                    ),
                  )
                  .toList(),
            ],
          ),
        );
      },
    );
  }

  bool _isFormValid() {
    final double amount = double.tryParse(amountController.text) ?? 0;

    return savingNameController.text.trim().isNotEmpty &&
        amount > 0 &&
        selectedInterestCategory != null &&
        selectedWithdrawalDate != null;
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
        AppText.body(label, fontSize: 15.sp, fontWeight: FontWeight.w500),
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

  Widget _buildDateField(String label, DateTime? date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(label, fontSize: 15.sp, fontWeight: FontWeight.w500),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: _selectDate,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final savingsState = ref.watch(savingsCreationNotifierProvider);

    ref.listen<SavingsCreationState>(savingsCreationNotifierProvider, (
      previous,
      next,
    ) {
      next.when(
        initial: () {},
        loading: () {},
        success: (message) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Savings Plan Created!',
                  message: message,
                  color: Colors.green,
                  icon: Icons.check_box,
                ),
              );
          // Clear form after success
          savingNameController.clear();
          amountController.clear();
          setState(() {
            selectedInterestCategory = null;
            selectedWithdrawalDate = null;
          });
        },
        error: (message) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Creation Failed!',
                  message: message,
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        },
      );
    });

    final isProcessing = savingsState.when(
      initial: () => false,
      loading: () => true,
      success: (message) => false,
      error: (message) => false,
    );

    return Stack(
      children: [
        Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          appBar: CustomAppbar(title: "Create Savings Plan"),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),

                      // Quick Access Card to View Savings
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primary.withOpacity(0.1),
                              primary.withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: primary.withOpacity(0.3)),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ViewSavingsScreen(),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.savings_outlined,
                                  color: primary,
                                  size: 28,
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText.body(
                                      "My Savings Plans",
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    SizedBox(height: 4),
                                    AppText.body(
                                      "View and manage your savings",
                                      fontSize: 12.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              const ViewSavingsScreen(),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.arrow_forward_ios,
                                  color: primary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // Saving Name
                      AppText.body(
                        "Savings Name",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      AppTextField1(
                        controller: savingNameController,
                        hint: "e.g., Car Savings Plan",
                      ),

                      SizedBox(height: 20.h),

                      // Interest Category Dropdown
                      _buildDropdownField(
                        'Interest Category',
                        selectedInterestCategory,
                        'Select Interest Category',
                        _showCategorySelectionSheet,
                      ),

                      SizedBox(height: 20.h),

                      // Amount Input
                      AppText.body(
                        "Amount",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      AppTextField2(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        hint: "Enter Amount (e.g., 150000)",
                        prefix: AppText.body("₦ "),
                        formatter: [FilteringTextInputFormatter.digitsOnly],
                      ),

                      SizedBox(height: 20.h),

                      // Withdrawal Date Picker
                      _buildDateField(
                        'Withdrawal Date',
                        selectedWithdrawalDate,
                      ),

                      const SizedBox(height: 40),

                      // Continue Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AppButton.primary(
                          title: "Create Plan",
                          onTap:
                              _isFormValid()
                                  ? () async {
                                    String? pin = await PinKeypad.show(
                                      context,
                                      title: 'Secure Access',
                                      subtitle:
                                          'Please enter your 4-digit PIN to authorize the savings plan',
                                      accentColor: primary,
                                    );

                                    if (pin != null && pin.isNotEmpty) {
                                      final requestBody = {
                                        "saving_name":
                                            savingNameController.text.trim(),
                                        "interest_category":
                                            selectedInterestCategory!,
                                        "amount": int.parse(
                                          amountController.text.trim(),
                                        ),
                                        "withdrawal_date": dateFormatter.format(
                                          selectedWithdrawalDate!,
                                        ),
                                        "pin": pin,
                                      };

                                      ref
                                          .read(
                                            savingsCreationNotifierProvider
                                                .notifier,
                                          )
                                          .createSavingsPlan(requestBody);
                                    } else {
                                      ref
                                          .read(
                                            notificationNotifierProvider
                                                .notifier,
                                          )
                                          .show(
                                            NotificationData(
                                              title: 'Error!',
                                              message:
                                                  "PIN not entered. Transaction aborted.",
                                              color: Colors.red,
                                              icon: Icons.error,
                                            ),
                                          );
                                    }
                                  }
                                  : null,
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              const NotificationTab(),
            ],
          ),
        ),
        if (isProcessing)
          const IgnorePointer(
            child: Opacity(
              opacity: 0.6,
              child: ModalBarrier(dismissible: false, color: Colors.black),
            ),
          ),
        if (isProcessing) const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  @override
  void dispose() {
    savingNameController.dispose();
    amountController.dispose();
    super.dispose();
  }
}
