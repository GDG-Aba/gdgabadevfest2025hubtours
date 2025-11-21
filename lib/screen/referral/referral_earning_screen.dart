import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

// Provider for referral data
final referralEarningDataProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final dio = ref.read(apiServiceProvider);
  final response = await dio.get('https://maxplug.xyz/app/account/referral');
  print('response');
  print(response.data);
  //
  if (response.data['referralCode'] != null) {
    return response.data;
  } else {
    throw Exception('Failed to load referral data');
  }
});

class ReferralEarningScreen extends ConsumerWidget {
  const ReferralEarningScreen({super.key});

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
    final referralData = ref.watch(referralEarningDataProvider);

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: referralData.when(
          data: (data) {
            final referralCode = data['referralCode'].toString();
            final bonus = data['bonus'].toString();
            final referralCount = data['referralCount'].toString();

            return Column(
              children: [
                SizedBox(height: 20),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.arrow_back_ios, color: black),
                      ),
                      AppText.body("Refer a friend", fontSize: 20),
                      Row(
                        children: [
                          AppText.body("Rules", fontWeight: FontWeight.w700),
                          Icon(Icons.info, color: Colors.grey[400], size: 15),
                        ],
                      ),
                    ],
                  ),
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
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            AppText.body("Commission earned", fontSize: 12.sp),
                            SizedBox(height: 5),
                            AppText.body("₦$bonus", fontSize: 30),
                          ],
                        ),
                        Container(
                          width: 1,
                          height: 45,
                          color: black.withOpacity(.2),
                        ),
                        Column(
                          children: [
                            AppText.body("Total referrals", fontSize: 12.sp),
                            SizedBox(height: 5),
                            AppText.body(referralCount, fontSize: 30),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                // GestureDetector(
                //   onTap: () {
                //     // Add withdraw functionality here
                //   },
                //   child: Container(
                //     padding: EdgeInsets.symmetric(
                //       horizontal: 20.w,
                //       vertical: 8.h,
                //     ),
                //     decoration: BoxDecoration(
                //       color: secondary,
                //       borderRadius: BorderRadius.circular(20),
                //     ),
                //     child: AppText.body(
                //       "Withdraw",
                //       fontSize: 18.sp,
                //       color: white,
                //     ),
                //   ),
                // ),
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Image.asset(referralImg),
                ),
                SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: AppButton.primary(
                    title: "Return to dashboard",
                    onTap: () {
                      Navigator.pop(context);
                      // ref.read(routerProvider).pushNamed(homeNav);
                    },
                  ),
                ),
              ],
            );
          },
          loading:
              () => Column(
                children: [
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios, color: black),
                        ),
                        AppText.body("Refer a friend", fontSize: 20),
                        // Row(
                        //   children: [
                        //     AppText.body("Rules", fontWeight: FontWeight.w700),
                        //     Icon(Icons.info, color: Colors.grey[400], size: 15),
                        //   ],
                        // ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: CircularProgressIndicator(color: secondary),
                    ),
                  ),
                ],
              ),
          error:
              (error, stack) => Column(
                children: [
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios, color: black),
                        ),
                        AppText.body("Refer a friend", fontSize: 20),
                        Row(
                          children: [
                            AppText.body("Rules", fontWeight: FontWeight.w700),
                            Icon(Icons.info, color: Colors.grey[400], size: 15),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          SizedBox(height: 16),
                          AppText.body(
                            "Failed to load referral data",
                            fontSize: 16,
                            color: Colors.red,
                          ),
                          SizedBox(height: 8),
                          TextButton(
                            onPressed:
                                () => ref.refresh(referralEarningDataProvider),
                            child: AppText.body("Retry", color: secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }
}
