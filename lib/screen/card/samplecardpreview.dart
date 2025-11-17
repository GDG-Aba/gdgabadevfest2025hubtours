import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/utils/text.dart';

class SampleCardPreview extends StatelessWidget {
  final String currency;
  final String userName;

  const SampleCardPreview({
    super.key,
    required this.currency,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = currency == "USD" ? "\$" : "₦";

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF003B8F), Color(0xFF0064D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.body(
            "Virtual $currency",
            color: Colors.white,
            fontSize: 14.sp,
          ),

          SizedBox(height: 6),

          AppText.body(
            symbol,
            color: Colors.white,
            fontSize: 26.sp,
            fontWeight: FontWeight.bold,
          ),

          SizedBox(height: 20),

          Row(
            children: [
              AppText.body(
                "****  ****  ****  1234",
                color: Colors.white70,
                fontSize: 16.sp,
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.lock, color: Colors.white, size: 18),
              ),
            ],
          ),

          SizedBox(height: 20),

          AppText.body("CARD HOLDER", color: Colors.white70, fontSize: 10.sp),
          AppText.body(
            userName.toUpperCase(),
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}
