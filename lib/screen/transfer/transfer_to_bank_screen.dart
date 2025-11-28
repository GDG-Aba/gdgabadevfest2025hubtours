import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/controller/transfer_provider/transfer_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/transfer/widgets/bank_selection_sheet.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/pin_sheet.dart'; // ⭐ ADDED

import '../../widgets/app_text_field.dart';

class BankSelectionButton extends StatelessWidget {
  final String? selectedBank;
  final VoidCallback onTap;
  final String placeholder;
  final bool isEnabled;

  const BankSelectionButton({
    super.key,
    this.selectedBank,
    required this.onTap,
    this.placeholder = "Select Bank",
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                selectedBank != null
                    ? primaryLight
                    : isEnabled
                    ? black
                    : Colors.grey.shade200,
            width: .8,
          ),
          borderRadius: BorderRadius.circular(10),
          color: scaffoldBackgroundColor,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.body(
              selectedBank ?? placeholder,
              fontSize: 15.sp,
              color:
                  selectedBank != null
                      ? (isEnabled ? black : Colors.grey.shade500)
                      : Colors.grey.shade500,
              fontWeight:
                  selectedBank != null ? FontWeight.w500 : FontWeight.normal,
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: isEnabled ? black : Colors.grey.shade300,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class TransferToBank extends ConsumerStatefulWidget {
  const TransferToBank({super.key});

  @override
  ConsumerState<TransferToBank> createState() => _TransferToBankState();
}

class _TransferToBankState extends ConsumerState<TransferToBank> {
  final TextEditingController accountController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  int? selectedAmountIndex;
  BankModel? selectedBank;

  final List<Map<String, dynamic>> quickAmounts = [
    {"price": "₦500", "amount": 500},
    {"price": "₦1,000", "amount": 1000},
    {"price": "₦2,000", "amount": 2000},
    {"price": "₦5,000", "amount": 5000},
    {"price": "₦10,000", "amount": 10000},
    {"price": "₦20,000", "amount": 20000},
  ];

  bool _isTyping = false;

  void _startVerificationDebounce() {
    if (!_isTyping) {
      _isTyping = true;
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) {
          _isTyping = false;
          _verifyAccount();
        }
      });
    }
  }

  void _verifyAccount() {
    final accountNumber = accountController.text;
    if (selectedBank != null && accountNumber.length == 10) {
      ref
          .read(transferProvider.notifier)
          .verifyAccount(
            bankCode: selectedBank!.code,
            accountNumber: accountNumber,
          );
    } else {
      ref.read(transferProvider.notifier).resetState();
    }
  }

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      amountController.text = quickAmounts[index]["amount"].toString();
    });
  }

  void _showBankSelection() async {
    final bankListAsync = ref.read(bankListProvider);

    if (bankListAsync.isLoading) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: "Loading",
              message: "Loading banks...",
              color: Colors.yellowAccent,
              icon: Icons.refresh,
            ),
          );
      return;
    }

    if (bankListAsync.hasError) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: "Error!",
              message: "Error loading banks: ${bankListAsync.error}",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (bankListAsync.hasValue && bankListAsync.value != null) {
      final result = await BankSelectionSheet.show(
        context: context,
        banks: bankListAsync.value!,
        selectedBankCode: selectedBank?.code,
        title: "Choose Your Bank",
        searchHint: "Search for your bank...",
      );

      if (result != null) {
        setState(() {
          selectedBank = result;
          ref.read(transferProvider.notifier).resetState();

          if (accountController.text.length == 10) {
            _verifyAccount();
          }
        });
      }
    }
  }

  // ⭐ NEW — opens PIN keypad, then submits transfer
  Future<void> _requestPinAndTransfer() async {
    final transferState = ref.read(transferProvider);

    if (transferState.verifiedAccountName == null ||
        selectedBank?.code == null ||
        accountController.text.length != 10 ||
        amountController.text.trim().isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: "Error!",
              message: "Please fill out all fields correctly.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // 1. Ask for PIN
    final pin = await PinKeypad.show(
      context,
      title: "Enter PIN",
      subtitle: "Confirm transfer",
      // accentColor: primary,
    );

    if (pin == null || pin.isEmpty) return;

    // 2. Now submit transfer with PIN
    _handleTransfer(pin);
  }

  // ⭐ UPDATED — now receives PIN
  Future<void> _handleTransfer(String pin) async {
    final transferNotifier = ref.read(transferProvider.notifier);
    final transferState = ref.read(transferProvider);

    final accountName = transferState.verifiedAccountName;
    final bankCode = selectedBank!.code;
    final bankName = selectedBank!.name;
    final amount = double.tryParse(amountController.text.trim())!;
    final accountNumber = accountController.text.trim();

    final response = await transferNotifier.fundTransfer(
      bankCode: bankCode,
      accountNumber: accountNumber,
      amount: amount,
      bankName: bankName,
      accountName: accountName.toString(),
      pin: pin, // ⭐ SEND PIN HERE
    );

    if (response.status == "success") {
      ref.read(routerProvider).pushNamed(successScreen, extra: response);

      accountController.clear();
      amountController.clear();
      setState(() {
        selectedBank = null;
        selectedAmountIndex = null;
      });

      transferNotifier.resetState();
    } else {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: "Error!",
              message: "Transfer Failed: ${response.message}",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  @override
  void dispose() {
    accountController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transferState = ref.watch(transferProvider);
    final isTransferring = transferState.isTransferring;
    final isVerified = transferState.verifiedAccountName != null;
    final isVerificationFailed = transferState.verificationError != null;

    final bankListAsync = ref.watch(bankListProvider);
    final isBankListLoading = bankListAsync.isLoading;
    final isBankSelectionEnabled = !isBankListLoading && !isTransferring;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              AppText.body("Account number", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: accountController,
                keyboardType: TextInputType.number,
                hint: "Account Number (10 digits)",
                onChanged: (value) {
                  if (value.length == 10) _startVerificationDebounce();

                  if (value.length != 10 &&
                      (isVerified || isVerificationFailed)) {
                    ref.read(transferProvider.notifier).resetState();
                  }

                  if (value.isEmpty && (isVerified || isVerificationFailed)) {
                    ref.read(transferProvider.notifier).resetState();
                  }
                },
              ),
              const SizedBox(height: 16),

              // Bank selector
              AppText.body("Bank", fontSize: 15.sp),
              SizedBox(height: 8),
              BankSelectionButton(
                selectedBank: selectedBank?.name,
                onTap: _showBankSelection,
                placeholder:
                    isBankListLoading ? "Loading banks..." : "Select Bank",
                isEnabled: isBankSelectionEnabled,
              ),
              const SizedBox(height: 16),

              // Verification indicators
              if (transferState.isVerifying)
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primary,
                        ),
                      ),
                      SizedBox(width: 8),
                      AppText.body("Verifying account...", fontSize: 12.sp),
                    ],
                  ),
                ),

              if (isVerified)
                Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AppText.body(
                      transferState.verifiedAccountName!,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

              if (isVerificationFailed)
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText.body(
                        transferState.verificationError!,
                        fontSize: 12.sp,
                        color: Colors.red,
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: _verifyAccount,
                        child: Icon(Icons.refresh, color: Colors.red),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 16),

              // Quick Amounts
              AppText.body("Quick Amount", fontSize: 15.sp),
              SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: quickAmounts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final isSelected = selectedAmountIndex == index;
                  return GestureDetector(
                    onTap: () => _selectAmount(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? secondaryLight.withOpacity(.1)
                                : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              isSelected
                                  ? secondary.withOpacity(0.5)
                                  : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: AppText.amount(
                          quickAmounts[index]["price"],
                          color: isSelected ? primary : black,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),

              // Amount Field
              AppText.body("Amount", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: amountController,
                keyboardType: TextInputType.number,
                hint: "Enter Amount",
              ),
              SizedBox(height: 24),

              // Continue Button with PinKeypad
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: isTransferring ? "Processing..." : "Continue",
                  onTap:
                      isVerified && !isTransferring
                          ? _requestPinAndTransfer
                          : null,
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),

        NotificationTab(),
      ],
    );
  }
}
