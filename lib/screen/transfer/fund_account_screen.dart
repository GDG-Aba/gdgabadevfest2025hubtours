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
// Import Notification components (assuming these paths are correct)
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart'; // Assuming you use this in your main app structure

// Change StatelessWidget to ConsumerStatefulWidget
class FundWalletScreen extends ConsumerStatefulWidget {
  const FundWalletScreen({super.key});

  @override
  ConsumerState<FundWalletScreen> createState() => _FundWalletScreenState();
}

class _FundWalletScreenState extends ConsumerState<FundWalletScreen> {
  // 2. New Method to handle copying and notification
  void _copyToClipboard(String title, String content) async {
    await Clipboard.setData(ClipboardData(text: content));

    // Display the success notification
    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: 'Copied Successfully!',
            message: '$title: "$content" has been copied to your clipboard.',
            color: Colors.green,
            icon: Icons.copy,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider to get the async value
    final accountDetailsAsyncValue = ref.watch(accountDetailsNotifierProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: const CustomAppbar(title: "Fund Wallet"),
        body: Stack(
          // Wrap body in Stack to show NotificationTab on top
          children: [
            Column(
              children: [
                // --- TabBar remains the same ---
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
                    Tab(text: "Dynamic account"),
                  ],
                ),
                // --- TabBarView updated to handle AsyncValue ---
                Expanded(
                  child: TabBarView(
                    children: [
                      // First Tab (Account Details)
                      accountDetailsAsyncValue.when(
                        loading:
                            () => const Center(
                              child: CircularProgressIndicator(color: primary),
                            ),
                        error: (e, st) => _buildErrorState(e.toString()),
                        data:
                            (accountDetails) => _buildAccountDetailsTab(
                              accountDetails,
                              isDynamic: false,
                            ),
                      ),
                      // Second Tab (Dynamic account)
                      accountDetailsAsyncValue.when(
                        loading:
                            () => const Center(
                              child: CircularProgressIndicator(color: primary),
                            ),
                        error: (e, st) => _buildErrorState(e.toString()),
                        data:
                            (accountDetails) => _buildAccountDetailsTab(
                              accountDetails,
                              isDynamic: true,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const NotificationTab(), // Add the Notification Tab
          ],
        ),
      ),
    );
  }

  /// Builds the error state widget with a retry button
  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppText.body('Error fetching account details:'),
            SizedBox(height: 8.h),
            // Removed specific error text as per your provided error widget implementation
            SizedBox(height: 16.h),
            TextButton(
              // Invalidate and refetch the data
              onPressed: () => ref.invalidate(accountDetailsNotifierProvider),
              child: AppText.body('Retry', color: primary),
            ),
          ],
        ),
      ),
    );
  }

  // Builds the Account Details Tab, taking the fetched model
  Widget _buildAccountDetailsTab(
    AccountDetailsModel? data, {
    required bool isDynamic,
  }) {
    // Use fallback data if data is null or for the Dynamic Account tab if needed
    final accountDetails =
        data ??
        AccountDetailsModel(
          number: "Not available",
          accountName: "Not available",
          bankName: "MaxPlug Wallet (Default)",
        );

    // If this is the Dynamic account tab, you might display different details
    // Here, we just display the same fetched data for demonstration.
    // If it were truly dynamic, you'd use the `isDynamic` flag to fetch/display different data.

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        color: scaffoldBackgroundColor,
        child: Column(
          children: [
            // 1. Account Number
            buildAccountDetailsCard("Account number", accountDetails.number),
            const SizedBox(height: 20),
            // 2. Account Name (from local storage)
            buildAccountDetailsCard("Account name", accountDetails.accountName),
            const SizedBox(height: 20),
            // 3. Bank Name (from API, e.g., Palmpay)
            buildAccountDetailsCard("Bank name", accountDetails.bankName),
          ],
        ),
      ),
    );
  }

  /// Reusable widget for account detail display, now with copy functionality
  Widget buildAccountDetailsCard(String title, String body) {
    // const String copyIcon = "assets/icons/copy.svg"; // Example path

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
                AppText.body(title, fontSize: 12.sp),
                AppText.body(
                  body,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
          SizedBox(width: 20.w),
          // 3. Wrap the icon with InkWell/GestureDetector to enable tap
          InkWell(
            onTap: () {
              // Call the copy method, passing the title and the content to copy
              _copyToClipboard(title, body);
            },
            child: Padding(
              padding: EdgeInsets.all(4.w), // Add padding for a larger tap area
              child: const Icon(Icons.copy, size: 20, color: Colors.grey),
              // SvgPicture.asset(copyIcon), // If you prefer SVG
            ),
          ),
        ],
      ),
    );
  }
}
