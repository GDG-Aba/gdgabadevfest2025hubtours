import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

// Provider for referral data with error handling
final referralDataProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  try {
    final dio = ref.read(apiServiceProvider);
    final response = await dio.get('https://maxplug.xyz/app/account/referral');

    print('=== REFERRAL DATA RESPONSE ===');
    print(response.data);
    print('==============================');

    if (response.data != null && response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;

      // Ensure referralCode exists, provide default if missing
      if (data['referralCode'] == null ||
          data['referralCode'].toString().isEmpty) {
        return {'referralCode': 'N/A', 'bonus': '0', 'referralCount': '0'};
      }

      return {
        'referralCode': data['referralCode']?.toString() ?? 'N/A',
        'bonus': data['bonus']?.toString() ?? '0',
        'referralCount': data['referralCount']?.toString() ?? '0',
      };
    } else {
      // Return default data instead of throwing
      return {'referralCode': 'N/A', 'bonus': '0', 'referralCount': '0'};
    }
  } catch (e) {
    print('=== REFERRAL DATA ERROR ===');
    print('Error: $e');
    print('===========================');

    // Return default data instead of throwing
    return {'referralCode': 'N/A', 'bonus': '0', 'referralCount': '0'};
  }
});

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  void _copyToClipboard(BuildContext context, String referralCode) {
    if (referralCode == 'N/A' || referralCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to copy referral code. Please try again later.',
          ),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final referralLink = 'www.maxplug.com.ng/$referralCode';
    Clipboard.setData(ClipboardData(text: referralLink));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Referral code copied to clipboard!'),
        duration: Duration(seconds: 2),
        backgroundColor: secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referralData = ref.watch(referralDataProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            child: referralData.when(
              data: (data) {
                final referralCode = data['referralCode']?.toString() ?? 'N/A';
                final hasValidCode =
                    referralCode != 'N/A' && referralCode.isNotEmpty;

                return Column(
                  children: [
                    SizedBox(height: 30),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText.body("Refer a friend", fontSize: 20),
                        ],
                      ),
                    ),
                    Image.asset(referralImg),
                    SizedBox(height: 20),
                    AppText.body(
                      "Invite friends to help you win",
                      fontSize: 16,
                    ),
                    AppText.body(
                      "upto ₦5,000 cash",
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 20),
                    AppText.body(
                      "How to get Bonus?",
                      fontSize: 14,
                      color: secondary,
                    ),
                    SizedBox(height: 20),

                    // Referral Code Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: GestureDetector(
                        onTap:
                            hasValidCode
                                ? () => _copyToClipboard(context, referralCode)
                                : null,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color:
                                hasValidCode
                                    ? lightGreen
                                    : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: AppText.body(
                                  hasValidCode
                                      ? "Click to copy your referral code - $referralCode"
                                      : "Referral code not available",
                                  fontSize: 13.sp,
                                  textAlign: TextAlign.center,
                                  color:
                                      hasValidCode
                                          ? black
                                          : Colors.grey.shade600,
                                ),
                              ),
                              if (hasValidCode) ...[
                                SizedBox(width: 10),
                                SvgPicture.asset(
                                  copyIcon2,
                                  width: 20,
                                  height: 20,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Show warning if code is not available
                    if (!hasValidCode) ...[
                      SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange.shade300),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.orange,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: AppText.body(
                                  "Unable to load referral code. Please check your connection and try again.",
                                  fontSize: 12.sp,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 30),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: AppButton.primary(
                        title: "Continue",
                        onTap: () {
                          ref
                              .read(routerProvider)
                              .pushNamed(referralEarningScreen);
                        },
                      ),
                    ),
                    SizedBox(height: 100),
                  ],
                );
              },
              loading:
                  () => SizedBox(
                    height: MediaQuery.of(context).size.height * 0.8,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: secondary),
                          SizedBox(height: 16),
                          AppText.body(
                            "Loading referral data...",
                            fontSize: 14.sp,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
              error:
                  (error, stack) => SizedBox(
                    height: MediaQuery.of(context).size.height * 0.8,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red.shade300,
                            ),
                            SizedBox(height: 24),
                            AppText.body(
                              "Unable to load referral data",
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12),
                            AppText.body(
                              "Please check your internet connection and try again.",
                              fontSize: 14.sp,
                              color: Colors.grey.shade600,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton.icon(
                                  onPressed:
                                      () => ref.refresh(referralDataProvider),
                                  icon: Icon(Icons.refresh, color: secondary),
                                  label: AppText.body(
                                    "Retry",
                                    color: secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 16),
                                TextButton.icon(
                                  onPressed: () => Navigator.pop(context),
                                  icon: Icon(
                                    Icons.arrow_back,
                                    color: Colors.grey,
                                  ),
                                  label: AppText.body(
                                    "Go Back",
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
