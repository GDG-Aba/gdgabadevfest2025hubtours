import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/buy_giftcard_tab.dart';
import 'package:maxplug/screen/services/widget/sell_giftcard_tab.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class GiftCardScreen extends ConsumerStatefulWidget {
  const GiftCardScreen({super.key});

  @override
  ConsumerState<GiftCardScreen> createState() => _GiftCardScreenState();
}

class _GiftCardScreenState extends ConsumerState<GiftCardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Gift Cards"),
      body: Stack(
        children: [
          Column(
            children: [
              // Tab Selector
              Container(
                // margin: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    // color: primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: Colors.green[900],
                  unselectedLabelColor: const Color.fromARGB(129, 0, 0, 0),
                  labelStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: "Buy Gift Card"),
                    Tab(text: "Sell Gift Card"),
                  ],
                ),
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [BuyGiftCardTab(), SellGiftCardTab()],
                ),
              ),
            ],
          ),
          const NotificationTab(),
        ],
      ),
    );
  }
}
