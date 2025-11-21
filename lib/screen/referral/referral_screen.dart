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

// Provider for referral data
final referralDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.read(apiServiceProvider);
  final response = await dio.get('https://maxplug.xyz/app/account/referral');
  print('response');
  print(response.data);

  if (response.data['referralCode'] != null) {
    return response.data;
  } else {
    throw Exception('Failed to load referral data');
  }
});

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  void _copyToClipboard(BuildContext context, String referralCode) {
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

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: referralData.when(
          data: (data) {
            final referralCode = data['referralCode'].toString();
            return Column(
              children: [
                SizedBox(height: 30),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [AppText.body("Refer a friend", fontSize: 20)],
                  ),
                ),
                Image.asset(referralImg),
                SizedBox(height: 20),
                AppText.body("Invite friends to help you win", fontSize: 16),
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: GestureDetector(
                    onTap: () => _copyToClipboard(context, referralCode),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: lightGreen,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: AppText.body(
                              "Click to copy your referral code - $referralCode",
                              fontSize: 13.sp,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(width: 10),
                          SvgPicture.asset(copyIcon2, width: 20, height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: AppButton.primary(
                    title: "Continue",
                    onTap: () {
                      ref.read(routerProvider).pushNamed(referralEarningScreen);
                    },
                  ),
                ),
              ],
            );
          },
          loading:
              () => Center(child: CircularProgressIndicator(color: secondary)),
          error:
              (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red),
                    SizedBox(height: 16),
                    AppText.body(
                      "Failed to load referral data",
                      fontSize: 16,
                      color: Colors.red,
                    ),
                    SizedBox(height: 8),
                    TextButton(
                      onPressed: () => ref.refresh(referralDataProvider),
                      child: AppText.body("Retry", color: secondary),
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  }
}
