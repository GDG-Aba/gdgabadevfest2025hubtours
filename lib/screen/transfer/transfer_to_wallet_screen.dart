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
import 'package:maxplug/widgets/pin_sheet.dart'; // ⭐ PIN SHEET ADDED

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
  void initState() {
    super.initState();
    emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    emailController.dispose();
    amountController.dispose();
    narrationController.dispose();
    super.dispose();
  }

  void _onEmailChanged() {
    final email = emailController.text.trim();

    if (email.isNotEmpty && email.contains('@')) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (email == emailController.text.trim() && mounted) {
          ref.read(walletTransferProvider.notifier).verifyWalletUser(email);
        }
      });
    } else {
      ref.read(walletTransferProvider.notifier).resetState();
    }
  }

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      amountController.text = quickAmounts[index]["amount"].toString();
    });
  }

  // ⭐ STEP 1 — Ask for PIN first
  Future<void> _requestPinAndTransfer() async {
    final email = emailController.text.trim();
    final amountText = amountController.text.trim();
    final transferState = ref.read(walletTransferProvider);

    if (email.isEmpty || !email.contains('@')) {
      _showError("Enter a valid email address");
      return;
    }

    if (transferState.verifiedUser == null) {
      _showError("Please wait for verification");
      return;
    }

    if (amountText.isEmpty) {
      _showError("Enter amount");
      return;
    }

    // ⭐ Show PIN keypad
    final pin = await PinKeypad.show(
      context,
      title: "Enter PIN",
      subtitle: "Confirm wallet transfer",
    );

    if (pin == null || pin.isEmpty) return;

    // Proceed with transfer
    _handleTransfer(pin);
  }

  // ⭐ STEP 2 — Updated to receive PIN
  Future<void> _handleTransfer(String pin) async {
    final email = emailController.text.trim();
    final amount = double.tryParse(amountController.text.trim())!;
    final narration =
        narrationController.text.trim().isEmpty
            ? null
            : narrationController.text.trim();

    // Show loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => Center(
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

    final response = await ref
        .read(walletTransferProvider.notifier)
        .transferToWallet(
          recipientEmail: email,
          amount: amount,
          narration: narration,
          pin: pin, // ⭐ PIN ADDED HERE
          // saveAsBeneficiary: saveAsBeneficiary,
        );

    if (mounted) Navigator.pop(context);

    if (response.status == '200' || response.status == 'success') {
      ref.read(routerProvider).pushNamed(successScreen, extra: response);
    } else {
      _showError(response.message);
    }
  }

  void _showError(String message) {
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

              if (transferState.isVerifying)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 16.w,
                        height: 16.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primary,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      AppText.body('Verifying email...', fontSize: 12.sp),
                    ],
                  ),
                ),

              if (transferState.verifiedUser != null)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.body(
                              "Account Verified",
                              fontSize: 12.sp,
                              color: Colors.green[700],
                            ),
                            AppText.body(
                              transferState.verifiedUser!.fullName,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              if (transferState.verificationError != null)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: AppText.body(
                            transferState.verificationError!,
                            fontSize: 12.sp,
                            color: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              SizedBox(height: 10),

              Row(
                children: [
                  Transform.scale(
                    scaleY: 0.6,
                    scaleX: 0.7,
                    alignment: Alignment.centerLeft,
                    child: Switch(
                      value: saveAsBeneficiary,
                      onChanged: (v) => setState(() => saveAsBeneficiary = v),
                      activeColor: Colors.white,
                      activeTrackColor: primaryLight,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey[300],
                    ),
                  ),
                  AppText.body("Save as Beneficiary", fontSize: 12),
                ],
              ),

              SizedBox(height: 16),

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
                itemBuilder: (_, index) {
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
              AppText.body("Amount", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: amountController,
                keyboardType: TextInputType.number,
                hint: "Enter Amount",
              ),

              SizedBox(height: 16),
              AppText.body("Narration (Optional)", fontSize: 15.sp),
              SizedBox(height: 8),
              AppTextField2(
                controller: narrationController,
                hint: "Add a note",
              ),

              SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title:
                      transferState.isTransferring
                          ? "Processing..."
                          : "Continue",
                  onTap:
                      transferState.verifiedUser == null ||
                              transferState.isTransferring
                          ? null
                          : _requestPinAndTransfer, // ⭐ USE PIN FLOW
                ),
              ),
            ],
          ),

          NotificationTab(),
        ],
      ),
    );
  }
}
