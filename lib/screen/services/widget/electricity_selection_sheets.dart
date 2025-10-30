// electricity_selection_components.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

// Models for electricity services
class ElectricityProvider {
  final int id;
  final String name;
  final String planId;
  final String code;
  final IconData icon;
  final Color color;

  const ElectricityProvider({
    required this.id,
    required this.name,
    required this.planId,
    required this.code,
    required this.icon,
    required this.color,
  });
}

class ServiceType {
  final String name;
  final String description;
  final IconData icon;

  const ServiceType({
    required this.name,
    required this.description,
    required this.icon,
  });
}

// Generic Selection Bottom Sheet (reusable)
class ElectricitySelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool showSearch;
  final String searchHint;

  const ElectricitySelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.onItemSelected,
    required this.itemBuilder,
    this.selectedItem,
    this.showSearch = true,
    this.searchHint = "Search...",
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required Widget Function(T item, bool isSelected) itemBuilder,
    T? selectedItem,
    bool showSearch = true,
    String searchHint = "Search...",
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => ElectricitySelectionSheet<T>(
            title: title,
            items: items,
            selectedItem: selectedItem,
            onItemSelected: (item) => Navigator.pop(context, item),
            itemBuilder: itemBuilder,
            showSearch: showSearch,
            searchHint: searchHint,
          ),
    );
  }

  @override
  State<ElectricitySelectionSheet<T>> createState() =>
      _ElectricitySelectionSheetState<T>();
}

class _ElectricitySelectionSheetState<T>
    extends State<ElectricitySelectionSheet<T>> {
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
      } else {
        filteredItems =
            widget.items.where((item) {
              if (item is ElectricityProvider) {
                return (item as ElectricityProvider).name
                    .toLowerCase()
                    .contains(query);
              } else if (item is ServiceType) {
                return (item as ServiceType).name.toLowerCase().contains(query);
              }
              return true;
            }).toList();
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
                        style: GoogleFonts.inter(color: black),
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

// Electricity Provider Selection
class ElectricityProviderSelection {
  static const List<ElectricityProvider> providers = [
    ElectricityProvider(
      id: 3,
      name: "Kano Electric",
      code: "KEDCO",
      planId: "kano-electric",
      icon: Icons.electrical_services,
      color: Colors.red,
    ),
    ElectricityProvider(
      id: 3,
      name: "Ibadan Electric",
      code: "IBEDC",
      planId: "ibadan-electric",
      icon: Icons.electrical_services,
      color: Colors.yellow,
    ),
    ElectricityProvider(
      id: 6,
      name: "Enugu Electric",
      code: "ENUGU",
      planId: "enugu-electric",
      icon: Icons.electrical_services,
      color: Colors.grey,
    ),
    ElectricityProvider(
      id: 6,
      name: "Benin Electric",
      code: "BENIN",
      planId: "benin-electric",
      icon: Icons.electrical_services,
      color: Colors.indigo,
    ),
    ElectricityProvider(
      id: 11,
      planId: "yola-electric",
      name: "Ikeja Electric (IKEDC)",
      code: "IKEDC",
      icon: Icons.electrical_services,
      color: Colors.blue,
    ),
    ElectricityProvider(
      id: 14,
      planId: "aba-electric",
      name: "Aba Electric",
      code: "ABA",
      icon: Icons.electrical_services,
      color: Colors.green,
    ),
    ElectricityProvider(
      id: 8,
      planId: "abuja-electric",
      name: "Abuja Electricity (AEDC)",
      code: "AEDC",
      icon: Icons.electrical_services,
      color: Colors.orange,
    ),
    ElectricityProvider(
      id: 4,
      planId: "portharcourt-electric",
      name: "Port Harcourt Electric (PHED)",
      code: "PHED",
      icon: Icons.electrical_services,
      color: Colors.purple,
    ),
    ElectricityProvider(
      id: 9,
      planId: "enugu-electric",
      name: "Enugu Electricity (EEDC)",
      code: "EEDC",
      icon: Icons.electrical_services,
      color: Colors.red,
    ),
    ElectricityProvider(
      id: 7,
      planId: "kaduna-electric",
      name: "Kaduna Electric (KEDC)",
      code: "KEDC",
      icon: Icons.electrical_services,
      color: Colors.teal,
    ),
    ElectricityProvider(
      id: 5,
      planId: "jos-electric",
      name: "Jos Electricity (JED)",
      code: "JED",
      icon: Icons.electrical_services,
      color: Colors.indigo,
    ),
  ];

  static Future<ElectricityProvider?> show({
    required BuildContext context,
    ElectricityProvider? selectedProvider,
  }) {
    return ElectricitySelectionSheet.show<ElectricityProvider>(
      context: context,
      title: "Select Service Provider",
      items: providers,
      selectedItem: selectedProvider,
      searchHint: "Search electricity providers...",
      itemBuilder:
          (provider, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10),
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
                    color: provider.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(provider.icon, color: provider.color, size: 20),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        provider.name,
                        fontSize: 15.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? primary : black,
                      ),
                      AppText.body(
                        "Code: ${provider.code}",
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

// Service Type Selection
class ServiceTypeSelection {
  static const List<ServiceType> serviceTypes = [
    ServiceType(
      name: "Prepaid",
      description: "Pay before you use electricity",
      icon: Icons.credit_card,
    ),
    ServiceType(
      name: "Postpaid",
      description: "Pay after electricity consumption",
      icon: Icons.receipt_long,
    ),
  ];

  static Future<ServiceType?> show({
    required BuildContext context,
    ServiceType? selectedType,
  }) {
    return ElectricitySelectionSheet.show<ServiceType>(
      context: context,
      title: "Select Service Type",
      items: serviceTypes,
      selectedItem: selectedType,
      showSearch: false,
      itemBuilder:
          (serviceType, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10),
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(serviceType.icon, color: secondary, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        serviceType.name,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? primary : black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        serviceType.description,
                        fontSize: 13.sp,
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

// Custom Selection Button
class ElectricitySelectionButton extends StatelessWidget {
  final String? selectedValue;
  final VoidCallback onTap;
  final String placeholder;
  final String? label;
  final bool isEnabled;

  const ElectricitySelectionButton({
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
