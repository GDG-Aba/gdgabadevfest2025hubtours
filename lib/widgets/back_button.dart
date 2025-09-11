import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, __) {
        return InkWell(
          splashColor: scaffoldBackgroundColor,
          highlightColor: scaffoldBackgroundColor,
          onTap: () {
            Navigator.pop(context);
          },
          child: Center(child: Icon(Icons.arrow_back_ios, color: textgrey)),
        );
      },
    );
  }
}
