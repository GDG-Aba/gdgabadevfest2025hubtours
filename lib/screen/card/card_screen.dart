import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/card_provider/card_model.dart';
import 'package:maxplug/controller/card_provider/virtual_card_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/controller/transaction_provider/transaction_history_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/card/actionboc.dart';
import 'package:maxplug/screen/card/samplecardpreview.dart';
import 'package:maxplug/screen/card/widgets/action_buttons.dart';
import 'package:maxplug/screen/card/widgets/card_carousel.dart';
import 'package:maxplug/screen/card/widgets/card_indicators.dart';
import 'package:maxplug/screen/card/widgets/currency_toggle.dart';
import 'package:maxplug/screen/card/widgets/transactions_list.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';

class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  String selectedCurrency = 'NGN';
  int? expandedCardIndex;
  int currentCardIndex = 0;
  String currentCardBalance = '0.00';
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(virtualCardProvider);
    });
  }

  List<VirtualCardModel> get filteredCards {
    final cardState = ref.watch(virtualCardProvider);
    return cardState.whenOrNull(
          data:
              (cards) =>
                  cards
                      .where((card) => card.currency == selectedCurrency)
                      .toList(),
        ) ??
        [];
  }

  void _resetCardView(int page) {
    final cardsLength = filteredCards.length;
    final newIndex =
        cardsLength == 0 ? 0 : (page < cardsLength ? page : cardsLength - 1);
    setState(() {
      currentCardIndex =
          cardsLength == 0 ? 0 : (page < cardsLength ? page : cardsLength - 1);
      expandedCardIndex = null;
    });

    currentCardIndex = newIndex;
    expandedCardIndex = null;

    if (cardsLength > 0 && _pageController.hasClients) {
      _pageController.animateToPage(
        currentCardIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }

    ref.invalidate(transactionHistoryNotifierProvider);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardState = ref.watch(virtualCardProvider);
    final cards = filteredCards;

    Widget mainContent;

    if (cardState.isLoading) {
      mainContent = const Expanded(
        child: Center(child: CircularProgressIndicator(color: primary)),
      );
    } else if (cards.isEmpty) {
      mainContent = Expanded(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 20.h),
              SampleCardPreview(
                currency: selectedCurrency,
                userName: 'Your Name',
              ),
              SizedBox(height: 30.h),
              AppText.body(
                "Unlock Virtual Cards",
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 6.h),
              AppText.body(
                "Complete your KYC to create and manage virtual USD and NGN cards.",
                color: Colors.grey.shade700,
                centered: true,
                fontSize: 14.sp,
              ),
              SizedBox(height: 20.h),
              ActionBox(
                title: "Create Naira Card",
                subtitle: "Generate secure virtual NGN cards instantly",
                icon: Icons.credit_card,
                onTap: () => ref.read(routerProvider).pushNamed(createcard),
              ),
              SizedBox(height: 12.h),
              ActionBox(
                title: "Create Dollar Card",
                subtitle: "Generate virtual USD cards for online payments",
                icon: Icons.account_balance_wallet,
                onTap: () => ref.read(routerProvider).pushNamed(createcard),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      );
    } else {
      if (cards.isEmpty) {
        mainContent = const Expanded(child: SizedBox.shrink());
      } else {
        currentCardIndex = currentCardIndex.clamp(0, cards.length - 1);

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
                    "type": card.brand ?? '',
                  },
                )
                .toList();

        mainContent = Expanded(
          child: Column(
            children: [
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
                  ref.invalidate(transactionHistoryNotifierProvider);
                },
                onCardTapped: (index) {
                  setState(() {
                    expandedCardIndex =
                        expandedCardIndex == index ? null : index;
                  });
                },
              ),

              if (cards.length > 1)
                CardIndicators(
                  cardCount: cards.length,
                  currentIndex: currentCardIndex,
                ),

              if (cards.isNotEmpty) CardBalance(card: cards[currentCardIndex]),

              SizedBox(height: 10.h),

              ActionButtons(
                selectedCurrency: selectedCurrency,
                showCardDetails: expandedCardIndex != null,
                onViewTapped: () {
                  setState(() {
                    expandedCardIndex =
                        expandedCardIndex != null ? null : currentCardIndex;
                  });
                },
                cardId: cards[currentCardIndex].cardID.toString(),
                // isFrozen:
                //     cards[currentCardIndex].status?.toLowerCase() == 'frozen',
                currentBalance: currentCardBalance,
              ),

              SizedBox(height: 10.h),

              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final transactionsState = ref.watch(
                      transactionHistoryNotifierProvider,
                    );

                    return transactionsState.when(
                      loading:
                          () => const Center(
                            child: CircularProgressIndicator(color: primary),
                          ),
                      error:
                          (err, stack) => Center(
                            child: AppText.body(
                              "Error loading transactions",
                              color: Colors.red,
                            ),
                          ),
                      data: (history) {
                        final List<Transaction> tx = history.data;

                        if (tx.isEmpty) {
                          return Center(
                            child: AppText.body(
                              "No transactions found",
                              color: Colors.grey.shade600,
                            ),
                          );
                        }

                        return TransactionsList(transactions: tx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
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
                            _resetCardView(0);
                          });

                          // Print after state update when cards list is updated
                          if (cards.isNotEmpty) {
                            print('cards[currentCardIndex].balance.toString()');
                            print(cards[currentCardIndex].balance.toString());
                          }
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
                          child: const Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  mainContent,
                ],
              ),
            ),
            const NotificationTab(),
          ],
        ),
      ),
    );
  }
}

class CardBalance extends StatelessWidget {
  final VirtualCardModel card;

  const CardBalance({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    String currencySymbol = card.currency == 'USD' ? '\$' : '₦';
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
          '$currencySymbol$balanceDisplay',
          color: Colors.black,
          fontSize: 28.sp,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }
}
