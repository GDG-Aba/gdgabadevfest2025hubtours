import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/svg_url.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class FundWalletScreen extends StatelessWidget {
  const FundWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: CustomAppbar(title: "Fund Wallet"),
        body: Column(
          children: [
            TabBar(
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.black,
              unselectedLabelColor: black,
              indicatorColor: primaryLight,
              dividerColor: black.withOpacity(.3),
              dividerHeight: 1,
              indicatorPadding: EdgeInsets.symmetric(horizontal: 16),
              labelStyle: GoogleFonts.inter(fontSize: 14.sp),
              indicatorWeight: 1,
              tabs: [
                Tab(text: "Account Details"),
                Tab(text: "Dynamic account"),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [buildAccountDetailsTab(), buildAccountDetailsTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAccountDetailsTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        color: scaffoldBackgroundColor,
        child: Column(
          children: [
            buildAccountDetailsCard("Account number", "8828828882"),
            SizedBox(height: 20),
            buildAccountDetailsCard("Account name", "Hussain Zubir"),
            SizedBox(height: 20),
            buildAccountDetailsCard("Bank name", "MaxPlug Wallet"),
          ],
        ),
      ),
    );
  }

  Widget buildAccountDetailsCard(String title, String body) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(title, fontSize: 12.sp),
              AppText.body(body, fontSize: 17.sp, fontWeight: FontWeight.w700),
            ],
          ),
          SizedBox(width: 20),
          SvgPicture.asset(copyIcon),
        ],
      ),
    );
  }
}
