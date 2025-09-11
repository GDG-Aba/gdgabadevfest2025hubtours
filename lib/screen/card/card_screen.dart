import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/card/widgets/action_buttons.dart';
import 'package:maxplug/screen/card/widgets/card_carousel.dart';
import 'package:maxplug/screen/card/widgets/card_indicators.dart';
import 'package:maxplug/screen/card/widgets/currency_toggle.dart';
import 'package:maxplug/screen/card/widgets/transactions_list.dart';
import 'package:maxplug/utils/text.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  String selectedCurrency = 'NGN';
  int? expandedCardIndex;
  int currentCardIndex = 0;
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> cards = [
    {
      "id": 1,
      "holderName": "HUSSAIN ZUBIR",
      "cardNumber": "4929 3345 8210 7654",
      "maskedNumber": "**** 6473",
      "expiryDate": "07/27",
      "cvv": "284",
      "balance": "4,700.00",
      "currency": "NGN",
      "type": "VISA",
    },
    {
      "id": 2,
      "holderName": "HUSSAIN ZUBIR",
      "cardNumber": "5678 9012 3456 7890",
      "maskedNumber": "**** 7890",
      "expiryDate": "12/26",
      "cvv": "123",
      "balance": "2,150.50",
      "currency": "NGN",
      "type": "MASTERCARD",
    },
    {
      "id": 3,
      "holderName": "HUSSAIN ZUBIR",
      "cardNumber": "4111 1111 1111 1111",
      "maskedNumber": "**** 1111",
      "expiryDate": "09/25",
      "cvv": "456",
      "balance": "8,920.75",
      "currency": "USD",
      "type": "VISA",
    },
    {
      "id": 4,
      "holderName": "HUSSAIN ZUBIR",
      "cardNumber": "3782 8224 6310 005",
      "maskedNumber": "**** 0005",
      "expiryDate": "05/28",
      "cvv": "789",
      "balance": "1,250.25",
      "currency": "USD",
      "type": "AMEX",
    },
  ];

  final List<Map<String, dynamic>> transactions = [
    {
      "name": "Anna",
      "time": "6:42PM",
      "amount": "+\$20",
      "type": "credit",
      "emoji": "❤️",
      "hash": "89a5a0dbea8fe0cc3364dca25182f6",
    },
    {
      "name": "Chips",
      "time": "3:02PM",
      "amount": "-\$25",
      "type": "debit",
      "emoji": "🍟",
      "hash": "6e0f217459b16e42a47f6ae35e67157dc2",
    },
    {
      "name": "Anna",
      "time": "6:42PM",
      "amount": "+\$20",
      "type": "credit",
      "emoji": "❤️",
      "hash": "89a5a0dbea8fe0cc3364dca25182f6",
    },
  ];

  List<Map<String, dynamic>> get filteredCards {
    return cards.where((card) => card['currency'] == selectedCurrency).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: scaffoldBackgroundColor,
        centerTitle: true,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: AppText.body("Cards", fontSize: 17.sp),
      ),
      backgroundColor: scaffoldBackgroundColor,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          children: [
            CurrencyToggle(
              selectedCurrency: selectedCurrency,
              onCurrencyChanged: (currency) {
                setState(() {
                  selectedCurrency = currency;
                  currentCardIndex = 0;
                  expandedCardIndex = null;
                  _pageController.animateToPage(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                });
              },
            ),
            SizedBox(height: 20.h),
            CardsCarousel(
              cards: filteredCards,
              expandedCardIndex: expandedCardIndex,
              currentCardIndex: currentCardIndex,
              pageController: _pageController,
              onPageChanged: (index) {
                setState(() {
                  currentCardIndex = index;
                  expandedCardIndex = null;
                });
              },
              onCardTapped: (index) {
                setState(() {
                  if (expandedCardIndex == index) {
                    expandedCardIndex = null;
                  } else {
                    expandedCardIndex = index;
                  }
                });
              },
            ),

            // Card Indicators
            if (filteredCards.length > 1)
              CardIndicators(
                cardCount: filteredCards.length,
                currentIndex: currentCardIndex,
              ),

            // Card Balance
            if (filteredCards.isNotEmpty)
              CardBalance(card: filteredCards[currentCardIndex]),

            SizedBox(height: 10.h),

            ActionButtons(
              selectedCurrency: selectedCurrency,
              showCardDetails: expandedCardIndex != null,
              onViewTapped: () {
                setState(() {
                  if (expandedCardIndex != null) {
                    expandedCardIndex = null;
                  } else {
                    expandedCardIndex = currentCardIndex;
                  }
                });
              },
            ),

            SizedBox(height: 10.h),

            // Transactions Section
            Expanded(child: TransactionsList(transactions: transactions)),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}

// Card Balance Component
class CardBalance extends StatelessWidget {
  final Map<String, dynamic> card;

  const CardBalance({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    String currencySymbol = card['currency'] == 'USD' ? '\$' : '₦';

    return Column(
      children: [
        AppText.body(
          'Card Balance',
          color: Colors.black,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
        SizedBox(height: 8.h),
        AppText.body(
          '$currencySymbol${card["balance"]}',

          color: Colors.black,
          fontSize: 28.sp,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }
}
