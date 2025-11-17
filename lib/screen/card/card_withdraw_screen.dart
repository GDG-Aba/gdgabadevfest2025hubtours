import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/screen/card/widgets/wallet_selection_sheet.dart';
import 'package:maxplug/utils/amount_formatter.dart';
import 'package:maxplug/utils/currency_formatter.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class CardWithdrawScreen extends StatefulWidget {
  const CardWithdrawScreen({super.key, required this.currencyType});

  final String currencyType;

  @override
  State<CardWithdrawScreen> createState() => _CardWithdrawScreenState();
}

class _CardWithdrawScreenState extends State<CardWithdrawScreen> {
  final TextEditingController _amountController = TextEditingController();
  String selectedWallet = 'MaxPlug Wallet';
  // double total = 4355.79;

  @override
  void initState() {
    _amountController.addListener(() => setState(() {}));
    super.initState();
  }

  // Sample wallet options
  final List<String> walletOptions = [
    'MaxPlug Wallet',
    'Trust Wallet',
    'MetaMask',
    'Coinbase Wallet',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "${widget.currencyType} Card Withdraw"),
      body: SingleChildScrollView(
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
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(width: 1, color: black),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(width: 1, color: secondary),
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
                    '0',
                    // '₦${total.toAmountWithDecimal()}',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ],
              ),
            ),

            SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child:
                  widget.currencyType == "NGN"
                      ? AppButton.primary(title: "Withdraw")
                      : AppButton.black(title: "Withdraw"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
