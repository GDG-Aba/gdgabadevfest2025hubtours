// transfer_to_bank.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/transfer/widgets/bank_selection_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';

class TransferToBank extends StatefulWidget {
  const TransferToBank({super.key});

  @override
  State<TransferToBank> createState() => _TransferToBankState();
}

class _TransferToBankState extends State<TransferToBank> {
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

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      amountController.text = quickAmounts[index]["amount"].toString();
    });
  }

  void _showBankSelection() async {
    final result = await BankSelectionSheet.show(
      context: context,
      selectedBank: selectedBank?.name,
      title: "Choose Your Bank",
      searchHint: "Search for your bank...",
    );

    if (result != null) {
      setState(() {
        selectedBank = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, __) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              AppText.body("Account number", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: accountController,
                keyboardType: TextInputType.phone,
                hint: "Account Number",
              ),
              const SizedBox(height: 16),

              // Bank selection using reusable component
              AppText.body("Bank", fontSize: 15.sp),
              SizedBox(height: 8),
              BankSelectionButton(
                selectedBank: selectedBank?.name,
                onTap: _showBankSelection,
                placeholder: "Select Bank",
              ),
              const SizedBox(height: 16),

              // Account name display (only show when bank is selected)
              if (selectedBank != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AppText.body(
                      "HUSSAIN ZUBIR ABUBAKAR",
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: black,
                    ),
                  ),
                ),
              if (selectedBank != null) const SizedBox(height: 16),

              // Quick amounts grid
              AppText.body("Quick Amount", fontSize: 15.sp),
              SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: quickAmounts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final bool isSelected = selectedAmountIndex == index;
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
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppText.amount(
                              quickAmounts[index]["price"],
                              color: isSelected ? primary : black,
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
              const SizedBox(height: 16),

              AppText.body("Amount", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: amountController,
                keyboardType: TextInputType.phone,
                hint: "Enter Amount",
              ),
              const SizedBox(height: 24),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap:
                      () => ref.read(routerProvider).pushNamed(successScreen),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
