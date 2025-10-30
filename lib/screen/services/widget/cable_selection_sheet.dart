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
  final String id;
  final String name;
  final String description;
  final double price;
  final String validity;
  final List<String> features;
  final bool isPopular;

  const CableTvPackage({
    required this.id,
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
          id: "9",
          name: "DStv Padi N4,400",
          description: "Starter package with local content",
          price: 4400,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "10",
          name: "DStv Yanga N6,000",
          description: "Family entertainment package",
          price: 6000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "11",
          name: "Dstv Confam N11,000",
          description: "Enhanced entertainment package",
          price: 11000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "12",
          name: "DStv  Compact N19,000",
          description: "Complete entertainment package",
          price: 19000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "13",
          name: "DStv Premium N44,500",
          description: "Ultimate entertainment experience",
          price: 44500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "14",
          name: "DStv Compact Plus N30,000",
          description: "Premium entertainment package",
          price: 30000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "15",
          name: "DStv Premium-French N69,000",
          description: "Premium entertainment package with French channels",
          price: 69000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "16",
          name: "DStv Premium-Asia N50,500",
          description: "Premium entertainment package with Asian channels",
          price: 50500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "17",
          name: "DStv Confam + ExtraView N17,000",
          description: "Enhanced entertainment package with ExtraView",
          price: 17000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "18",
          name: "DStv Yanga + ExtraView N12,000",
          description: "Family entertainment package with ExtraView",
          price: 12000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "19",
          name: "DStv Padi + ExtraView N10,400",
          description: "Starter package with local content and ExtraView",
          price: 10400,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "20",
          name: "DStv Compact + Extra View N25,000",
          description: "Complete entertainment package with ExtraView",
          price: 25000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "21",
          name: "DStv Compact + French Touch N26,000",
          description:
              "Complete entertainment package with French Touch add-on",
          price: 26000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "22",
          name: "DStv Premium + Extra View N50,500",
          description: "Ultimate entertainment package with ExtraView",
          price: 50500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "23",
          name: "DStv Compact + French Touch + ExtraView N32,000",
          description:
              "Complete entertainment package with French Touch and ExtraView",
          price: 32000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "24",
          name: "DStv Compact Plus + French Plus N54,500",
          description: "Premium entertainment with French Plus add-on",
          price: 54500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "25",
          name: "DStv Compact Plus + French Touch N37,000",
          description: "Premium entertainment with French Touch add-on",
          price: 37000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "26",
          name: "DStv Compact Plus + Extra View N36,000",
          description: "Premium entertainment with ExtraView",
          price: 36000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "27",
          name: "DStv Compact Plus + FrenchPlus + Extra View N60,500",
          description: "Premium entertainment with French Plus and ExtraView",
          price: 60500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "28",
          name: "DStv Compact + French Plus N43,500",
          description: "Complete entertainment with French Plus add-on",
          price: 43500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "29",
          name: "DStv Premium + French + Extra View N75,000",
          description: "Ultimate entertainment with French and ExtraView",
          price: 75000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "30",
          name: "DStv French Plus Add-on N24,500",
          description: "French Plus add-on package",
          price: 24500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "31",
          name: "DStv Great Wall Standalone Bouquet N3,800",
          description: "Great Wall standalone package",
          price: 3800,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "32",
          name: "DStv French Touch Add-on N7,000",
          description: "French Touch add-on package",
          price: 7000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "33",
          name: "ExtraView Access N6,000",
          description: "ExtraView access package",
          price: 6000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "34",
          name: "DStv Yanga + Showmax N7,750",
          description: "Family entertainment with Showmax",
          price: 7750,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "35",
          name: "DStv Great Wall Standalone Bouquet + Showmax N7,300",
          description: "Great Wall standalone package with Showmax",
          price: 7300,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "36",
          name: "DStv Compact Plus + Showmax N31,750",
          description: "Premium entertainment with Showmax",
          price: 31750,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "37",
          name: "Dstv Confam + Showmax N12,750",
          description: "Enhanced entertainment with Showmax",
          price: 12750,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "38",
          name: "DStv  Compact + Showmax N20,750",
          description: "Complete entertainment with Showmax",
          price: 20750,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "39",
          name: "DStv Padi + Showmax N7,900",
          description: "Starter package with local content and Showmax",
          price: 7900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "40",
          name: "DStv Asia + Showmax N18,400",
          description: "Asian entertainment with Showmax",
          price: 18400,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "41",
          name: "DStv Premium + French + Showmax N69,000",
          description: "Ultimate entertainment with French and Showmax",
          price: 69000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "42",
          name: "DStv Premium + Showmax N44,500",
          description: "Ultimate entertainment with Showmax",
          price: 44500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "43",
          name: "DStv Indian N14,900",
          description: "Indian entertainment package",
          price: 14900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "44",
          name: "DStv Premium East Africa and Indian N16530",
          description: "Premium package with East African and Indian channels",
          price: 16530,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "45",
          name: "DStv FTA Plus N1,600",
          description: "FTA Plus package",
          price: 1600,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "46",
          name: "DStv PREMIUM HD N39,000",
          description: "Premium HD package",
          price: 39000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "47",
          name: "DStv Access N2000",
          description: "DStv Access package",
          price: 2000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "48",
          name: "DStv Family",
          description: "DStv Family package",
          price: 4000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "49",
          name: "DStv India Add-on N14,900",
          description: "Indian Add-on package",
          price: 14900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "50",
          name: "DSTV MOBILE N790",
          description: "DStv Mobile package",
          price: 790,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "51",
          name: "DStv Movie Bundle Add-on N3500",
          description: "Movie bundle add-on package",
          price: 3500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "52",
          name: "DStv PVR Access Service N4000",
          description: "PVR access service package",
          price: 4000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "53",
          name: "DStv Premium W/Afr + Showmax N50,500",
          description: "Premium W/Afr with Showmax",
          price: 50500,
          validity: "1 month",
          features: [],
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
          id: "1",
          name: "GOtv Max N8,500",
          description:
              "Wide range of sports, movies, series and local content.",
          price: 8500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "2",
          name: "GOtv Jolli N5,800",
          description:
              "Affordable entertainment with flexible payment options.",
          price: 5800,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "3",
          name: "GOtv Jinja N3,900",
          description: "Sports and great TV 24/7 on crystal clear channels.",
          price: 3900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "4",
          name: "GOtv Smallie - monthly N1900",
          description: "Lite on price, big on quality with local favorites.",
          price: 1900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "5",
          name: "GOtv Smallie - quarterly N5,100",
          description:
              "Lite on price, big on quality with local favorites (quarterly).",
          price: 5100,
          validity: "3 months",
          features: [],
        ),
        CableTvPackage(
          id: "6",
          name: "GOtv Smallie - yearly N15,000",
          description:
              "Lite on price, big on quality with local favorites (yearly).",
          price: 15000,
          validity: "12 months",
          features: [],
        ),
        CableTvPackage(
          id: "7",
          name: "GOtv Supa - monthly N11,400",
          description:
              "Supa-loaded with premium local shows, kids, sports, and more.",
          price: 11400,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "8",
          name: "GOtv Supa Plus - monthly N16,800",
          description:
              "Full house of entertainment including the dedicated PL channel.",
          price: 16800,
          validity: "1 month",
          features: [],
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
          id: "54",
          name: "Nova (Dish)",
          description: "StarTimes Nova package for dish.",
          price: 1900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "55",
          name: "Basic (Antenna)",
          description: "StarTimes Basic package for antenna.",
          price: 3700,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "56",
          name: "Basic (Dish)",
          description: "StarTimes Basic package for dish.",
          price: 4700,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "57",
          name: "Classic (Antenna)",
          description: "StarTimes Classic package for antenna.",
          price: 5500,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "58",
          name: "Super (Dish)",
          description: "StarTimes Super package for dish.",
          price: 9000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "59",
          name: "Nova (Antenna)",
          description: "StarTimes Nova package for antenna.",
          price: 600,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "60",
          name: "Basic (Antenna)",
          description: "StarTimes Basic package for antenna.",
          price: 1250,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "61",
          name: "Basic (Dish)",
          description: "StarTimes Basic package for dish.",
          price: 1550,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "62",
          name: "Classic (Antenna)",
          description: "StarTimes Classic package for antenna.",
          price: 1900,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "63",
          name: "Super (Dish)",
          description: "StarTimes Super package for dish.",
          price: 3000,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "64",
          name: "Chinese (Dish)",
          description: "StarTimes Chinese package for dish.",
          price: 19000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "65",
          name: "Nova (Antenna)",
          description: "StarTimes Nova package for antenna.",
          price: 1900,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "66",
          name: "Classic (Dish)",
          description: "StarTimes Classic package for dish.",
          price: 2300,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "67",
          name: "Classic (Dish)",
          description: "StarTimes Classic package for dish.",
          price: 6800,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "68",
          name: "Nova (Dish)",
          description: "StarTimes Nova package for dish.",
          price: 650,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "69",
          name: "Super (Antenna)",
          description: "StarTimes Super package for antenna.",
          price: 3000,
          validity: "1 week",
          features: [],
        ),
        CableTvPackage(
          id: "70",
          name: "Super (Antenna)",
          description: "StarTimes Super package for antenna.",
          price: 8800,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "71",
          name: "Global (Dish)",
          description: "StarTimes Global package for dish.",
          price: 19000,
          validity: "1 month",
          features: [],
        ),
        CableTvPackage(
          id: "72",
          name: "Global (Dish)",
          description: "StarTimes Global package for dish.",
          price: 6500,
          validity: "1 week",
          features: [],
        ),
      ],
    ),
    CableTvProvider(
      name: "SHOWMAX",
      description: "",
      icon: Icons.tv_off_outlined,
      color: Color(0xFF228B22),
      packages: [],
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
