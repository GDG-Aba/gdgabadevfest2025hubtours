import 'package:flutter/material.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/dashboard/widget/services_card.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "More"),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            MoreServicesCard(),
            SizedBox(height: 30),
            // MoreServicesCard2(),
          ],
        ),
      ),
    );
  }
}
