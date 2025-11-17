import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/fund_wallet_provider/fund_wallet_model.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/controller/fund_wallet_provider/fund_wallet_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/widgets/app_button.dart';

class FundWalletScreen extends ConsumerStatefulWidget {
  const FundWalletScreen({super.key});

  @override
  ConsumerState<FundWalletScreen> createState() => _FundWalletScreenState();
}

class _FundWalletScreenState extends ConsumerState<FundWalletScreen> {
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String title, String content) async {
    await Clipboard.setData(ClipboardData(text: content));

    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: 'Copied Successfully!',
            message: '$title has been copied to your clipboard.',
            color: Colors.green,
            icon: Icons.copy,
          ),
        );
  }

  void _generateDynamicAccount() {
    if (_formKey.currentState!.validate()) {
      final amount = double.parse(_amountController.text);
      ref
          .read(dynamicAccountNotifierProvider.notifier)
          .generateDynamicAccount(amount);
    }
  }

  void _returnToDashboard() {
    // Reset the dynamic account state
    ref.read(dynamicAccountNotifierProvider.notifier).reset();
    // Navigate back to dashboard
    ref.read(routerProvider).pushReplacementNamed(homeNav);
  }

  @override
  Widget build(BuildContext context) {
    final accountDetailsAsyncValue = ref.watch(accountDetailsNotifierProvider);
    final dynamicAccountAsyncValue = ref.watch(dynamicAccountNotifierProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: const CustomAppbar(title: "Fund Wallet"),
        body: Stack(
          children: [
            Column(
              children: [
                TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.black,
                  unselectedLabelColor: black,
                  indicatorColor: primaryLight,
                  dividerColor: black.withOpacity(.3),
                  dividerHeight: 1,
                  indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
                  labelStyle: GoogleFonts.inter(fontSize: 14.sp),
                  indicatorWeight: 1,
                  tabs: const [
                    Tab(text: "Account Details"),
                    Tab(text: "Dynamic Account"),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // First Tab (Static Account Details)
                      accountDetailsAsyncValue.when(
                        loading:
                            () => const Center(
                              child: CircularProgressIndicator(color: primary),
                            ),
                        error: (e, st) => _buildErrorState(e.toString(), true),
                        data:
                            (accountDetails) => _buildAccountDetailsTab(
                              accountDetails,
                              isDynamic: false,
                            ),
                      ),
                      // Second Tab (Dynamic Account)
                      _buildDynamicAccountTab(dynamicAccountAsyncValue),
                    ],
                  ),
                ),
              ],
            ),
            const NotificationTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, bool isStatic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
            SizedBox(height: 16.h),
            AppText.body(
              'Error fetching account details',
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
            SizedBox(height: 8.h),
            AppText.body(
              error,
              fontSize: 12.sp,
              color: Colors.grey,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () {
                if (isStatic) {
                  ref.invalidate(accountDetailsNotifierProvider);
                } else {
                  ref.read(dynamicAccountNotifierProvider.notifier).reset();
                }
              },
              child: AppText.body('Retry', color: primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountDetailsTab(
    AccountDetailsModel? data, {
    required bool isDynamic,
  }) {
    final accountDetails =
        data ??
        AccountDetailsModel(
          number: "Not available",
          accountName: "Not available",
          bankName: "MaxPlug Wallet (Default)",
        );

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        color: scaffoldBackgroundColor,
        child: Column(
          children: [
            buildAccountDetailsCard("Account number", accountDetails.number),
            const SizedBox(height: 20),
            buildAccountDetailsCard("Account name", accountDetails.accountName),
            const SizedBox(height: 20),
            buildAccountDetailsCard("Bank name", accountDetails.bankName),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicAccountTab(AsyncValue<DynamicAccountModel?> asyncValue) {
    return asyncValue.when(
      loading:
          () => const Center(child: CircularProgressIndicator(color: primary)),
      error: (e, st) => _buildErrorState(e.toString(), false),
      data: (dynamicAccount) {
        // If no account generated yet, show input form
        if (dynamicAccount == null) {
          return _buildAmountInputForm();
        }
        // Otherwise show the generated account details
        return _buildDynamicAccountDetails(dynamicAccount);
      },
    );
  }

  Widget _buildAmountInputForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            // Info Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade700,
                    size: 24,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: AppText.body(
                      'Generate a temporary account for a specific amount',
                      fontSize: 13.sp,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 30.h),

            AppText.body(
              'Enter Amount',
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),

            SizedBox(height: 8.h),

            // Amount Input Field
            Container(
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter amount (e.g., 200)',
                  hintStyle: GoogleFonts.inter(
                    color: Colors.grey.shade400,
                    fontSize: 14.sp,
                  ),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: AppText.body(
                      '₦',
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: white,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  return null;
                },
              ),
            ),

            SizedBox(height: 30.h),

            // Generate Button
            SizedBox(
              width: double.infinity,
              child: AppButton.primary(
                title: 'Generate Account',
                onTap: _generateDynamicAccount,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicAccountDetails(DynamicAccountModel dynamicAccount) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Success Message
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade700,
                  size: 24,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppText.body(
                    dynamicAccount.message,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade900,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),

          // Note/Instruction - Highlighted
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.orange.shade300, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange.shade700,
                      size: 24,
                    ),
                    SizedBox(width: 8.w),
                    AppText.body(
                      'Important Notice',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade900,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                AppText.body(
                  dynamicAccount.account.note,
                  fontSize: 13.sp,
                  color: Colors.orange.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ),

          SizedBox(height: 24.h),

          AppText.body(
            'Account Details',
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: black,
          ),

          SizedBox(height: 12.h),

          // Account Details Cards
          buildAccountDetailsCard("Bank Name", dynamicAccount.account.name),
          SizedBox(height: 16.h),
          buildAccountDetailsCard(
            "Account Name",
            dynamicAccount.account.accountName,
          ),
          SizedBox(height: 16.h),
          buildAccountDetailsCard(
            "Account Number",
            dynamicAccount.account.number,
          ),

          SizedBox(height: 32.h),

          // Return to Dashboard Button
          SizedBox(
            width: double.infinity,
            child: AppButton.primary(
              title: 'Sent, Return to Dashboard',
              onTap: _returnToDashboard,
            ),
          ),

          SizedBox(height: 16.h),

          // Generate New Account Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ref.read(dynamicAccountNotifierProvider.notifier).reset();
                _amountController.clear();
              },
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                side: BorderSide(color: primary, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: AppText.body(
                'Generate New Account',
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAccountDetailsCard(String title, String body) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(
                  title,
                  fontSize: 12.sp,
                  color: Colors.grey.shade600,
                ),
                SizedBox(height: 4.h),
                AppText.body(
                  body,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
          SizedBox(width: 20.w),
          InkWell(
            onTap: () => _copyToClipboard(title, body),
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: primaryLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(Icons.copy, size: 20, color: primary),
            ),
          ),
        ],
      ),
    );
  }
}
