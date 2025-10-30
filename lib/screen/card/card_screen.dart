import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/card_provider/card_model.dart'; // Assuming this is VirtualCardModel
import 'package:maxplug/controller/card_provider/virtual_card_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/controller/transaction_provider/transaction_history_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/card/widgets/action_buttons.dart';
import 'package:maxplug/screen/card/widgets/card_carousel.dart';
import 'package:maxplug/screen/card/widgets/card_indicators.dart';
import 'package:maxplug/screen/card/widgets/currency_toggle.dart';
import 'package:maxplug/screen/card/widgets/transactions_list.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';

// Changed from StatefulWidget to ConsumerStatefulWidget
class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

// Changed from State to ConsumerState
class _CardsScreenState extends ConsumerState<CardsScreen> {
  String selectedCurrency = 'NGN';
  int? expandedCardIndex;
  int currentCardIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Invalidate the card provider to force a refresh on entry
      ref.invalidate(virtualCardProvider);
    });
  }

  // Retrieves and filters cards from the VirtualCardProvider
  List<VirtualCardModel> get filteredCards {
    final cardState = ref.watch(virtualCardProvider);
    // Use .whenOrNull to gracefully handle loading/error states without crashing
    return cardState.whenOrNull(
          data:
              (cards) =>
                  cards
                      .where((card) => card.currency == selectedCurrency)
                      .toList(),
        ) ??
        []; // Returns empty list if data is not available
  }

  // Helper method to reset state when currency changes
  void _resetCardView(int page) {
    final cardsLength = filteredCards.length;
    final newIndex =
        cardsLength == 0 ? 0 : (page < cardsLength ? page : cardsLength - 1);

    currentCardIndex = newIndex;
    expandedCardIndex = null;

    if (cardsLength > 0) {
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
    // Also invalidate transactions to load history for the new card's currency/account
    ref.invalidate(transactionHistoryNotifierProvider);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the card provider to get the current state of the cards
    final cardState = ref.watch(virtualCardProvider);
    final cards = filteredCards;

    // Widget to hold the main content (carousel, balance, buttons, transactions)
    Widget mainContent;

    // 1. LOADING STATE (Priority: Display loader while fetching cards)
    if (cardState.isLoading) {
      mainContent = const Expanded(
        child: Center(child: CircularProgressIndicator(color: primary)),
      );
    }
    // 2. EMPTY STATE (Cards are done loading, but there are none)
    else if (cards.isEmpty) {
      mainContent = Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppText.body(
                "No $selectedCurrency cards available.",
                fontSize: 18.sp,
                color: Colors.grey.shade600,
              ),
              SizedBox(height: 8.h),
              // button to create card
              // SizedBox(
              //   width: 309.w,
              //   child: AppButton.primary(
              //     title: 'Create Card',
              //     onTap: () {
              //       ref.read(routerProvider).pushNamed(createcard);
              //     },
              //   ),
              // ),
            ],
          ),
        ),
      );
    }
    // 3. DATA AVAILABLE STATE
    else {
      // Ensure currentCardIndex is clamped to the size of the filtered list
      currentCardIndex = currentCardIndex.clamp(0, cards.length - 1);

      // Map VirtualCardModel back to a List<Map<String, dynamic>>
      final List<Map<String, dynamic>> cardsAsMaps =
          cards
              .map(
                (card) => {
                  "id": card.id ?? '',
                  "holderName": card.holderName ?? '',
                  "cardNumber": card.cardNumber ?? '',
                  "maskedNumber": "**** ${card.lastFour ?? 'XXXX'}",
                  "expiryDate": card.expiry ?? '',
                  "cvv": card.ccv ?? '',
                  "balance": card.balance ?? '',
                  "currency": card.currency ?? '',
                  "type": card.brand ?? '', // 'brand' maps to 'type'
                },
              )
              .toList();

      mainContent = Expanded(
        child: Column(
          children: [
            // CARD CAROUSEL
            CardsCarousel(
              cards: cardsAsMaps,
              expandedCardIndex: expandedCardIndex,
              currentCardIndex: currentCardIndex,
              pageController: _pageController,
              onPageChanged: (index) {
                setState(() {
                  currentCardIndex = index;
                  expandedCardIndex = null;
                });
                // Invalidate transactions when the card view changes
                ref.invalidate(transactionHistoryNotifierProvider);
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
            if (cards.length > 1)
              CardIndicators(
                cardCount: cards.length,
                currentIndex: currentCardIndex,
              ),

            // Card Balance
            CardBalance(card: cards[currentCardIndex]), SizedBox(height: 10.h),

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
              cardId: cards[currentCardIndex].cardID.toString(),
            ),

            SizedBox(height: 10.h),

            // TRANSACTION HISTORY SECTION (Using Consumer to fetch data)
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final transactionsState = ref.watch(
                    transactionHistoryNotifierProvider,
                  );

                  return transactionsState.when(
                    loading:
                        () => const Center(
                          // Show loader specifically for transactions
                          child: CircularProgressIndicator(color: primary),
                        ),
                    error:
                        (err, stack) => Center(
                          child: AppText.body(
                            "Error loading transactions: ${err.toString().split(':').last.trim()}",
                            color: Colors.red,
                            maxLines: 2,
                          ),
                        ),
                    data: (history) {
                      // Assuming TransactionHistory has a 'data' field of List<Map<String, dynamic>>
                      final List<Transaction> transactionsList = history.data;

                      if (transactionsList.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 20.h),
                            child: AppText.body(
                              "No transactions found for this card.",
                              color: Colors.grey.shade600,
                            ),
                          ),
                        );
                      }

                      return TransactionsList(transactions: transactionsList);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scaffoldBackgroundColor,
        centerTitle: true,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: AppText.body("Cards", fontSize: 17.sp),
      ),
      backgroundColor: scaffoldBackgroundColor,

      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CurrencyToggle(
                      selectedCurrency: selectedCurrency,
                      onCurrencyChanged: (currency) {
                        setState(() {
                          selectedCurrency = currency;
                          // Reset card view after filtering occurs and load new transactions
                          _resetCardView(0);
                        });
                      },
                    ),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: GestureDetector(
                        onTap: () {
                          ref.read(routerProvider).pushNamed(createcard);
                        },

                        child: Icon(Icons.add, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                // Display main content based on API state (Loader or Card UI/Empty State)
                mainContent,
              ],
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }
}

// Card Balance Component: Updated to accept VirtualCardModel
class CardBalance extends StatelessWidget {
  final VirtualCardModel
  card; // Changed type from Map<String, dynamic> to VirtualCardModel

  const CardBalance({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    String currencySymbol = card.currency == 'USD' ? '\$' : '₦';
    // FIX: Provide a default string ('0.00') if card.balance is null
    final balanceDisplay = card.balance ?? '0.00';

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
          // Use the balance property from the model
          '$currencySymbol$balanceDisplay',
          color: Colors.black,
          fontSize: 28.sp,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }
}
