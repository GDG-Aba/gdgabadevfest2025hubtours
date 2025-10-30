import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/exam_provider/buy_exam_pin_notifier.dart';
import 'package:maxplug/controller/exam_provider/buy_exam_pin_state.dart';
import 'package:maxplug/controller/exam_provider/examdataoptionmodel.dart';
import 'package:maxplug/controller/exam_provider/examprovider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/services/widget/examtypeselectionsheep.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class AppTextField2 extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String hint;
  final List<TextInputFormatter>? formatter;
  final Function(String)? onChanged;
  final bool readOnly;
  final Widget? prefixIcon;

  const AppTextField2({
    super.key,
    required this.controller,
    this.keyboardType = TextInputType.text,
    required this.hint,
    this.formatter,
    this.onChanged,
    this.readOnly = false,
    this.prefixIcon,
  });

  @override
  ConsumerState<AppTextField2> createState() => _AppTextField2State();
}

class _AppTextField2State extends ConsumerState<AppTextField2> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.formatter,
      onChanged: widget.onChanged,
      readOnly: widget.readOnly,
      decoration: InputDecoration(
        prefixIcon: widget.prefixIcon,
        hintText: widget.hint,
        filled: true,
        fillColor: widget.readOnly ? Colors.grey.shade100 : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: primary, width: 2),
        ),
      ),
    );
  }
}

class SelectionButton extends StatelessWidget {
  final String label;
  final String? selectedValue;
  final String placeholder;
  final VoidCallback? onTap; // Changed to nullable
  final bool isEnabled;

  const SelectionButton({
    super.key,
    required this.label,
    this.selectedValue,
    required this.placeholder,
    required this.onTap,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(label, fontSize: 15.sp, fontWeight: FontWeight.w500),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: isEnabled ? onTap : null,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: isEnabled ? Colors.white : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isEnabled ? Colors.grey.shade300 : Colors.grey.shade400,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: AppText.body(
                    selectedValue ?? placeholder,
                    color: selectedValue != null ? black : Colors.grey.shade500,
                    fontSize: 14.sp,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class BuyExamPinScreen extends ConsumerStatefulWidget {
  const BuyExamPinScreen({super.key});

  @override
  ConsumerState<BuyExamPinScreen> createState() => _BuyExamPinScreenState();
}

class _BuyExamPinScreenState extends ConsumerState<BuyExamPinScreen> {
  final TextEditingController quantityController = TextEditingController(
    text: '1',
  );
  final TextEditingController amountController = TextEditingController();

  // Removed local state bool _isLoading = false;

  // Riverpod integration: Convenient getter/setter for the selected exam
  ExamDataOption? get selectedOption => ref.watch(selectedExamOptionProvider);
  set selectedOption(ExamDataOption? value) =>
      ref.read(selectedExamOptionProvider.notifier).state = value;

  @override
  void initState() {
    super.initState();
    // Start listening to the quantity change to update the amount field
    quantityController.addListener(_updateAmount);
    // Initial amount calculation
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateAmount());

    // Listen for state changes to clear fields on success or show a toast on error
    ref.listenManual(buyExamPinNotifierProvider, (previous, next) {
      if (next is BuyExamPinSuccess) {
        // Clear inputs on successful purchase
        quantityController.text = '1';
        ref.read(selectedExamOptionProvider.notifier).state = null;
      }
    });
  }

  @override
  void dispose() {
    quantityController.removeListener(_updateAmount);
    quantityController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // Calculates the total amount based on selected exam price and quantity
  void _updateAmount() {
    final quantity = int.tryParse(quantityController.text) ?? 0;

    if (selectedOption != null) {
      final totalAmount = quantity * selectedOption!.price;
      // Update amount field with two decimal places
      amountController.text = totalAmount.toStringAsFixed(2);
    } else {
      amountController.clear();
    }
    // Rebuild the widget to update validation/summary
    // Using a safe rebuild check since this is inside a listener
    if (mounted) {
      setState(() {});
    }
  }

  // Function to show the bottom sheet and handle selection update
  void _showExamTypeBottomSheet() async {
    // Get the list of all available options from the provider
    final allOptions = ref.read(examDataNotifierProvider);

    DataTypeBottomSheet.show(
      context: context,
      selectedOption: selectedOption,
      options: allOptions,
      onOptionSelected: (option) {
        // Update Riverpod state when selection is made
        selectedOption = option;
        // Recalculate amount immediately
        _updateAmount();
      },
    );
  }

  // Form validation check
  bool _isFormValid() {
    final quantity = int.tryParse(quantityController.text) ?? 0;
    return selectedOption != null && quantity > 0;
  }

  // Delegates the API submission process to the Notifier
  void _submitOrder(pin) async {
    // Local UI Validation
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Validation Error!',
              message: 'Please select an Exam Type and enter a valid Quantity.',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final quantity = int.parse(quantityController.text);
    final option = selectedOption!;

    // Delegate the network logic to the Notifier
    ref
        .read(buyExamPinNotifierProvider.notifier)
        .submitOrder(selectedOption: option, quantity: quantity, pin: pin);
  }

  @override
  Widget build(BuildContext context) {
    // Watch the selected option provider to rebuild on selection change
    final option = ref.watch(selectedExamOptionProvider);
    // Watch the purchase state provider
    final purchaseState = ref.watch(buyExamPinNotifierProvider);

    // Determine if we are currently loading
    final isLoading = purchaseState is BuyExamPinLoading;
    final isSuccess = purchaseState is BuyExamPinSuccess;
    final isError = purchaseState is BuyExamPinError;

    // Determine the button text and color based on state
    String buttonText = 'Continue';
    if (isLoading) {
      buttonText = 'Processing...';
    } else if (isSuccess) {
      buttonText = 'Purchase Complete!';
    } else if (isError) {
      buttonText = 'Retry Order';
    }

    // Determine if inputs should be disabled
    final inputsDisabled = isLoading || isSuccess;

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: const CustomAppbar(title: "Buy Exam Pin"),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Exam Type Selection: uses SelectionButton for standardized UI
                  SelectionButton(
                    label: "Exam Type",
                    selectedValue: option?.name,
                    placeholder: "Select Exam Type",
                    onTap: inputsDisabled ? null : _showExamTypeBottomSheet,
                    isEnabled:
                        !inputsDisabled, // Disable selection when loading or success
                  ),

                  SizedBox(height: 20.h),

                  // Quantity Input
                  AppText.body(
                    "Quantity",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    hint: "Enter Quantity",
                    formatter: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: inputsDisabled ? null : (_) => _updateAmount(),
                    readOnly: inputsDisabled,
                  ),

                  SizedBox(height: 20.h),

                  // Amount Input (Read-only, calculated)
                  AppText.body(
                    "Amount",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    readOnly: true, // Amount is calculated, thus read-only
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
                    hint: "Total Amount (Calculated)",
                  ),

                  SizedBox(height: 40.h),

                  // Summary box
                  if (option != null && amountController.text.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: primary.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            "Order Summary",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                          const Divider(height: 16),
                          _buildSummaryRow(
                            "Exam Name",
                            option.name,
                            Icons.school,
                          ),
                          _buildSummaryRow(
                            "Unit Price",
                            "₦${option.price.toStringAsFixed(2)}",
                            Icons.money,
                          ),
                          _buildSummaryRow(
                            "Quantity",
                            quantityController.text,
                            Icons.format_list_numbered,
                          ),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText.body(
                                "Total Cost",
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: black,
                              ),
                              AppText.amount(
                                "₦${amountController.text}",
                                color: primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 18.sp,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: 40.h),

                  // Display message when success or error
                  if (isSuccess)
                    Padding(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: Center(
                        child: AppText.body(
                          '🎉 ${(purchaseState).message}',
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  if (isError)
                    Padding(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: Center(
                        child: AppText.body(
                          '⚠️ ${(purchaseState).message}',
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  // Continue Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppButton.primary(
                      title: buttonText,
                      onTap: () async {
                        String? pin = await PinKeypad.show(
                          context,
                          title: 'Secure Access',
                          subtitle: 'Please enter your 4-digit PIN to continue',
                          accentColor: primary,
                        );

                        _submitOrder(pin);

                        //
                      },
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Reset Button (Optional)
                  if (isSuccess || isError)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AppButton(
                        title: 'Start New Order',
                        onTap: () {
                          // Resets the state in the provider
                          ref
                              .read(buyExamPinNotifierProvider.notifier)
                              .resetState();
                          _updateAmount(); // Recalculate/clear amount after resetting
                        },
                      ),
                    ),

                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  // Helper method for the summary rows
  Widget _buildSummaryRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 16.sp),
          SizedBox(width: 8.w),
          Text(
            "$label:",
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
