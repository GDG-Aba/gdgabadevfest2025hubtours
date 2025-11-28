import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

// Provider for referral earning data with error handling
final referralEarningDataProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
      try {
        final dio = ref.read(apiServiceProvider);
        final response = await dio.get(
          'https://maxplug.xyz/app/account/referral',
        );

        print('=== REFERRAL EARNING DATA RESPONSE ===');
        print(response.data);
        print('=======================================');

        if (response.data != null && response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;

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
        print('=== REFERRAL EARNING DATA ERROR ===');
        print('Error: $e');
        print('====================================');

        // Return default data instead of throwing
        return {'referralCode': 'N/A', 'bonus': '0', 'referralCount': '0'};
      }
    });

class ReferralEarningScreen extends ConsumerWidget {
  const ReferralEarningScreen({super.key});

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
    final referralData = ref.watch(referralEarningDataProvider);

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: referralData.when(
          data: (data) {
            final referralCode = data['referralCode']?.toString() ?? 'N/A';
            final bonus = data['bonus']?.toString() ?? '0';
            final referralCount = data['referralCount']?.toString() ?? '0';
            final hasValidCode =
                referralCode != 'N/A' && referralCode.isNotEmpty;

            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 20),

                  // Header
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios, color: black),
                        ),
                        AppText.body("Refer a friend", fontSize: 20),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // Referral Code Copy Section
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
                              hasValidCode ? lightGreen : Colors.grey.shade300,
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
                                    hasValidCode ? black : Colors.grey.shade600,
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

                  // Warning if code not available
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
                                "Unable to load referral code.",
                                fontSize: 12.sp,
                                color: Colors.orange.shade900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 20),

                  // Stats Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                AppText.body(
                                  "Commission earned",
                                  fontSize: 12.sp,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 5),
                                AppText.body(
                                  "₦$bonus",
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 45,
                            color: black.withOpacity(.2),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                AppText.body(
                                  "Total referrals",
                                  fontSize: 12.sp,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 5),
                                AppText.body(
                                  referralCount,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // Referral Image
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Image.asset(referralImg),
                  ),

                  SizedBox(height: 30),

                  // Return Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: AppButton.primary(
                      title: "Return",
                      onTap: () => Navigator.pop(context),
                    ),
                  ),

                  SizedBox(height: 30),
                ],
              ),
            );
          },
          loading:
              () => Column(
                children: [
                  SizedBox(height: 20),

                  // Header
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios, color: black),
                        ),
                        AppText.body("Refer a friend", fontSize: 20),
                      ],
                    ),
                  ),

                  SizedBox(height: MediaQuery.of(context).size.height * 0.3),

                  CircularProgressIndicator(color: secondary),
                  SizedBox(height: 16),
                  AppText.body(
                    "Loading referral data...",
                    fontSize: 14.sp,
                    color: Colors.grey,
                  ),
                ],
              ),
          error:
              (error, stack) => SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 20),

                    // Header
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.arrow_back_ios, color: black),
                          ),
                          AppText.body("Refer a friend", fontSize: 20),
                        ],
                      ),
                    ),

                    SizedBox(height: MediaQuery.of(context).size.height * 0.2),

                    // Error State
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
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
                                    () => ref.refresh(
                                      referralEarningDataProvider,
                                    ),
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
                  ],
                ),
              ),
        ),
      ),
    );
  }
}
