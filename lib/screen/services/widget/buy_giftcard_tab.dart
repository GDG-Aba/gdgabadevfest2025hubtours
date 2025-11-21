import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/giftcard_provider/giftcard_model.dart';
import 'package:maxplug/controller/giftcard_provider/giftcard_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class BuyGiftCardTab extends ConsumerStatefulWidget {
  const BuyGiftCardTab({super.key});

  @override
  ConsumerState<BuyGiftCardTab> createState() => _BuyGiftCardTabState();
}

class _BuyGiftCardTabState extends ConsumerState<BuyGiftCardTab> {
  List<GiftCardModel> availableGiftCards = [];
  GiftCardModel? selectedGiftCard;
  String? selectedCountry;
  int? selectedAmountIndex;
  double selectedAmount = 0;
  int quantity = 1;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchGiftCards();
  }

  Future<void> _fetchGiftCards() async {
    setState(() => isLoading = true);

    try {
      final giftcardNotifier = ref.read(giftcardNotifierProvider.notifier);
      final cards = await giftcardNotifier.fetchAvailableGiftCards();

      setState(() {
        availableGiftCards = cards;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Failed to load gift cards: ${e.toString()}",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  List<Map<String, dynamic>> get availableAmounts {
    if (selectedGiftCard == null) return [];

    return selectedGiftCard!.amounts
        .map((amount) => {"price": "\$$amount", "amount": amount})
        .toList();
  }

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      selectedAmount = availableAmounts[index]["amount"].toDouble();
    });
  }

  void _showGiftCardSelection() async {
    final result = await showModalBottomSheet<GiftCardModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        "Select Gift Card",
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: availableGiftCards.length,
                    padding: EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final card = availableGiftCards[index];
                      final isSelected = selectedGiftCard?.name == card.name;

                      return GestureDetector(
                        onTap: () => Navigator.pop(context, card),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? primary.withOpacity(0.1)
                                    : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? primary : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.card_giftcard,
                                  color: primary,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText.body(
                                      card.name,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    SizedBox(height: 4),
                                    AppText.body(
                                      "${card.category} • ${card.country.join(', ')}",
                                      fontSize: 12.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_circle, color: primary),
                            ],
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

    if (result != null) {
      setState(() {
        selectedGiftCard = result;
        selectedCountry = null;
        selectedAmountIndex = null;
        selectedAmount = 0;
      });
    }
  }

  void _showCountrySelection() async {
    if (selectedGiftCard == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Info',
              message: "Please select a gift card first",
              color: Colors.orange,
              icon: Icons.info,
            ),
          );
      return;
    }

    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.body(
                  "Select Country",
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 16),
                ...selectedGiftCard!.country.map((country) {
                  final isSelected = selectedCountry == country;
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, country),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? primary.withOpacity(0.1)
                                : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppText.body(country, fontSize: 16.sp),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle, color: primary),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
    );

    if (result != null) {
      setState(() {
        selectedCountry = result;
        selectedAmountIndex = null;
        selectedAmount = 0;
      });
    }
  }

  double _calculateTotal() {
    if (selectedGiftCard == null || selectedAmount == 0) return 0;
    return selectedAmount * selectedGiftCard!.rate * quantity;
  }

  bool _isFormValid() {
    return selectedGiftCard != null &&
        selectedCountry != null &&
        selectedAmount > 0 &&
        quantity > 0;
  }

  void _handleContinue(String pin) async {
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please complete all fields",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Processing purchase..."),
              ],
            ),
          ),
    );

    try {
      final giftcardNotifier = ref.read(giftcardNotifierProvider.notifier);
      final result = await giftcardNotifier.processGiftcardPurchase(
        giftcardName: selectedGiftCard!.name,
        pin: pin,
        countryCode: selectedCountry!,
        amount: selectedAmount.toInt(),
        quantity: quantity,
      );

      Navigator.pop(context);
      print('result');
      print(result);
      if (result['status'] == 'fail') {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message:
                    result['message'] ??
                    "An error occured while processing your request!",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      } else {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success!',
                message:
                    result['message'] ?? "Gift card purchased successfully!",
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );
      }

      // Reset form
      setState(() {
        selectedGiftCard = null;
        selectedCountry = null;
        selectedAmountIndex = null;
        selectedAmount = 0;
        quantity = 1;
      });
    } on DioException catch (e) {
      Navigator.pop(context);
      String errorMessage =
          e.response?.data['message'] ?? "Network error occurred";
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
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            // Gift Card Selection
            GestureDetector(
              onTap: _showGiftCardSelection,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.body(
                          "Gift Card",
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                        SizedBox(height: 4),
                        AppText.body(
                          selectedGiftCard?.name ?? "Select gift card",
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16.h),

            // Country Selection
            GestureDetector(
              onTap: _showCountrySelection,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.body(
                          "Country",
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                        SizedBox(height: 4),
                        AppText.body(
                          selectedCountry ?? "Select country",
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24.h),

            // Amount Selection
            if (selectedGiftCard != null) ...[
              AppText.body(
                "Select Amount (USD)",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              SizedBox(height: 12.h),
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
                  final isEnabled = selectedCountry != null;

                  return GestureDetector(
                    onTap: isEnabled ? () => _selectAmount(index) : null,
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color:
                            !isEnabled
                                ? Colors.grey.shade200
                                : isSelected
                                ? primary.withOpacity(0.2)
                                : lightGreen.withOpacity(.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              !isEnabled
                                  ? Colors.grey.shade300
                                  : isSelected
                                  ? primary.withOpacity(0.5)
                                  : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: AppText.amount(
                          availableAmounts[index]["price"],
                          color:
                              !isEnabled
                                  ? Colors.grey.shade500
                                  : isSelected
                                  ? primary
                                  : black,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 24.h),
            ],

            // Quantity Selector
            if (selectedAmount > 0) ...[
              AppText.body(
                "Quantity",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  IconButton(
                    onPressed:
                        quantity > 1 ? () => setState(() => quantity--) : null,
                    icon: Icon(Icons.remove_circle_outline),
                    color: primary,
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AppText.body(
                      quantity.toString(),
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => quantity++),
                    icon: Icon(Icons.add_circle_outline),
                    color: primary,
                  ),
                ],
              ),
              SizedBox(height: 24.h),
            ],

            // Total Display
            if (_calculateTotal() > 0)
              Container(
                padding: EdgeInsets.all(16),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: primary.withOpacity(.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary.withOpacity(.3), width: 2),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body("Amount", fontSize: 14.sp),
                        AppText.body(
                          "\$${selectedAmount.toInt()}",
                          fontSize: 14.sp,
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body("Quantity", fontSize: 14.sp),
                        AppText.body("x$quantity", fontSize: 14.sp),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body("Rate", fontSize: 14.sp),
                        AppText.body(
                          "₦${selectedGiftCard?.rate}",
                          fontSize: 14.sp,
                        ),
                      ],
                    ),
                    Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body(
                          "Total",
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        AppText.amount(
                          "₦${_calculateTotal().toStringAsFixed(2)}",
                          color: primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            SizedBox(height: 32.h),

            // Continue Button
            AppButton.primary(
              title: "Continue",
              onTap: () async {
                String? pin = await PinKeypad.show(
                  context,
                  title: 'Secure Access',
                  subtitle: 'Enter your 4-digit PIN',
                  accentColor: primary,
                );

                if (pin != null && pin.isNotEmpty) {
                  _handleContinue(pin);
                }
              },
            ),

            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }
}
