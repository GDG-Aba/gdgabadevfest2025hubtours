import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/screen/card/widgets/credit_card.dart';

class CardsCarousel extends StatelessWidget {
  final List<Map<String, dynamic>> cards;
  final int? expandedCardIndex;
  final int currentCardIndex;
  final PageController pageController;
  final Function(int) onPageChanged;
  final Function(int) onCardTapped;

  const CardsCarousel({
    super.key,
    required this.cards,
    required this.expandedCardIndex,
    required this.currentCardIndex,
    required this.pageController,
    required this.onPageChanged,
    required this.onCardTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            'No cards available',
            style: TextStyle(color: Colors.grey[600], fontSize: 16.sp),
          ),
        ),
      );
    }

    return SizedBox(
      height: 180.h,
      child: PageView.builder(
        controller: pageController,
        onPageChanged: onPageChanged,
        itemCount: cards.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: GestureDetector(
              onTap: () => onCardTapped(index),
              child: CreditCard(
                card: cards[index],
                isExpanded: expandedCardIndex == index,
              ),
            ),
          );
        },
      ),
    );
  }
}
