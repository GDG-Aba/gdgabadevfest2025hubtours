import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/dashboard_provider/referral_provider.dart';
import 'package:maxplug/controller/verification_provider/verification_status_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';

class DashBoardCard extends ConsumerWidget {
  const DashBoardCard({super.key});
  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text)).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText.body("Referral code copied!", color: white),
          backgroundColor: secondary,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDashboardData = ref.watch(dashboardNotifierProvider);
    return Container(
      padding: EdgeInsets.only(top: 10.h),
      width: double.infinity,
      height: 240.h,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: asyncDashboardData.when(
        data: (data) {
          return Column(
            children: [
              buildAccountSection(context, ref),
              SizedBox(height: 10.h),
              buildBalanceCard(data), // Pass data to the balance card
              SizedBox(height: 10.h),
              buildTransactionHeader(),
              SizedBox(height: 10.h),
              // The buildRecentTransactions must be wrapped in Expanded
              // to fill the remaining space in this Column.
              buildRecentTransactions(
                data.transactions,
              ), // Pass data to transactions
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget buildKycInfo() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: black),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: AppText.body(
        "Upgrade KYC to get account number",
        fontSize: 10.sp,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget buildBalanceCard(DashboardData data) {
    // Create a formatter for displaying Nigerian Naira with thousands separators
    final formatter = NumberFormat('#,##0', 'en_US');
    // Assuming data.wallet is a String, parse it to a number first
    final walletAmount = double.tryParse(data.wallet) ?? 0.0;
    // Format the number
    final formattedWallet = formatter.format(walletAmount);
    return Consumer(
      builder: (_, ref, __) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          height: 62.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.body(
                      "Available Balance",
                      fontSize: 10.sp,
                      color: white,
                    ),
                    AppText.body(
                      "₦$formattedWallet",
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: white,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    ref.read(routerProvider).pushNamed(transactionScreen);
                  },
                  child: Row(
                    children: [
                      AppText.body("History", fontSize: 11.sp, color: white),
                      SizedBox(width: 5.w),
                      Icon(Icons.arrow_forward_ios, size: 13.sp),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildAccountSection(BuildContext context, WidgetRef ref) {
    // Watch the KYC verification provider
    final kycApprovedAsync = ref.watch(verificationStatusNotifierProvider);

    return kycApprovedAsync.when(
      data: (isKycApproved) {
        if (isKycApproved) {
          // KYC approved → show account section
          final asyncUsername = ref.watch(usernameProvider);
          final asyncReferralData = ref.watch(referralNotifierProvider);

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 30.h,
                width: 220.w,
                decoration: BoxDecoration(
                  border: Border.all(width: .5, color: black),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Row(
                  children: [
                    Image.asset(maxplugLogo),
                    SizedBox(width: 5.w),
                    asyncUsername.when(
                      data:
                          (username) => SizedBox(
                            width: 100,
                            child: AppText.body(
                              username ?? 'John Doe',
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              color: black,
                            ),
                          ),
                      loading:
                          () => AppText.body(
                            "Loading...",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: black,
                          ),
                      error:
                          (err, stack) => AppText.body(
                            "Welcome back!",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: black,
                          ),
                    ),
                    SizedBox(width: 5.w),
                    Container(height: 10, width: .5, color: black),
                    SizedBox(width: 5.w),
                    asyncReferralData.when(
                      data:
                          (data) => AppText.body(
                            data.referralCode.toString(),
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: black,
                          ),
                      loading:
                          () => AppText.body(
                            "loading...",
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: black,
                          ),
                      error:
                          (error, stack) => AppText.body(
                            "N/A",
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.red,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              asyncReferralData.when(
                data:
                    (data) => GestureDetector(
                      onTap:
                          () => _copyToClipboard(
                            context,
                            data.referralCode.toString(),
                          ),
                      child: SvgPicture.asset(copyIcon),
                    ),
                loading: () => const SizedBox.shrink(),
                error: (error, stack) => const SizedBox.shrink(),
              ),
            ],
          );
        } else {
          // KYC not approved → show clickable notice
          return GestureDetector(
            onTap: () {
              // Redirect to KYC verification page
              ref.read(routerProvider).pushNamed(kycScreen);
            },
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
              margin: EdgeInsets.symmetric(horizontal: 20.w),
              decoration: BoxDecoration(
                color: secondaryLight.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: secondary, width: 1),
              ),
              child: Center(
                child: AppText.body(
                  "Click to Complete KYC",
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: secondary,
                ),
              ),
            ),
          );
        }
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stack) => AppText.body(
            "Failed to load KYC status",
            color: Colors.red,
            fontSize: 14.sp,
          ),
    );
  }

  Widget buildTransactionHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText.body("Recent Transactions", fontSize: 10.sp),
          AppText.body("See more", fontSize: 10.sp, color: secondary),
        ],
      ),
    );
  }

  Widget buildRecentTransactions(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return Container(
        alignment: Alignment.center, // Center the text within the container
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: AppText.body(
          "No recent transactions",
          fontSize: 14.sp,
          color: textgrey,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    // FIX: Removed the outer SizedBox and the unnecessary nested Expanded.
    // The Expanded now directly wraps the Padding/ListView.builder, allowing
    // the list to take up the remaining height in the parent Column.
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];

            return Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          transaction.status == '1'
                              ? Icons.error_outline_outlined
                              : Icons.check_circle_outline,
                          color:
                              transaction.status == '1'
                                  ? Colors.red
                                  : Colors.green,
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 70,
                                child: AppText.body(
                                  maxLines: 1,
                                  transaction.servicename,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 40),
                              SizedBox(
                                width: 100,
                                child: AppText.body(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  transaction.servicedesc,
                                  color: textgrey,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppText.body("₦${transaction.amount}", fontSize: 12.sp),
                        SizedBox(
                          width: 70,
                          child: AppText.body(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            transaction.transref,
                            color: textgrey,
                            fontSize: 8.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
