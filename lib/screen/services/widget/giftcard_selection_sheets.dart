// gift_card_components.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

// Models for gift card services
class CountryModel {
  final String name;
  final String code;
  final String flag;
  final String currency;
  final double exchangeRate; // Rate to Naira

  const CountryModel({
    required this.name,
    required this.code,
    required this.flag,
    required this.currency,
    required this.exchangeRate,
  });
}

class GiftCardType {
  final String name;
  final List<String> country;
  final String description;
  final IconData icon;
  final Color color;
  final List<int> denominations;

  const GiftCardType({
    required this.name,
    required this.country,
    required this.description,
    required this.icon,
    required this.color,
    required this.denominations,
  });
}

// Generic Selection Bottom Sheet
class GiftCardSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool showSearch;
  final String searchHint;
  final bool Function(T item, String query)? searchFilter;

  const GiftCardSelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.onItemSelected,
    required this.itemBuilder,
    this.selectedItem,
    this.showSearch = true,
    this.searchHint = "Search...",
    this.searchFilter,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required Widget Function(T item, bool isSelected) itemBuilder,
    T? selectedItem,
    bool showSearch = true,
    String searchHint = "Search...",
    bool Function(T item, String query)? searchFilter,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => GiftCardSelectionSheet<T>(
            title: title,
            items: items,
            selectedItem: selectedItem,
            onItemSelected: (item) => Navigator.pop(context, item),
            itemBuilder: itemBuilder,
            showSearch: showSearch,
            searchHint: searchHint,
            searchFilter: searchFilter,
          ),
    );
  }

  @override
  State<GiftCardSelectionSheet<T>> createState() =>
      _GiftCardSelectionSheetState<T>();
}

class _GiftCardSelectionSheetState<T> extends State<GiftCardSelectionSheet<T>> {
  final TextEditingController _searchController = TextEditingController();
  List<T> filteredItems = [];

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterItems);
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredItems = widget.items;
      } else if (widget.searchFilter != null) {
        filteredItems =
            widget.items
                .where((item) => widget.searchFilter!(item, query))
                .toList();
      } else {
        filteredItems = widget.items;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder:
          (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Drag handle
                Container(
                  margin: EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        widget.title,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search bar
                if (widget.showSearch)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: widget.searchHint,
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14.sp,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey.shade500,
                            size: 20,
                          ),
                          suffixIcon:
                              _searchController.text.isNotEmpty
                                  ? GestureDetector(
                                    onTap: () => _searchController.clear(),
                                    child: Icon(
                                      Icons.clear,
                                      color: Colors.grey.shade500,
                                      size: 20,
                                    ),
                                  )
                                  : null,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Items list
                Expanded(
                  child:
                      filteredItems.isEmpty
                          ? _buildEmptyState()
                          : ListView.separated(
                            controller: scrollController,
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            itemCount: filteredItems.length,
                            separatorBuilder:
                                (context, index) => SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final isSelected = widget.selectedItem == item;

                              return GestureDetector(
                                onTap: () => widget.onItemSelected(item),
                                child: widget.itemBuilder(item, isSelected),
                              );
                            },
                          ),
                ),

                // Bottom padding
                SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
              ],
            ),
          ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
          SizedBox(height: 16),
          AppText.body(
            "No results found",
            fontSize: 16.sp,
            color: Colors.grey.shade600,
          ),
          SizedBox(height: 8),
          AppText.body(
            "Try adjusting your search",
            fontSize: 14.sp,
            color: Colors.grey.shade500,
          ),
        ],
      ),
    );
  }
}

// Country Selection Helper
class CountrySelection {
  static const List<CountryModel> countries = [
    CountryModel(
      name: "United States",
      code: "US",
      flag: "🇺🇸",
      currency: "USD",
      exchangeRate: 1635.0, // 1 USD = 1635 NGN (example rate)
    ),
    CountryModel(
      name: "United Kingdom",
      code: "UK",
      flag: "🇬🇧",
      currency: "GBP",
      exchangeRate: 2015.0, // 1 GBP = 2015 NGN
    ),
    CountryModel(
      name: "Canada",
      code: "CA",
      flag: "🇨🇦",
      currency: "CAD",
      exchangeRate: 1205.0, // 1 CAD = 1205 NGN
    ),
    CountryModel(
      name: "Australia",
      code: "AU",
      flag: "🇦🇺",
      currency: "AUD",
      exchangeRate: 1085.0, // 1 AUD = 1085 NGN
    ),
    CountryModel(
      name: "Germany",
      code: "DE",
      flag: "🇩🇪",
      currency: "EUR",
      exchangeRate: 1785.0, // 1 EUR = 1785 NGN
    ),
  ];

  static Future<CountryModel?> show({
    required BuildContext context,
    CountryModel? selectedCountry,
  }) {
    return GiftCardSelectionSheet.show<CountryModel>(
      context: context,
      title: "Select Country",
      items: countries,
      selectedItem: selectedCountry,
      searchHint: "Search countries...",
      searchFilter:
          (country, query) =>
              country.name.toLowerCase().contains(query) ||
              country.code.toLowerCase().contains(query) ||
              country.currency.toLowerCase().contains(query),
      itemBuilder:
          (country, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? secondary.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? secondary.withOpacity(0.3)
                        : Colors.grey.shade200,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(country.flag, style: TextStyle(fontSize: 20)),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        country.name,
                        fontSize: 15.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? primary : black,
                      ),
                      AppText.body(
                        "${country.currency} • ₦${country.exchangeRate.toStringAsFixed(0)}",
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
                if (isSelected) Icon(Icons.check, color: secondary, size: 16),
              ],
            ),
          ),
    );
  }
}

// Gift Card Type Selection Helper
class GiftCardTypeSelection {
  static const List<GiftCardType> giftCardTypes = [
    // GiftCardType(
    //   name: "Amazon",
    //   description: "Shop millions of items worldwide",
    //   icon: Icons.shopping_cart,
    //   color: Colors.orange,
    //   denominations: [10, 15, 20, 25, 30, 50, 100],
    // ),
    GiftCardType(
      name: "Amazon",
      description: "Physical & e-code",
      icon: Icons.card_giftcard,
      color: Colors.orange,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA", "UK"],
    ),
    GiftCardType(
      name: "iTunes / Apple",
      description: "E-code, must be unused",
      icon: Icons.card_giftcard,
      color: Colors.black,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA", "UK"],
    ),
    GiftCardType(
      name: "Google Play",
      description: "E-code preferred",
      icon: Icons.card_giftcard,
      color: Colors.green,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Steam Wallet",
      description: "Code must be visible & unused",
      icon: Icons.card_giftcard,
      color: Colors.blueGrey,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Xbox Live",
      description: "USA cards only",
      icon: Icons.card_giftcard,
      color: Colors.green,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "PlayStation (PSN)",
      description: "Clear image of code",
      icon: Icons.card_giftcard,
      color: Colors.blue,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Sephora",
      description: "Physical/e-code",
      icon: Icons.card_giftcard,
      color: Colors.red,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Nordstrom",
      description: "Must be physical with receipt if possible",
      icon: Icons.card_giftcard,
      color: Colors.grey,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Nike",
      description: "High rates, physical or e-code",
      icon: Icons.card_giftcard,
      color: Colors.black,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "eBay",
      description: "Must be checked for balance",
      icon: Icons.card_giftcard,
      color: Colors.blue,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Walmart",
      description: "Must be USA issued",
      icon: Icons.card_giftcard,
      color: Colors.blue,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Target",
      description: "Physical or e-code",
      icon: Icons.card_giftcard,
      color: Colors.red,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Razer Gold",
      description: "Only unused codes",
      icon: Icons.card_giftcard,
      color: Colors.green,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["Global"],
    ),
    GiftCardType(
      name: "Vanilla Visa",
      description: "Require front/back photo + receipt",
      icon: Icons.card_giftcard,
      color: Colors.blue,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
    GiftCardType(
      name: "Apple Store (not iTunes)",
      description: "Must be different from iTunes cards",
      icon: Icons.card_giftcard,
      color: Colors.grey,
      denominations: [10, 15, 25, 50, 100, 200, 500],
      country: ["USA"],
    ),
  ];

  static Future<GiftCardType?> show({
    required BuildContext context,
    GiftCardType? selectedType,
  }) {
    return GiftCardSelectionSheet.show<GiftCardType>(
      context: context,
      title: "Select Gift Card Type",
      items: giftCardTypes,
      selectedItem: selectedType,
      searchHint: "Search gift cards...",
      searchFilter:
          (giftCard, query) =>
              giftCard.name.toLowerCase().contains(query) ||
              giftCard.description.toLowerCase().contains(query),
      itemBuilder:
          (giftCard, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  isSelected ? giftCard.color.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? giftCard.color.withOpacity(0.3)
                        : Colors.grey.shade200,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: giftCard.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(giftCard.icon, color: giftCard.color, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        giftCard.name,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? giftCard.color : black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        giftCard.description,
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check, color: giftCard.color, size: 16),
              ],
            ),
          ),
    );
  }
}

// Custom Selection Button
class GiftCardSelectionButton extends StatelessWidget {
  final String? selectedValue;
  final VoidCallback onTap;
  final String placeholder;
  final String? label;
  final bool isEnabled;

  const GiftCardSelectionButton({
    super.key,
    this.selectedValue,
    required this.onTap,
    required this.placeholder,
    this.label,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          AppText.body(label!, fontSize: 15.sp, fontWeight: FontWeight.w500),
          SizedBox(height: 8),
        ],
        GestureDetector(
          onTap: isEnabled ? onTap : null,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    selectedValue != null ? secondary.withOpacity(.5) : black,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppText.body(
                    selectedValue ?? placeholder,
                    fontSize: 14.sp,
                    color: selectedValue != null ? black : Colors.grey[600]!,
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: black),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
