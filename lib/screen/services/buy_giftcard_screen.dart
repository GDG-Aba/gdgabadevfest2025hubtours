import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/giftcard_provider/giftcard_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/services/widget/giftcard_selection_sheets.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class GiftCardScreen extends ConsumerStatefulWidget {
  const GiftCardScreen({super.key});

  @override
  ConsumerState<GiftCardScreen> createState() => _GiftCardScreenState();
}

class _GiftCardScreenState extends ConsumerState<GiftCardScreen> {
  CountryModel? selectedCountry;
  GiftCardType? selectedGiftCardType;
  int? selectedAmountIndex;
  double selectedAmount = 0;

  // Dynamic amounts based on selected gift card type
  List<Map<String, dynamic>> get availableAmounts {
    if (selectedGiftCardType == null) {
      return [
        {"price": "\$10", "amount": 10},
        {"price": "\$15", "amount": 15},
        {"price": "\$25", "amount": 25},
        {"price": "\$50", "amount": 50},
        {"price": "\$100", "amount": 100},
        {"price": "\$200", "amount": 200},
        {"price": "\$500", "amount": 500},
      ];
    }

    return selectedGiftCardType!.denominations
        .map((amount) => {"price": "\$$amount", "amount": amount})
        .toList();
  }

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      selectedAmount = availableAmounts[index]["amount"].toDouble();
    });
  }

  void _showCountrySelection() async {
    final result = await CountrySelection.show(
      context: context,
      selectedCountry: selectedCountry,
    );

    if (result != null) {
      setState(() {
        selectedCountry = result;
        // Reset amount selection when country changes (exchange rate changes)
        selectedAmountIndex = null;
        selectedAmount = 0;
      });
    }
  }

  void _showGiftCardTypeSelection() async {
    final result = await GiftCardTypeSelection.show(
      context: context,
      selectedType: selectedGiftCardType,
    );

    if (result != null) {
      setState(() {
        selectedGiftCardType = result;
        // Reset amount selection when gift card type changes (different denominations)
        selectedAmountIndex = null;
        selectedAmount = 0;
      });
    }
  }

  double _calculateTotal() {
    if (selectedCountry == null || selectedAmount == 0) return 0;
    return selectedAmount * selectedCountry!.exchangeRate;
  }

  bool _isFormValid() {
    return selectedCountry != null &&
        selectedGiftCardType != null &&
        selectedAmount > 0;
  }

  // New method to handle the continue action
  void _handleContinue(pin) async {
    // 1. Check for valid parameters
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please select a country, gift card type, and amount.",
              color: Colors.red,
              icon: Icons.error,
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
              Text("Processing your request..."),
            ],
          ),
        );
      },
    );

    try {
      final giftcardNotifier = ref.read(giftcardNotifierProvider.notifier);

      final result = await giftcardNotifier.processGiftcardPurchase(
        giftcardName: selectedGiftCardType!.name,
        pin: pin, 
        countryCode:
            selectedCountry!
                .name, // Assuming CountryModel has a countryCode property
        amount: selectedAmount.toInt(),
      );

      // Dismiss the loading dialog
      Navigator.pop(context);

      // Show the final result in a new dialog
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Purchase Result"),
              content: Text(
                result['message'] ?? "Gift card purchase successful!",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                ),
              ],
            ),
      );
    } on DioException catch (e) {
      Navigator.pop(context);
      String errorMessage = "An unknown network error occurred.";
      if (e.response != null &&
          e.response!.data != null &&
          e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      } else {
        errorMessage = e.message ?? "Network error. Please try again.";
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      _showErrorDialog(errorMessage);
    } catch (e) {
      Navigator.pop(context);
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: e.toString(),
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      _showErrorDialog(e.toString());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Gift Cards"),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Country Selection
                  GiftCardSelectionButton(
                    label: "Country",
                    selectedValue: selectedCountry?.name,
                    placeholder: "Select country",
                    onTap: _showCountrySelection,
                  ),

                  SizedBox(height: 20.h),

                  // Gift Card Type Selection
                  GiftCardSelectionButton(
                    label: "Gift Card Type",
                    selectedValue: selectedGiftCardType?.name,
                    placeholder: "Select Gift Card Type",
                    onTap: _showGiftCardTypeSelection,
                  ),

                  SizedBox(height: 40.h),

                  // Amount Selection Label
                  if (selectedGiftCardType != null) ...[
                    AppText.body(
                      "Select Amount (${selectedCountry?.currency ?? 'USD'})",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: 12.h),
                  ],

                  // Amount Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: availableAmounts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.5,
                        ),
                    itemBuilder: (context, index) {
                      final bool isSelected = selectedAmountIndex == index;
                      final isEnabled = selectedGiftCardType != null;

                      return GestureDetector(
                        onTap: isEnabled ? () => _selectAmount(index) : null,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color:
                                !isEnabled
                                    ? Colors.grey.shade200
                                    : isSelected
                                    ? selectedGiftCardType!.color.withOpacity(
                                      .2,
                                    )
                                    : lightGreen.withOpacity(.4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  !isEnabled
                                      ? Colors.grey.shade300
                                      : isSelected
                                      ? selectedGiftCardType!.color.withOpacity(
                                        0.5,
                                      )
                                      : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppText.amount(
                                  availableAmounts[index]["price"],
                                  color:
                                      !isEnabled
                                          ? Colors.grey.shade500
                                          : isSelected
                                          ? selectedGiftCardType!.color
                                          : black,
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 40.h),

                  // Total Amount Display
                  if (_calculateTotal() > 0)
                    Container(
                      padding: EdgeInsets.all(16),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color:
                            selectedGiftCardType?.color.withOpacity(.1) ??
                            lightGreen.withOpacity(.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              selectedGiftCardType?.color.withOpacity(.3) ??
                              Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText.body(
                                "Gift Card Amount",
                                fontSize: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                              AppText.body(
                                "${selectedCountry?.currency ?? 'USD'} \$${selectedAmount.toInt()}",
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText.body(
                                "Exchange Rate",
                                fontSize: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                              AppText.body(
                                "₦${selectedCountry?.exchangeRate.toStringAsFixed(0) ?? '0'}",
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                          Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText.body(
                                "Total Amount",
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              AppText.amount(
                                "₦${_calculateTotal().toStringAsFixed(2)}",
                                color: selectedGiftCardType?.color ?? primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // Selection Summary
                  if (selectedCountry != null || selectedGiftCardType != null)
                    Container(
                      margin: EdgeInsets.only(top: 20, bottom: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: secondary.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            "Purchase Summary",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                          const SizedBox(height: 8),
                          if (selectedCountry != null)
                            Row(
                              children: [
                                Text(
                                  selectedCountry!.flag,
                                  style: TextStyle(fontSize: 16),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Country: ${selectedCountry!.name}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          if (selectedGiftCardType != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  selectedGiftCardType!.icon,
                                  color: selectedGiftCardType!.color,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Type: ${selectedGiftCardType!.name}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          ],
                          if (selectedAmount > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.monetization_on,
                                  color: secondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Amount: ${selectedCountry?.currency ?? 'USD'} ${selectedAmount.toInt()}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                  SizedBox(height: 50.h),

                  // Continue Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppButton.primary(
                      title: "Continue",
                      onTap: () async {
                        String? pin = await PinKeypad.show(
                          context,
                          title: 'Secure Access',
                          subtitle: 'Please enter your 4-digit PIN to continue',
                          accentColor: primary,
                        );

                        // Check if a PIN was entered. If not, the user likely canceled.
                        if (pin != null && pin.isNotEmpty) {
                          print('pin');
                          print(pin);

                          _handleContinue(pin);
                        }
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
}
