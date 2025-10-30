// data_selection_components.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

// Models for data services
class NetworkProvider {
  final String name;
  final String logo;
  final Color primaryColor;
  final List<DataType> dataTypes;

  const NetworkProvider({
    required this.name,
    required this.logo,
    required this.primaryColor,
    required this.dataTypes,
  });
}

class DataType {
  final String name;
  final String description;
  final IconData icon;
  final List<DataPlan> plans;

  const DataType({
    required this.name,
    required this.description,
    required this.icon,
    required this.plans,
  });
}

class DataPlan {
  final int id;
  final String size;
  final String validity;
  final double price;
  final String description;
  final bool isPopular;

  const DataPlan({
    required this.id,
    required this.size,
    required this.validity,
    required this.price,
    required this.description,
    this.isPopular = false,
  });

  String get displayName => "$size ($validity)";
  String get priceText => "₦${price.toStringAsFixed(0)}";
}

// Data Selection Bottom Sheet with 10ms animation
class DataSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool showSearch;
  final String searchHint;
  final bool Function(T item, String query)? searchFilter;

  const DataSelectionSheet({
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
          (context) => DataSelectionSheet<T>(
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
  State<DataSelectionSheet<T>> createState() => _DataSelectionSheetState<T>();
}

class _DataSelectionSheetState<T> extends State<DataSelectionSheet<T>> {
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

// Network Data
class NetworkData {
  static final List<NetworkProvider> networks = [
    NetworkProvider(
      name: "MTN",
      logo: mtnLogo,
      primaryColor: Color(0xFFFFCC00),
      dataTypes: [
        DataType(
          name: "SME",
          description: "30-day validity, no rollover",
          icon: Icons.business,
          plans: [
            DataPlan(
              id: 93,
              size: "500MB",
              validity: "7 days",
              price: 495,
              description: "Data Plan",
            ),
            DataPlan(
              id: 115,
              size: "500MB",
              validity: "7 days",
              price: 102.5,
              description: "cerdieque",
            ),
            DataPlan(
              id: 124,
              size: "500MB",
              validity: "30 days",
              price: 550,
              description: "Data Plan",
            ),
            DataPlan(
              id: 88,
              size: "1GB",
              validity: "30 days",
              price: 640,
              description: "Data Plan",
            ),
            DataPlan(
              id: 116,
              size: "1GB",
              validity: "7 days",
              price: 205,
              description: "cerdieque",
            ),
            DataPlan(
              id: 125,
              size: "1GB",
              validity: "30 days",
              price: 1100,
              description: "Data Plan",
            ),
            DataPlan(
              id: 94,
              size: "1.5GB",
              validity: "7 days",
              price: 995,
              description: "Data Plan",
            ),
            DataPlan(
              id: 89,
              size: "2GB",
              validity: "30 days",
              price: 1488,
              description: "Data Plan",
            ),
            DataPlan(
              id: 117,
              size: "2GB",
              validity: "7 days",
              price: 410,
              description: "cerdieque",
            ),
            DataPlan(
              id: 126,
              size: "2GB",
              validity: "30 days",
              price: 2200,
              description: "Data Plan",
            ),
            DataPlan(
              id: 90,
              size: "3GB",
              validity: "30 days",
              price: 2235,
              description: "Data Plan",
            ),
            DataPlan(
              id: 118,
              size: "3GB",
              validity: "7 days",
              price: 615,
              description: "cerdieque",
            ),
            DataPlan(
              id: 127,
              size: "3GB",
              validity: "30 days",
              price: 3300,
              description: "Data Plan",
            ),
            DataPlan(
              id: 96,
              size: "3.5GB",
              validity: "30 days",
              price: 2482,
              description: "Data Plan",
            ),
            DataPlan(
              id: 91,
              size: "5GB",
              validity: "30 days",
              price: 3725,
              description: "Data Plan",
            ),
            DataPlan(
              id: 119,
              size: "5GB",
              validity: "7 days",
              price: 1025,
              description: "cerdieque",
            ),
            DataPlan(
              id: 128,
              size: "5GB",
              validity: "30 days",
              price: 5500,
              description: "Data Plan",
            ),
            DataPlan(
              id: 95,
              size: "6GB",
              validity: "7 days",
              price: 2522,
              description: "Data Plan",
            ),
            DataPlan(
              id: 120,
              size: "6GB",
              validity: "7 days",
              price: 1230,
              description: "cerdieque",
            ),
            DataPlan(
              id: 121,
              size: "7GB",
              validity: "7 days",
              price: 1435,
              description: "cerdieque",
            ),
            DataPlan(
              id: 122,
              size: "8GB",
              validity: "7 days",
              price: 1640,
              description: "cerdieque",
            ),
            DataPlan(
              id: 92,
              size: "10GB",
              validity: "30 days",
              price: 4750000200,
              description: "Data Plan",
            ),
            DataPlan(
              id: 123,
              size: "10GB",
              validity: "7 days",
              price: 2050,
              description: "cerdieque",
            ),
            DataPlan(
              id: 129,
              size: "10GB",
              validity: "30 days",
              price: 11000,
              description: "Data Plan",
            ),
            DataPlan(
              id: 104,
              size: "20GB",
              validity: "500 days",
              price: 5000001,
              description: "Unlimited access",
            ),
            DataPlan(
              id: 130,
              size: "20GB",
              validity: "30 days",
              price: 22000,
              description: "Data Plan",
            ),
          ],
        ),
        DataType(
          name: "Share",
          description: "30-day validity, shareable",
          icon: Icons.share,
          plans: [
            DataPlan(
              id: 97,
              size: "1.5GB",
              validity: "90 days",
              price: 107.5,
              description: "Data Plan",
            ),
            DataPlan(
              id: 98,
              size: "2.5GB",
              validity: "90 days",
              price: 107.5,
              description: "Data Plan",
            ),
          ],
        ),
      ],
    ),
    NetworkProvider(
      name: "Airtel",
      logo: airtelLogo,
      primaryColor: Color(0xFFED1C24),
      dataTypes: [
        DataType(
          name: "Corporate Gifting (CG)",
          description: "30-day validity",
          icon: Icons.business,
          plans: [
            DataPlan(
              id: 110,
              size: "500MB",
              validity: "30 days",
              price: 442.5,
              description: "Basic plan",
            ),
            DataPlan(
              id: 111,
              size: "1GB",
              validity: "30 days",
              price: 885,
              description: "Standard plan",
              isPopular: true,
            ),
            DataPlan(
              id: 112,
              size: "2GB",
              validity: "30 days",
              price: 1770,
              description: "Premium plan",
            ),
            DataPlan(
              id: 113,
              size: "5GB",
              validity: "30 days",
              price: 4425,
              description: "Ultimate plan",
            ),
            DataPlan(
              id: 114,
              size: "10GB",
              validity: "30 days",
              price: 8850,
              description: "Ultimate plan",
            ),
          ],
        ),
        // DataType(
        //   name: "Direct Data",
        //   description: "Direct to phone, instant",
        //   icon: Icons.phone_android,
        //   plans: [
        //     DataPlan(
        //       size: "750MB",
        //       validity: "14 days",
        //       price: 500,
        //       description: "2-week plan",
        //     ),
        //     DataPlan(
        //       size: "1.5GB",
        //       validity: "30 days",
        //       price: 1000,
        //       description: "Monthly plan",
        //     ),
        //     DataPlan(
        //       size: "3GB",
        //       validity: "30 days",
        //       price: 1500,
        //       description: "Heavy user plan",
        //     ),
        //   ],
        // ),
      ],
    ),
    NetworkProvider(
      name: "Glo",
      logo: gloLogo,
      primaryColor: Color(0xFF00A651),
      dataTypes: [
        DataType(
          name: "Corporate Gifting (CG)",
          description: "30-day validity",
          icon: Icons.business,
          plans: [
            DataPlan(
              id: 1,
              size: "200MB",
              validity: "30 days",
              price: 95,
              description: "Starter pack",
            ),
            DataPlan(
              id: 2,
              size: "500MB",
              validity: "30 days",
              price: 190,
              description: "Light user",
            ),
            DataPlan(
              id: 3,
              size: "1GB",
              validity: "30 days",
              price: 340,
              description: "Regular user",
              isPopular: true,
            ),
            DataPlan(
              id: 4,
              size: "3GB",
              validity: "30 days",
              price: 1020,
              description: "Power user",
            ),
            DataPlan(
              id: 5,
              size: "5GB",
              validity: "30 days",
              price: 1700,
              description: "Super user",
            ),
          ],
        ),
      ],
    ),
    NetworkProvider(
      name: "9Mobile",
      logo: etisalatLogo,
      primaryColor: Color(0xFF00923F),
      dataTypes: [
        DataType(
          name: "Corporate Gifting (CG)",
          description: "30-day validity",
          icon: Icons.business,
          plans: [
            DataPlan(
              id: 1,
              size: "500MB",
              validity: "30 days",
              price: 210,
              description: "Basic plan",
            ),
            DataPlan(
              id: 2,
              size: "1GB",
              validity: "30 days",
              price: 380,
              description: "Standard plan",
            ),
            DataPlan(
              id: 3,
              size: "2GB",
              validity: "30 days",
              price: 760,
              description: "Premium plan",
              isPopular: true,
            ),
            DataPlan(
              id: 4,
              size: "5GB",
              validity: "30 days",
              price: 1900,
              description: "Ultimate plan",
            ),
          ],
        ),
      ],
    ),
  ];
}

// Data Type Selection Helper
class DataTypeSelection {
  static Future<DataType?> show({
    required BuildContext context,
    required List<DataType> dataTypes,
    DataType? selectedType,
    required Color networkColor,
  }) {
    return DataSelectionSheet.show<DataType>(
      context: context,
      title: "Select Data Type",
      items: dataTypes,
      selectedItem: selectedType,
      showSearch: false,
      itemBuilder:
          (dataType, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10), // 10ms animation
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? networkColor.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? networkColor.withOpacity(0.3)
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
                    color: networkColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(dataType.icon, color: networkColor, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        dataType.name,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? networkColor : black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        dataType.description,
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        "${dataType.plans.length} plans available",
                        fontSize: 11.sp,
                        color: networkColor.withOpacity(0.7),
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
                      color: networkColor,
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
class DataSelectionButton extends StatelessWidget {
  final String? selectedValue;
  final VoidCallback onTap;
  final String placeholder;
  final String? label;
  final bool isEnabled;

  const DataSelectionButton({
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
