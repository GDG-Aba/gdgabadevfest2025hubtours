// flight_selection_components.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

// Models for different selection types
class CityModel {
  final String name;
  final String code;
  final IconData icon;
  final String country;

  const CityModel({
    required this.name,
    required this.code,
    required this.icon,
    required this.country,
  });
}

class FlightClassModel {
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const FlightClassModel({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class PassengerModel {
  final String count;
  final String description;
  final IconData icon;

  const PassengerModel({
    required this.count,
    required this.description,
    required this.icon,
  });
}

// Generic Selection Bottom Sheet
class SelectionBottomSheet<T> extends StatefulWidget {
  final String title;
  final String searchHint;
  final List<T> items;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool Function(T item, String query)? searchFilter;
  final bool showSearch;

  const SelectionBottomSheet({
    super.key,
    required this.title,
    required this.items,
    required this.onItemSelected,
    required this.itemBuilder,
    this.selectedItem,
    this.searchHint = "Search...",
    this.searchFilter,
    this.showSearch = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required Widget Function(T item, bool isSelected) itemBuilder,
    T? selectedItem,
    String searchHint = "Search...",
    bool Function(T item, String query)? searchFilter,
    bool showSearch = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => SelectionBottomSheet<T>(
            title: title,
            items: items,
            selectedItem: selectedItem,
            onItemSelected: (item) => Navigator.pop(context, item),
            itemBuilder: itemBuilder,
            searchHint: searchHint,
            searchFilter: searchFilter,
            showSearch: showSearch,
          ),
    );
  }

  @override
  State<SelectionBottomSheet<T>> createState() =>
      _SelectionBottomSheetState<T>();
}

class _SelectionBottomSheetState<T> extends State<SelectionBottomSheet<T>> {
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
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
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
                            fontSize: 14,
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
          Text(
            "No results found",
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          SizedBox(height: 8),
          Text(
            "Try adjusting your search",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

// Custom Selection Button Widget
class SelectionButton extends StatelessWidget {
  final String? selectedValue;
  final VoidCallback onTap;
  final String placeholder;
  final String? label;
  final bool isEnabled;

  const SelectionButton({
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
          AppText.body(label!, fontSize: 14.sp, fontWeight: FontWeight.w500),
          SizedBox(height: 6),
        ],
        GestureDetector(
          onTap: isEnabled ? onTap : null,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    selectedValue != null
                        ? secondary.withOpacity(0.5)
                        : isEnabled
                        ? black
                        : Colors.grey.shade300,
              ),
              borderRadius: BorderRadius.circular(10),
              color: scaffoldBackgroundColor,
            ),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText.body(
                  selectedValue ?? placeholder,

                  color:
                      selectedValue != null
                          ? Colors.black87
                          : Colors.grey.shade600,
                  fontSize: 14,
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color:
                      isEnabled ? Colors.grey.shade600 : Colors.grey.shade400,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// City Selection Helper
class CitySelection {
  static const List<CityModel> cities = [
    CityModel(
      name: "New York",
      code: "NYC",
      icon: Icons.location_city,
      country: "United States",
    ),
    CityModel(
      name: "London",
      code: "LON",
      icon: Icons.location_city,
      country: "United Kingdom",
    ),
    CityModel(
      name: "Lagos",
      code: "LOS",
      icon: Icons.location_city,
      country: "Nigeria",
    ),
    CityModel(
      name: "Paris",
      code: "PAR",
      icon: Icons.location_city,
      country: "France",
    ),
    CityModel(
      name: "Dubai",
      code: "DXB",
      icon: Icons.location_city,
      country: "UAE",
    ),
  ];

  static Future<CityModel?> show({
    required BuildContext context,
    required String title,
    CityModel? selectedCity,
  }) {
    return SelectionBottomSheet.show<CityModel>(
      context: context,
      title: title,
      items: cities,
      selectedItem: selectedCity,
      searchHint: "Search cities...",
      searchFilter:
          (city, query) =>
              city.name.toLowerCase().contains(query) ||
              city.code.toLowerCase().contains(query) ||
              city.country.toLowerCase().contains(query),
      itemBuilder:
          (city, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? Colors.green.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? Colors.green.withOpacity(0.3)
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        city.name,
                        fontSize: 14.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? Colors.green : black,
                      ),
                      AppText.body(
                        "${city.code} • ${city.country}",
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
                if (isSelected) Icon(Icons.check, color: secondary, size: 14),
              ],
            ),
          ),
    );
  }
}

// Flight Class Selection Helper
class FlightClassSelection {
  static const List<FlightClassModel> classes = [
    FlightClassModel(
      name: "Economy",
      description: "Standard comfort with essential amenities",
      icon: Icons.airline_seat_recline_normal,
      color: Colors.blue,
    ),
    FlightClassModel(
      name: "Business",
      description: "Premium comfort with extra space",
      icon: Icons.airline_seat_recline_extra,
      color: Colors.orange,
    ),
    FlightClassModel(
      name: "First",
      description: "Luxury experience with finest service",
      icon: Icons.airline_seat_flat,
      color: Colors.purple,
    ),
  ];

  static Future<FlightClassModel?> show({
    required BuildContext context,
    FlightClassModel? selectedClass,
  }) {
    return SelectionBottomSheet.show<FlightClassModel>(
      context: context,
      title: "Select Flight Class",
      items: classes,
      selectedItem: selectedClass,
      showSearch: false,
      itemBuilder:
          (flightClass, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? flightClass.color.withOpacity(0.1)
                      : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? flightClass.color.withOpacity(0.3)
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        flightClass.name,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? flightClass.color : Colors.black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        flightClass.description,
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: flightClass.color,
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

// Passenger Selection Helper
class PassengerSelection {
  static const List<PassengerModel> passengers = [
    PassengerModel(count: "1", description: "1 Passenger", icon: Icons.person),
    PassengerModel(count: "2", description: "2 Passengers", icon: Icons.people),
    PassengerModel(count: "3", description: "3 Passengers", icon: Icons.people),
    PassengerModel(count: "4", description: "4 Passengers", icon: Icons.people),
    PassengerModel(count: "5", description: "5 Passengers", icon: Icons.people),
  ];

  static Future<PassengerModel?> show({
    required BuildContext context,
    PassengerModel? selectedPassenger,
  }) {
    return SelectionBottomSheet.show<PassengerModel>(
      context: context,
      title: "Select Passengers",
      items: passengers,
      selectedItem: selectedPassenger,
      showSearch: false,
      itemBuilder:
          (passenger, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? Colors.green.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? Colors.green.withOpacity(0.3)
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
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(passenger.icon, color: Colors.green, size: 20),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    passenger.description,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.green : Colors.black,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.green,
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
