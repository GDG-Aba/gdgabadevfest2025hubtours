// cable_tv_components.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

// Models for cable TV services
class CableTvProvider {
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final List<CableTvPackage> packages;

  const CableTvProvider({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.packages,
  });
}

class CableTvPackage {
  final String name;
  final String description;
  final double price;
  final String validity;
  final List<String> features;
  final bool isPopular;

  const CableTvPackage({
    required this.name,
    required this.description,
    required this.price,
    required this.validity,
    required this.features,
    this.isPopular = false,
  });

  String get priceText => "₦${price.toStringAsFixed(0)}";
}

// Generic Selection Bottom Sheet with 10ms animation
class CableTvSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool showSearch;
  final String searchHint;
  final bool Function(T item, String query)? searchFilter;

  const CableTvSelectionSheet({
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
          (context) => CableTvSelectionSheet<T>(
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
  State<CableTvSelectionSheet<T>> createState() =>
      _CableTvSelectionSheetState<T>();
}

class _CableTvSelectionSheetState<T> extends State<CableTvSelectionSheet<T>> {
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

// Cable TV Providers Data
class CableTvData {
  static final List<CableTvProvider> providers = [
    CableTvProvider(
      name: "DSTV",
      description: "Premium satellite TV service",
      icon: Icons.satellite_alt,
      color: Color(0xFF00A8E6),
      packages: [
        CableTvPackage(
          name: "DStv Padi",
          description: "Starter package with local content",
          price: 2950,
          validity: "1 month",
          features: ["20+ channels", "Local content", "News channels"],
        ),
        CableTvPackage(
          name: "DStv Yanga",
          description: "Family entertainment package",
          price: 4200,
          validity: "1 month",
          features: [
            "40+ channels",
            "Kids channels",
            "Movies",
            "Sports highlights",
          ],
          isPopular: true,
        ),
        CableTvPackage(
          name: "DStv Confam",
          description: "Enhanced entertainment package",
          price: 7400,
          validity: "1 month",
          features: [
            "60+ channels",
            "Premium movies",
            "Live sports",
            "Documentary",
          ],
        ),
        CableTvPackage(
          name: "DStv Compact",
          description: "Complete entertainment package",
          price: 10500,
          validity: "1 month",
          features: ["90+ channels", "Premium sports", "International content"],
        ),
        CableTvPackage(
          name: "DStv Compact Plus",
          description: "Premium entertainment package",
          price: 16600,
          validity: "1 month",
          features: ["140+ channels", "All sports channels", "Premium movies"],
        ),
        CableTvPackage(
          name: "DStv Premium",
          description: "Ultimate entertainment experience",
          price: 24500,
          validity: "1 month",
          features: ["200+ channels", "All content", "4K channels", "Netflix"],
        ),
      ],
    ),
    CableTvProvider(
      name: "GOTV",
      description: "Affordable digital terrestrial TV",
      icon: Icons.tv,
      color: Color(0xFF228B22),
      packages: [
        CableTvPackage(
          name: "GOtv Smallie",
          description: "Basic package for budget-conscious viewers",
          price: 1100,
          validity: "1 month",
          features: ["25+ channels", "Local content", "News"],
        ),
        CableTvPackage(
          name: "GOtv Jinja",
          description: "Value entertainment package",
          price: 2250,
          validity: "1 month",
          features: ["35+ channels", "Movies", "Kids shows", "Music"],
          isPopular: true,
        ),
        CableTvPackage(
          name: "GOtv Jolli",
          description: "Premium entertainment package",
          price: 3300,
          validity: "1 month",
          features: ["50+ channels", "Live sports", "Movies", "International"],
        ),
        CableTvPackage(
          name: "GOtv Max",
          description: "Ultimate GOtv experience",
          price: 4850,
          validity: "1 month",
          features: ["65+ channels", "Premium sports", "Latest movies"],
        ),
      ],
    ),
    CableTvProvider(
      name: "StarTimes",
      description: "Digital satellite TV service",
      icon: Icons.stars,
      color: Color(0xFFE60012),
      packages: [
        CableTvPackage(
          name: "Nova",
          description: "Entry-level package",
          price: 1200,
          validity: "1 month",
          features: ["30+ channels", "Local content", "News", "Kids"],
        ),
        CableTvPackage(
          name: "Basic",
          description: "Standard entertainment package",
          price: 2000,
          validity: "1 month",
          features: ["40+ channels", "Movies", "Sports highlights", "Music"],
          isPopular: true,
        ),
        CableTvPackage(
          name: "Smart",
          description: "Enhanced viewing experience",
          price: 2800,
          validity: "1 month",
          features: ["50+ channels", "Live sports", "International content"],
        ),
        CableTvPackage(
          name: "Classic",
          description: "Premium entertainment package",
          price: 3800,
          validity: "1 month",
          features: ["70+ channels", "Premium movies", "Full sports coverage"],
        ),
        CableTvPackage(
          name: "Super",
          description: "Ultimate StarTimes experience",
          price: 6200,
          validity: "1 month",
          features: ["90+ channels", "All premium content", "4K channels"],
        ),
      ],
    ),
  ];
}

// Cable TV Provider Selection Helper
class CableTvProviderSelection {
  static Future<CableTvProvider?> show({
    required BuildContext context,
    CableTvProvider? selectedProvider,
  }) {
    return CableTvSelectionSheet.show<CableTvProvider>(
      context: context,
      title: "Select Cable TV Provider",
      items: CableTvData.providers,
      selectedItem: selectedProvider,
      searchHint: "Search providers...",
      searchFilter:
          (provider, query) =>
              provider.name.toLowerCase().contains(query) ||
              provider.description.toLowerCase().contains(query),
      itemBuilder:
          (provider, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10), // 10ms animation
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  isSelected ? provider.color.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? provider.color.withOpacity(0.3)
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
                    color: provider.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(provider.icon, color: provider.color, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        provider.name,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? provider.color : black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        provider.description,
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        "${provider.packages.length} packages available",
                        fontSize: 11.sp,
                        color: provider.color.withOpacity(0.7),
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: provider.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.check, color: Colors.white, size: 16),
                  ),
              ],
            ),
          ),
    );
  }
}

// Custom Selection Button
class CableTvSelectionButton extends StatelessWidget {
  final String? selectedValue;
  final VoidCallback onTap;
  final String placeholder;
  final String? label;
  final bool isEnabled;

  const CableTvSelectionButton({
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
