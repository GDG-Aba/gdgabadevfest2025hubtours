import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/giftcard_selection_sheets.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class GiftCardScreen extends StatefulWidget {
  const GiftCardScreen({super.key});

  @override
  State<GiftCardScreen> createState() => _GiftCardScreenState();
}

class _GiftCardScreenState extends State<GiftCardScreen> {
  CountryModel? selectedCountry;
  GiftCardType? selectedGiftCardType;
  int? selectedAmountIndex;
  double selectedAmount = 0;

  // Dynamic amounts based on selected gift card type
  List<Map<String, dynamic>> get availableAmounts {
    if (selectedGiftCardType == null) {
      return [
        {"price": "\$20", "amount": 20},
        {"price": "\$30", "amount": 30},
        {"price": "\$40", "amount": 40},
        {"price": "\$50", "amount": 50},
        {"price": "\$60", "amount": 60},
        {"price": "\$70", "amount": 70},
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Gift Cards"),
      body: Padding(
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
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                                ? selectedGiftCardType!.color.withOpacity(.2)
                                : lightGreen.withOpacity(.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              !isEnabled
                                  ? Colors.grey.shade300
                                  : isSelected
                                  ? selectedGiftCardType!.color.withOpacity(0.5)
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
                  onTap: _isFormValid() ? () {} : null,
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
