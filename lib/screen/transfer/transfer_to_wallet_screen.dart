import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/wallettransfer_provider/wallettransfer_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';

class TransferToWallet extends ConsumerStatefulWidget {
  const TransferToWallet({super.key});

  @override
  ConsumerState<TransferToWallet> createState() => _TransferToWalletState();
}

class _TransferToWalletState extends ConsumerState<TransferToWallet> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController narrationController = TextEditingController();

  bool saveAsBeneficiary = false;
  int? selectedAmountIndex;

  final List<Map<String, dynamic>> quickAmounts = [
    {"price": "₦500", "amount": 500},
    {"price": "₦1,000", "amount": 1000},
    {"price": "₦2,000", "amount": 2000},
    {"price": "₦5,000", "amount": 5000},
    {"price": "₦10,000", "amount": 10000},
    {"price": "₦20,000", "amount": 20000},
  ];

  @override
  void dispose() {
    emailController.dispose();
    amountController.dispose();
    narrationController.dispose();
    super.dispose();
  }

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      amountController.text = quickAmounts[index]["amount"].toString();
    });
  }

  Future<void> _handleTransfer() async {
    final email = emailController.text.trim();
    final amountText = amountController.text.trim();
    final narration = narrationController.text.trim();

    // Validation
    if (email.isEmpty) {
      _showError('Please enter recipient email address');
      return;
    }

    if (!email.contains('@')) {
      _showError('Please enter a valid email address');
      return;
    }

    if (amountText.isEmpty) {
      _showError('Please enter amount');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount');
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 40.w),
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: primary),
                    SizedBox(height: 16.h),
                    AppText.body('Processing transfer...', fontSize: 14.sp),
                  ],
                ),
              ),
            ),
          ),
    );

    // Perform transfer
    final response = await ref
        .read(walletTransferProvider.notifier)
        .transferToWallet(
          recipientEmail: email,
          amount: amount,
          narration: narration.isEmpty ? null : narration,
        );

    // Close loading dialog
    if (mounted) Navigator.pop(context);

    // Handle response
    if (response.status == '200') {
      // Navigate to success screen
      ref.read(routerProvider).pushNamed(successScreen, extra: response);
    } else {
      // Show error
      _showError(response.message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: 'Error!',
            message: message,
            color: Colors.red,
            icon: Icons.error,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final transferState = ref.watch(walletTransferProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              AppText.body("Receiver's Email Address", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                hint: "Enter Email Address",
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Transform.scale(
                    scaleY: 0.6,
                    scaleX: 0.7,
                    alignment: Alignment.centerLeft,
                    child: Switch(
                      padding: EdgeInsets.zero,
                      value: saveAsBeneficiary,
                      onChanged: (val) {
                        setState(() => saveAsBeneficiary = val);
                      },
                      activeColor: Colors.white,
                      activeTrackColor: primaryLight,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey[300],
                    ),
                  ),
                  AppText.body("Save as Beneficiary", fontSize: 12),
                ],
              ),

              const SizedBox(height: 16),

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
                keyboardType: TextInputType.number,
                hint: "Enter Amount",
              ),

              const SizedBox(height: 16),
              AppText.body("Narration (Optional)", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: narrationController,
                keyboardType: TextInputType.text,
                hint: "Add a note",
              ),

              const SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title:
                      transferState.isTransferring
                          ? "Processing..."
                          : "Continue",
                  onTap: transferState.isTransferring ? null : _handleTransfer,
                ),
              ),
            ],
          ),
          const NotificationTab(),
        ],
      ),
    );
  }
}
