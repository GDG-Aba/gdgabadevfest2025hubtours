// Card Indicators Component
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardIndicators extends StatelessWidget {
  final int cardCount;
  final int currentIndex;

  const CardIndicators({
    super.key,
    required this.cardCount,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          cardCount,
          (index) => Container(
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            width: currentIndex == index ? 20.w : 8.w,
            height: 8.h,
            decoration: BoxDecoration(
              color: currentIndex == index ? Colors.green : Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}
