import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart'; // Import for Riverpod access
import 'package:dio/dio.dart'; // Import for API calls
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/card/widgets/wallet_selection_sheet.dart';
import 'package:maxplug/utils/amount_formatter.dart';
import 'package:maxplug/utils/currency_formatter.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// Changed to ConsumerStatefulWidget to access Riverpod providers
class CardTopUpScreen extends ConsumerStatefulWidget {
  const CardTopUpScreen({
    super.key,
    required this.currencyType,
    required this.cardId,
  });

  final String currencyType;
  final String cardId; // New field for the API request

  @override
  ConsumerState<CardTopUpScreen> createState() => _CardTopUpScreenState();
}

class _CardTopUpScreenState extends ConsumerState<CardTopUpScreen> {
  final TextEditingController _amountController = TextEditingController();
  String selectedWallet = 'MaxPlug Wallet';
  // Removed static 'total' variable as it will be calculated
  bool _isLoading = false;

  @override
  void initState() {
    // Calling setState inside the listener ensures the UI rebuilds whenever the text changes,
    // which is necessary to update the 'Total' display.
    _amountController.addListener(() => setState(() {}));
    super.initState();
  }

  // Helper to calculate the amount displayed in the 'Total' section.
  // It removes commas and parses the string to a double, defaulting to 0.0 if invalid.
  double get calculatedTotalAmount {
    final amountText = _amountController.text.replaceAll(',', '');
    return double.tryParse(amountText) ?? 0.00;
  }

  // Sample wallet options
  final List<String> walletOptions = [
    'MaxPlug Wallet',
    // 'Trust Wallet',
    // 'MetaMask',
    // 'Coinbase Wallet',
  ];

  void _showWalletBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => WalletSelectionBottomSheet(
            walletOptions: walletOptions,
            selectedWallet: selectedWallet,
            onWalletSelected: (wallet) {
              setState(() {
                selectedWallet = wallet;
              });
            },
          ),
    );
  }

  /// Handles the top-up API call
  Future<void> _topUpCard() async {
    final amountText = _amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please enter a valid amount to top up.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final dio = ref.read(apiServiceProvider);
      const action = "fund";
      final cardId = widget.cardId;
      print('cardId');
      print(cardId);

      final payload = {
        "action": action,
        "card_id": cardId,
        // Send the amount as a string, formatted to two decimal places if needed,
        // or just the raw amount string depending on API requirements.
        "amount": amount.toStringAsFixed(2),
      };

      final response = await dio.post(
        'https://maxplug.xyz/app/service/virtual-cards-action',
        data: payload,
      );

      // print('response');
      // print(payload);
      final responseData = response.data as Map<String, dynamic>?;

      if (responseData?['status'] == 'error') {
        final errorMessage =
            responseData?['message'] ?? 'Unknown card action error.';
        if (mounted) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Top-up Failed!',
                  message: errorMessage,
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
          return;
        }
      }

      // Assuming success if the response is successful
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success!',
                message: "Card topped up successfully!",
                color: Colors.green,
                icon: Icons.check,
              ),
            );
        // Navigate back after successful top-up
        Navigator.pop(context);
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ?? 'Top-up failed. Network error.';
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Top-up Failed!',
                message: errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: "An unexpected error occurred during top-up.",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the currency symbol for the Total section display
    String currencySymbol = widget.currencyType == "NGN" ? '₦' : '\$';

    // Calculate the current total amount based on user input
    final currentTotal = calculatedTotalAmount;

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "${widget.currencyType} Card Top up"),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // USD Currency Badge
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: widget.currencyType == "NGN" ? secondary : black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: AppText.body(
                      widget.currencyType,
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Amount Section
                AppText.body(
                  'Amount',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        inputFormatters: [CurrencyFormatter.amountFormatter],
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: black,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: Container(
                            width: 20,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color:
                                  widget.currencyType == "NGN"
                                      ? secondary
                                      : Colors.black,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            margin: const EdgeInsets.all(8),
                            child: Center(
                              child: AppText.body(
                                widget.currencyType == "NGN" ? '₦' : '\$',
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          border: InputBorder.none,
                          hintText: '0.00',
                          hintStyle: const TextStyle(color: Colors.grey),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              width: 1,
                              color: black,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              width: 1,
                              color: secondary,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Withdraw to Section
                AppText.body(
                  'Withdraw to',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _showWalletBottomSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: black),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        Expanded(
                          child: AppText.body(
                            selectedWallet,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: black),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Total Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 30,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        'Total',
                        fontSize: 14.sp,
                        color: black,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 4),
                      AppText.body(
                        // Display the calculated amount with the correct currency symbol
                        '$currencySymbol${currentTotal.toAmountWithDecimal()}',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Top-up Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child:
                      widget.currencyType == "NGN"
                          ? AppButton.primary(
                            title: _isLoading ? "Processing..." : "Top up",
                            onTap: _isLoading ? null : _topUpCard,
                          )
                          : AppButton.black(
                            title: _isLoading ? "Processing..." : "Top up",
                            onTap: _isLoading ? null : _topUpCard,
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

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
