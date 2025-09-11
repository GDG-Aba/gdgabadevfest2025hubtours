// social_boost_components.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

// Models for social media boost services
class SocialCategory {
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final List<SocialService> services;

  const SocialCategory({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.services,
  });
}

class SocialService {
  final String name;
  final String description;
  final IconData icon;
  final double pricePerUnit;
  final int minQuantity;
  final int maxQuantity;
  final String unit;

  const SocialService({
    required this.name,
    required this.description,
    required this.icon,
    required this.pricePerUnit,
    required this.minQuantity,
    required this.maxQuantity,
    required this.unit,
  });
}

// Generic Selection Bottom Sheet with 10ms animation
class SocialBoostSelectionSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool showSearch;
  final String searchHint;
  final bool Function(T item, String query)? searchFilter;

  const SocialBoostSelectionSheet({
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
          (context) => SocialBoostSelectionSheet<T>(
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
  State<SocialBoostSelectionSheet<T>> createState() =>
      _SocialBoostSelectionSheetState<T>();
}

class _SocialBoostSelectionSheetState<T>
    extends State<SocialBoostSelectionSheet<T>> {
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

// Social Categories Data
class SocialCategoriesData {
  static final List<SocialCategory> categories = [
    SocialCategory(
      name: "Instagram",
      description: "Boost your Instagram presence",
      icon: Icons.camera_alt,
      color: Colors.purple,
      services: [
        SocialService(
          name: "Instagram Followers",
          description: "High-quality followers for your account",
          icon: Icons.people,
          pricePerUnit: 0.05,
          minQuantity: 100,
          maxQuantity: 10000,
          unit: "followers",
        ),
        SocialService(
          name: "Instagram Likes",
          description: "Get more likes on your posts",
          icon: Icons.favorite,
          pricePerUnit: 0.01,
          minQuantity: 50,
          maxQuantity: 5000,
          unit: "likes",
        ),
        SocialService(
          name: "Instagram Views",
          description: "Increase video views",
          icon: Icons.play_arrow,
          pricePerUnit: 0.005,
          minQuantity: 100,
          maxQuantity: 50000,
          unit: "views",
        ),
      ],
    ),
    SocialCategory(
      name: "Facebook",
      description: "Enhance your Facebook reach",
      icon: Icons.facebook,
      color: Colors.blue,
      services: [
        SocialService(
          name: "Facebook Page Likes",
          description: "Grow your page audience",
          icon: Icons.thumb_up,
          pricePerUnit: 0.08,
          minQuantity: 50,
          maxQuantity: 5000,
          unit: "likes",
        ),
        SocialService(
          name: "Facebook Post Likes",
          description: "Boost engagement on posts",
          icon: Icons.favorite,
          pricePerUnit: 0.02,
          minQuantity: 25,
          maxQuantity: 2000,
          unit: "likes",
        ),
        SocialService(
          name: "Facebook Followers",
          description: "Increase profile followers",
          icon: Icons.people,
          pricePerUnit: 0.06,
          minQuantity: 100,
          maxQuantity: 8000,
          unit: "followers",
        ),
      ],
    ),
    SocialCategory(
      name: "Twitter/X",
      description: "Boost your Twitter engagement",
      icon: Icons.alternate_email,
      color: Colors.black,
      services: [
        SocialService(
          name: "Twitter Followers",
          description: "Gain more followers",
          icon: Icons.people,
          pricePerUnit: 0.07,
          minQuantity: 50,
          maxQuantity: 10000,
          unit: "followers",
        ),
        SocialService(
          name: "Twitter Likes",
          description: "Increase tweet likes",
          icon: Icons.favorite,
          pricePerUnit: 0.015,
          minQuantity: 25,
          maxQuantity: 3000,
          unit: "likes",
        ),
        SocialService(
          name: "Twitter Retweets",
          description: "Get more retweets",
          icon: Icons.repeat,
          pricePerUnit: 0.03,
          minQuantity: 10,
          maxQuantity: 1000,
          unit: "retweets",
        ),
      ],
    ),
    SocialCategory(
      name: "TikTok",
      description: "Grow your TikTok presence",
      icon: Icons.music_video,
      color: Colors.pink,
      services: [
        SocialService(
          name: "TikTok Followers",
          description: "Increase your follower count",
          icon: Icons.people,
          pricePerUnit: 0.04,
          minQuantity: 100,
          maxQuantity: 20000,
          unit: "followers",
        ),
        SocialService(
          name: "TikTok Likes",
          description: "Boost video likes",
          icon: Icons.favorite,
          pricePerUnit: 0.008,
          minQuantity: 100,
          maxQuantity: 10000,
          unit: "likes",
        ),
        SocialService(
          name: "TikTok Views",
          description: "Get more video views",
          icon: Icons.play_arrow,
          pricePerUnit: 0.003,
          minQuantity: 1000,
          maxQuantity: 100000,
          unit: "views",
        ),
      ],
    ),
    SocialCategory(
      name: "YouTube",
      description: "Enhance your YouTube channel",
      icon: Icons.play_circle,
      color: Colors.red,
      services: [
        SocialService(
          name: "YouTube Subscribers",
          description: "Grow your channel",
          icon: Icons.people,
          pricePerUnit: 0.15,
          minQuantity: 50,
          maxQuantity: 5000,
          unit: "subscribers",
        ),
        SocialService(
          name: "YouTube Views",
          description: "Increase video views",
          icon: Icons.play_arrow,
          pricePerUnit: 0.01,
          minQuantity: 100,
          maxQuantity: 50000,
          unit: "views",
        ),
        SocialService(
          name: "YouTube Likes",
          description: "Get more video likes",
          icon: Icons.thumb_up,
          pricePerUnit: 0.02,
          minQuantity: 25,
          maxQuantity: 2000,
          unit: "likes",
        ),
      ],
    ),
  ];
}

// Category Selection Helper
class SocialCategorySelection {
  static Future<SocialCategory?> show({
    required BuildContext context,
    SocialCategory? selectedCategory,
  }) {
    return SocialBoostSelectionSheet.show<SocialCategory>(
      context: context,
      title: "Select Category",
      items: SocialCategoriesData.categories,
      selectedItem: selectedCategory,
      searchHint: "Search social platforms...",
      searchFilter:
          (category, query) =>
              category.name.toLowerCase().contains(query) ||
              category.description.toLowerCase().contains(query),
      itemBuilder:
          (category, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10), // Reduced animation to 10ms
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  isSelected ? category.color.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? category.color.withOpacity(0.3)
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
                    color: category.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(category.icon, color: category.color, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        category.name,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? category.color : black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        category.description,
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        "${category.services.length} services available",
                        fontSize: 11.sp,
                        color: category.color.withOpacity(0.7),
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
                      color: category.color,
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

// Service Selection Helper
class SocialServiceSelection {
  static Future<SocialService?> show({
    required BuildContext context,
    required List<SocialService> services,
    SocialService? selectedService,
    required Color categoryColor,
  }) {
    return SocialBoostSelectionSheet.show<SocialService>(
      context: context,
      title: "Select Service",
      items: services,
      selectedItem: selectedService,
      searchHint: "Search services...",
      searchFilter:
          (service, query) =>
              service.name.toLowerCase().contains(query) ||
              service.description.toLowerCase().contains(query),
      itemBuilder:
          (service, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10), // Reduced animation to 10ms
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? categoryColor.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? categoryColor.withOpacity(0.3)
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
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(service.icon, color: categoryColor, size: 20),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        service.name,
                        fontSize: 15.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? categoryColor : black,
                      ),
                      SizedBox(height: 2),
                      AppText.body(
                        service.description,
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          AppText.body(
                            "₦${(service.pricePerUnit * 1635).toStringAsFixed(2)}/${service.unit}",
                            fontSize: 11.sp,
                            color: categoryColor,
                            fontWeight: FontWeight.w600,
                          ),
                          SizedBox(width: 12),
                          AppText.body(
                            "${service.minQuantity}-${service.maxQuantity} ${service.unit}",
                            fontSize: 11.sp,
                            color: Colors.grey.shade500,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: categoryColor,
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
class SocialBoostSelectionButton extends StatelessWidget {
  final String? selectedValue;
  final VoidCallback onTap;
  final String placeholder;
  final String? label;
  final bool isEnabled;

  const SocialBoostSelectionButton({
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
