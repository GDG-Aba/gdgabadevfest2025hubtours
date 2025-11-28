import 'package:flutter/material.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: CustomAppbar(title: "POS", hasBackButton: false),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(posImg),
              SizedBox(height: 20),
              AppText.body("Coming soon...", fontSize: 20),
              SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}
