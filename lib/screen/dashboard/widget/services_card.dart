import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/svg_url.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';

class ServicesCard extends ConsumerWidget {
  ServicesCard({super.key, required this.fromMorePage});

  final bool fromMorePage;

  final List<String> icons1 = [phoneIcon, swapIcon, tvIcon, electricityIcon];
  final List<String> icons2 = [giftcardIcon, loanIcon, savingsIcon, moreIcon];

  final List<String> label1 = ["Airtime", "Data", "Tv", "Electricity"];
  final List<String> label2 = ["Giftcard", "Loan", "Savings", "More"];

  List<String> get routes1 => [
    buyAirtimeScreen,
    buyDataScreen,
    buyCableScreen,
    buyElectricityScreen,
  ];

  final List<String> routes2 = [
    buyGiftCardScreen,
    loanScreen,
    savingScreen,
    moreScreen,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<String> filteredIcons2 =
        fromMorePage
            ? icons2.where((icon) => icon != moreIcon).toList()
            : icons2;

    List<String> filteredLabel2 =
        fromMorePage
            ? label2.where((label) => label != "More").toList()
            : label2;

    List<String> filteredRoutes2 =
        fromMorePage
            ? routes2.where((route) => route != moreScreen).toList()
            : routes2;

    return Container(
      padding: EdgeInsets.all(10),
      // height: 180.h,
      width: double.infinity,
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(2, (index1) {
          List<String> currentIcons = index1 == 0 ? icons1 : filteredIcons2;
          List<String> currentLabels = index1 == 0 ? label1 : filteredLabel2;
          List<String> currentRoutes = index1 == 0 ? routes1 : filteredRoutes2;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(currentIcons.length, (index) {
              return InkWell(
                onTap: () {
                  ref.read(routerProvider).pushNamed(currentRoutes[index]);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          currentIcons[index],
                          height: 20,
                        ),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppText.body(
                      currentLabels[index],
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}

class MoreServicesCard extends ConsumerWidget {
  MoreServicesCard({super.key});

  List<String> icons = [examIcon, boostIcon];
  // List<String> icons = [eSimIcon, flightIcon, examIcon, scheduleIcon];

  List<String> label = ["Exam pin", "Boost"];
  // List<String> label = ["E-sim", "Flight", "Exam pin", "Airtime swap"];

  List<String> routes = [
    // eSimScreen,
    // flightScreen,
    buyExamPinScreen, boostSocialsScreen,
    // scheduleOrderScreen,
  ];

  // List<String> icons = [eSimIcon, flightIcon, examIcon, scheduleIcon];

  // List<String> label = ["E-sim", "Flight", "Exam pin", "Airtime swap"];

  // List<String> routes = [
  //   eSimScreen,
  //   flightScreen,
  //   buyExamPinScreen,
  //   scheduleOrderScreen,
  // ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(20),
      // height: 120.h,
      width: double.infinity,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(2, (index) {
          return InkWell(
            onTap: () {
              ref.read(routerProvider).pushNamed(routes[index]);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(icons[index], height: 20),
                  ),
                ),
                SizedBox(height: 5.h),
                AppText.body(
                  label[index],
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class MoreServicesCard2 extends ConsumerWidget {
  MoreServicesCard2({super.key});

  List<String> icons = [boostIcon];
  // List<String> icons = [bulkSmsIcon, airtimeSwapIcon, boostIcon];

  List<String> label = ["Boost"];
  // List<String> label = ["Bulk sms", "Airtime swap", "Boost"];

  List<String> routes = [bulkSmsScreen, swapAirtimeScreen, boostSocialsScreen];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(20),
      // height: 120.h,
      width: double.infinity,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(0, (index) {
          return InkWell(
            onTap: () {
              ref.read(routerProvider).pushNamed(routes[index]);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(icons[index], height: 20),
                  ),
                ),
                SizedBox(height: 5.h),
                AppText.body(
                  label[index],
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
