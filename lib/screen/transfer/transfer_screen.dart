import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/screen/transfer/transfer_to_bank_screen.dart';
import 'package:maxplug/screen/transfer/transfer_to_wallet_screen.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class TransferScreen extends StatelessWidget {
  const TransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        appBar: CustomAppbar(title: "Transfer"),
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
              tabs: [Tab(text: "To Maxplug Wallet"), Tab(text: "To Bank")],
            ),
            Expanded(
              child: const TabBarView(
                children: [TransferToWallet(), TransferToBank()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
