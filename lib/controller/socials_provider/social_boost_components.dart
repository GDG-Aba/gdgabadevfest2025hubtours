import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/socials_provider/social_boost_notifier.dart';
import 'package:maxplug/utils/text.dart';

// --- START: API Data Models (Primary types) ---

// Utility to map raw category names to UI elements
class SocialPlatformMapping {
  static Map<String, dynamic> getDetails(String categoryName) {
    final nameLower = categoryName.toLowerCase();

    // Default values
    IconData icon = Icons.public;
    Color color = Colors.blueGrey;
    String platform = "Social Media";

    if (nameLower.contains('instagram')) {
      icon = Icons.camera_alt;
      color = Colors.purple;
      platform = "Instagram";
    } else if (nameLower.contains('facebook')) {
      icon = Icons.facebook;
      color = Colors.blue;
      platform = "Facebook";
    } else if (nameLower.contains('twitter') || nameLower.contains('x ')) {
      icon = Icons.alternate_email;
      color = Colors.black;
      platform = "Twitter/X";
    } else if (nameLower.contains('tiktok')) {
      icon = Icons.music_video;
      color = Colors.pink;
      platform = "TikTok";
    } else if (nameLower.contains('youtube')) {
      icon = Icons.play_circle;
      color = Colors.red;
      platform = "YouTube";
    }

    return {'icon': icon, 'color': color, 'platform': platform};
  }
}

// Model for social media categories fetched from API
class SocialCategory {
  final String categoryName; // e.g., "Instagram Followers [ULTRAFAST]"
  final IconData platformIcon;
  final Color platformColor;
  final String platformName; // e.g., "Instagram"

  SocialCategory({required this.categoryName})
    : platformIcon = SocialPlatformMapping.getDetails(categoryName)['icon'],
      platformColor = SocialPlatformMapping.getDetails(categoryName)['color'],
      platformName =
          SocialPlatformMapping.getDetails(categoryName)['platform'] as String;

  factory SocialCategory.fromJson(Map<String, dynamic> json) {
    return SocialCategory(categoryName: json['category'] as String);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SocialCategory &&
          runtimeType == other.runtimeType &&
          categoryName == other.categoryName;

  @override
  int get hashCode => categoryName.hashCode;
}

// Model for social services fetched from API (The plans)
class SocialService {
  final String id; // The API's internal ID
  final String
  serviceId; // The service ID used for the 'plan' field in submission
  final String name;
  final double rate;
  final int minOrder;
  final int maxOrder;
  final String category;
  final String description;
  final IconData icon; // Derived icon based on category

  SocialService({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.rate,
    required this.minOrder,
    required this.maxOrder,
    required this.category,
    required this.description,
  }) : icon = SocialPlatformMapping.getDetails(category)['icon'];

  factory SocialService.fromJson(Map<String, dynamic> json) {
    return SocialService(
      id: json['id'] as String,
      serviceId:
          json['service_id']
              as String, // Used for the 'plan' submission body key
      name: json['name'] as String,
      rate: double.tryParse(json['rate'].toString()) ?? 0.0,
      minOrder: int.tryParse(json['min_order'].toString()) ?? 0,
      maxOrder: int.tryParse(json['max_order'].toString()) ?? 0,
      category: json['category'] as String,
      description: json['description'] as String? ?? 'No description provided.',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SocialService &&
          runtimeType == other.runtimeType &&
          serviceId == other.serviceId;

  @override
  int get hashCode => serviceId.hashCode;
}

// --- START: FALLBACK DATA MODELS AND MAPPING ---

// Local service model for the fallback data
class LocalSocialService {
  final String name;
  final String description;
  final double pricePerUnit;
  final int minQuantity;
  final int maxQuantity;

  const LocalSocialService({
    required this.name,
    required this.description,
    required this.pricePerUnit,
    required this.minQuantity,
    required this.maxQuantity,
  });
}

// Local category model for the fallback data
class LocalSocialCategory {
  final String name;
  final String description;
  final Color color;
  final IconData icon;
  final List<LocalSocialService> services;

  const LocalSocialCategory({
    required this.name,
    required this.description,
    required this.color,
    required this.icon,
    required this.services,
  });
}

class SocialCategoriesFallbackData {
  // Hardcoded list provided by the user for offline/error fallback
  static final List<LocalSocialCategory> categories = [
    LocalSocialCategory(
      name: "Instagram",
      description: "Boost your Instagram presence",
      icon: Icons.camera_alt,
      color: Colors.purple,
      services: [
        LocalSocialService(
          name: "Instagram Followers (Standard)",
          description: "High-quality followers for your account",
          pricePerUnit: 0.05,
          minQuantity: 100,
          maxQuantity: 10000,
        ),
        LocalSocialService(
          name: "Instagram Likes (High-Speed)",
          description: "Get more likes on your posts",
          pricePerUnit: 0.01,
          minQuantity: 50,
          maxQuantity: 5000,
        ),
      ],
    ),
    LocalSocialCategory(
      name: "Facebook",
      description: "Enhance your Facebook reach",
      icon: Icons.facebook,
      color: Colors.blue,
      services: [
        LocalSocialService(
          name: "Facebook Page Likes",
          description: "Grow your page audience",
          pricePerUnit: 0.08,
          minQuantity: 50,
          maxQuantity: 5000,
        ),
      ],
    ),
    // ... add more local categories if needed
  ];

  // Fallback function for SocialCategorySelection (Maps LocalCategory to SocialCategory)
  static Future<List<SocialCategory>> fetchLocalCategories() async {
    // Simulate a slight delay for local data loading
    await Future.delayed(const Duration(milliseconds: 50));

    return categories.map((localCat) {
      // We use the local name as the categoryName for the API model.
      return SocialCategory(categoryName: localCat.name);
    }).toList();
  }

  // NEW: Fallback function for SocialServiceSelection (Maps LocalService to SocialService)
  static Future<List<SocialService>> fetchLocalServicesForCategory(
    String categoryName,
  ) async {
    // 1. Find the local category that matches the requested categoryName
    final localCategory = categories.firstWhere(
      (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
      orElse:
          () => LocalSocialCategory(
            name: categoryName,
            description: 'No services available locally.',
            color: Colors.grey,
            icon: Icons.error,
            services: [],
          ),
    );

    // 2. Map the local services to the primary SocialService model
    return localCategory.services.map((localService) {
      return SocialService(
        // Assign arbitrary/placeholder IDs for local data
        id: 'LCL-${localService.name.hashCode}',
        serviceId: 'LCL-SVC-${localService.name.hashCode}',
        name: localService.name,
        rate:
            localService.pricePerUnit * 1000, // Assuming rate is per 1000 units
        minOrder: localService.minQuantity,
        maxOrder: localService.maxQuantity,
        category: localCategory.name, // Use the local category name
        description: localService.description,
      );
    }).toList();
  }
}
// --- END: FALLBACK DATA MODELS AND MAPPING ---

// Generic Selection Bottom Sheet with 10ms animation
class SocialBoostSelectionSheet<T> extends ConsumerStatefulWidget {
  final String title;
  // Data fetching logic is now abstracted (API call)
  final Future<List<T>> Function() dataFetcher;
  // NEW: Optional function to provide local data on fetch error
  final Future<List<T>> Function()? localDataFetcher;
  final T? selectedItem;
  final Function(T) onItemSelected;
  final Widget Function(T item, bool isSelected) itemBuilder;
  final bool showSearch;
  final String searchHint;
  final bool Function(T item, String query)? searchFilter;

  const SocialBoostSelectionSheet({
    super.key,
    required this.title,
    required this.dataFetcher,
    required this.onItemSelected,
    required this.itemBuilder,
    this.selectedItem,
    this.showSearch = true,
    this.searchHint = "Search...",
    this.searchFilter,
    this.localDataFetcher, // ADDED to constructor
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    // dataFetcher replaces the static 'items' list
    required Future<List<T>> Function() dataFetcher,
    // NEW: Pass localDataFetcher to show()
    Future<List<T>> Function()? localDataFetcher,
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
            dataFetcher: dataFetcher,
            localDataFetcher: localDataFetcher, // PASSED to widget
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
  ConsumerState<SocialBoostSelectionSheet<T>> createState() =>
      _SocialBoostSelectionSheetState<T>();
}

class _SocialBoostSelectionSheetState<T>
    extends ConsumerState<SocialBoostSelectionSheet<T>> {
  final TextEditingController _searchController = TextEditingController();
  List<T> allItems = [];
  List<T> filteredItems = [];
  bool isLoading = true;
  String? errorMessage;
  bool isFallback = false; // NEW: Track if fallback data is used

  @override
  void initState() {
    super.initState();
    _fetchData(); // Start fetching data immediately
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterItems);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      isFallback = false;
    });
    try {
      // 1. Try to fetch remote data
      final data = await widget.dataFetcher();
      setState(() {
        allItems = data;
        filteredItems = data;
        isLoading = false;
        isFallback = false;
      });
    } catch (e) {
      // 2. Remote fetch failed, check for local fallback
      if (widget.localDataFetcher != null) {
        try {
          final localData = await widget.localDataFetcher!();
          if (localData.isNotEmpty) {
            // Success: Used local data
            setState(() {
              allItems = localData;
              filteredItems = localData;
              isLoading = false;
              isFallback = true; // Set fallback flag
              errorMessage =
                  "Showing locally cached services."; // Friendly status message
            });
            return; // Exit successfully after loading local data
          }
        } catch (localError) {
          debugPrint("Local data fetch also failed: $localError");
        }
      }

      // 3. If we reach here, it means a hard failure occurred (API failed + no local data, or local fetch failed).
      setState(() {
        isLoading = false;
        errorMessage =
            e.toString().contains('SocketException')
                ? "Could not connect to the network. Please check your connection."
                : e.toString().replaceFirst('Exception: ', 'API Error: ');
        allItems = [];
        filteredItems = [];
      });
    }
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredItems = allItems;
      } else if (widget.searchFilter != null) {
        filteredItems =
            allItems
                .where((item) => widget.searchFilter!(item, query))
                .toList();
      } else {
        filteredItems = allItems;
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
                if (widget.showSearch && !isLoading && errorMessage == null)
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

                // Content Area: Loading, Error, or List
                Expanded(
                  child:
                      isLoading
                          ? _buildLoadingState()
                          : errorMessage != null && allItems.isEmpty
                          ? _buildErrorState(errorMessage!)
                          : filteredItems.isEmpty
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

                // NEW: Fallback status message
                if (allItems.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.wifi_off,
                            color: Colors.orange.shade800,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: AppText.body(
                              "Offline: Showing limited local services.",
                              fontSize: 12.sp,
                              color: Colors.orange.shade800,
                            ),
                          ),
                          GestureDetector(
                            onTap: _fetchData,
                            child: Icon(
                              Icons.refresh,
                              color: Colors.orange.shade800,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Bottom padding
                SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
              ],
            ),
          ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: primaryLight),
          SizedBox(height: 16),
          AppText.body(
            "Loading services...",
            fontSize: 16.sp,
            color: Colors.grey.shade600,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.warning_amber, size: 48, color: Colors.red.shade400),
          SizedBox(height: 16),
          AppText.body(
            "Error loading data",
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.red.shade600,
          ),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: AppText.body(
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              message,
              fontSize: 14.sp,
              color: Colors.red.shade400,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 16),
          TextButton(
            onPressed: _fetchData,
            child: AppText.body(
              "Retry",
              color: primaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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

// Category Selection Helper
class SocialCategorySelection {
  static Future<SocialCategory?> show({
    required BuildContext context,
    required WidgetRef ref, // Requires WidgetRef to access the notifier
    SocialCategory? selectedCategory,
  }) {
    final notifier = ref.read(socialBoostNotifierProvider.notifier);

    return SocialBoostSelectionSheet.show<SocialCategory>(
      context: context,
      title: "Select Category",
      // DataFetcher calls the notifier method
      dataFetcher: notifier.fetchCategories,
      // NEW: Pass the static local data fetcher
      localDataFetcher: SocialCategoriesFallbackData.fetchLocalCategories,
      selectedItem: selectedCategory,
      searchHint: "Search social platforms...",
      searchFilter:
          (category, query) =>
              category.categoryName.toLowerCase().contains(query),
      itemBuilder:
          (category, isSelected) => AnimatedContainer(
            duration: Duration(milliseconds: 10), // Reduced animation to 10ms
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? category.platformColor.withOpacity(0.1)
                      : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? category.platformColor.withOpacity(0.3)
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
                    color: category.platformColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category.platformIcon,
                    color: category.platformColor,
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        category.platformName,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? category.platformColor : black,
                      ),
                      SizedBox(height: 4),
                      AppText.body(
                        category.categoryName, // Full API category name
                        fontSize: 12.sp,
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
                      color: category.platformColor,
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
    required WidgetRef ref, // Requires WidgetRef to access the notifier
    required SocialCategory category,
    SocialService? selectedService,
  }) {
    final notifier = ref.read(socialBoostNotifierProvider.notifier);
    final categoryColor = category.platformColor;

    return SocialBoostSelectionSheet.show<SocialService>(
      context: context,
      title: "Select Service",
      // DataFetcher calls the notifier method with the selected category name
      dataFetcher: () => notifier.fetchServices(category.categoryName),
      // NEW: Pass the static local service fetcher for the specific category
      localDataFetcher:
          () => SocialCategoriesFallbackData.fetchLocalServicesForCategory(
            category.platformName,
          ), // Use platformName to match local data key
      selectedItem: selectedService,
      searchHint: "Search services in ${category.platformName}...",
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
                            "₦${service.rate.toStringAsFixed(2)} / 1000", // Assuming rate is per 1000 for display
                            fontSize: 11.sp,
                            color: categoryColor,
                            fontWeight: FontWeight.w600,
                          ),
                          SizedBox(width: 12),
                          AppText.body(
                            "Min: ${service.minOrder} | Max: ${service.maxOrder}",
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

// Custom Selection Button (Remains the same)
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
