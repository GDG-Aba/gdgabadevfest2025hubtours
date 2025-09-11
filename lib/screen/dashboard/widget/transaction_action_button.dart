import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';

class TransactionActionButton extends StatelessWidget {
  const TransactionActionButton({
    super.key,
    required this.onTap,
    required this.text,
  });

  final VoidCallback onTap;
  final String text;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8),
        width: 150.w,
        decoration: BoxDecoration(
          color: secondary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppText.body(text, color: white),
            SizedBox(width: 6),
            Icon(Icons.keyboard_arrow_down, color: white, size: 16),
          ],
        ),
      ),
    );
  }
}
