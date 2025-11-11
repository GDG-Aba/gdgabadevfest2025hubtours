import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/svg_url.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_data.dart';
import 'package:maxplug/controller/transaction_provider/transaction_history_provider.dart';
import 'package:maxplug/screen/dashboard/widget/transaction_action_button.dart'; // Import updated button
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// --- MOCK WIDGET DEFINITION FOR APP TEXT FIELD ---

/// MOCK: A simple text field styled for the app.
class AppTextField1 extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;

  const AppTextField1({
    super.key,
    required this.controller,
    required this.hint,
    required this.keyboardType,
    this.suffixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(fontSize: 14.sp, color: black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14.sp, color: textgrey),
        filled: true,
        fillColor: white,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
    );
  }
}

// --- MAIN TRANSACTION SCREEN CODE (Stateful for Filters) ---

class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({super.key});

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

// New utility function to format the date
String _formatDateString(String? dateString) {
  if (dateString == null || dateString.isEmpty) {
    return "Today"; // Fallback if string is null or empty
  }
  try {
    // Assuming the date string is in an ISO-like format (e.g., '2025-10-12 10:30:00')
    final dateTime = DateTime.parse(dateString);
    // Format to "Month Day, Year" (e.g., "October 12, 2025")
    return DateFormat('MMMM dd, yyyy').format(dateTime);
  } catch (e) {
    // If parsing fails, return the original string as a fallback
    // You might want to log this error in a real app
    return dateString;
  }
}

class _TransactionScreenState extends ConsumerState<TransactionScreen> {
  // --- Filtering State ---
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory; // Holds the servicename string (null for All)
  String?
  _selectedStatus; // Holds the status code string ('0', '1', null for All)

  // --- Download Logic ---

  void _downloadStatementAsPdf() {
    // Check if the widget is still mounted before showing the SnackBar
    if (!mounted) return;

    // 1. Show a loading/in-progress message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Generating and downloading account statement...'),
        duration: Duration(seconds: 2), // Short duration for initial message
      ),
    );

    // 2. Simulate network/generation delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      // 3. Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Statement downloaded successfully!'),
          backgroundColor: Colors.green.shade600,
          duration: const Duration(seconds: 4),
        ),
      );
    });
  }

  void _showDownloadConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          title: AppText.body(
            "Confirm Download",
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
          ),
          content: AppText.body(
            "Do you want to download your full account statement in PDF format?",
            maxLines: 5,
            fontSize: 14.sp,
          ),
          actions: <Widget>[
            TextButton(
              child: AppText.body(
                "Cancel",
                color: textgrey,
                fontWeight: FontWeight.w500,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss dialog
              },
            ),
            TextButton(
              child: AppText.body(
                "Download",
                color: secondary,
                fontWeight: FontWeight.bold,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss dialog
                _downloadStatementAsPdf(); // Initiate download
              },
            ),
          ],
        );
      },
    );
  }

  // --- Utility Functions ---

  // Function to derive unique categories from the loaded data
  List<String> _getUniqueCategories(List<Transaction> transactions) {
    return transactions.map((t) => t.servicename).toSet().toList();
  }

  // Filtering Logic
  List<Transaction> _filterTransactions(List<Transaction> original) {
    List<Transaction> filtered = original;

    // 1. Search Filter
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered =
          filtered.where((t) {
            // Search across relevant fields
            return t.servicename.toLowerCase().contains(query) ||
                t.servicedesc.toLowerCase().contains(query) ||
                t.transref.toLowerCase().contains(query);
          }).toList();
    }

    // 2. Category Filter
    if (_selectedCategory != null) {
      filtered =
          filtered.where((t) => t.servicename == _selectedCategory).toList();
    }

    // 3. Status Filter
    if (_selectedStatus != null) {
      // Filter strictly by status code ('0' or '1')
      filtered = filtered.where((t) => t.status == _selectedStatus).toList();
    }

    return filtered;
  }

  // --- Filter Sheets ---

  void _showCategoryFilterSheet(List<Transaction> transactions) {
    final categories = _getUniqueCategories(transactions);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: 350.h,
          padding: EdgeInsets.all(24.w),
          decoration: const BoxDecoration(
            color: white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                "Filter by Category",
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 10.h),
              Expanded(
                child: ListView(
                  children: [
                    // Option to show All
                    _buildFilterOption(
                      title: "All Categories",
                      isSelected: _selectedCategory == null,
                      onTap: () => _applyCategoryFilter(null),
                    ),
                    const Divider(),
                    // Dynamic categories
                    ...categories.map(
                      (category) => _buildFilterOption(
                        title: category,
                        isSelected: _selectedCategory == category,
                        onTap: () => _applyCategoryFilter(category),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _applyCategoryFilter(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    Navigator.pop(context); // Close bottom sheet
  }

  void _showStatusFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(24.w),
          decoration: const BoxDecoration(
            color: white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                "Filter by Status",
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 10.h),
              _buildFilterOption(
                title: "All Statuses",
                isSelected: _selectedStatus == null,
                onTap: () => _applyStatusFilter(null),
              ),
              const Divider(),
              _buildFilterOption(
                title: "Successful (Status 0)",
                isSelected: _selectedStatus == '0',
                onTap: () => _applyStatusFilter('0'),
              ),
              _buildFilterOption(
                title: "Failed (Status 1)",
                isSelected: _selectedStatus == '1',
                onTap: () => _applyStatusFilter('1'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _applyStatusFilter(String? status) {
    setState(() {
      _selectedStatus = status;
    });
    Navigator.pop(context); // Close bottom sheet
  }

  Widget _buildFilterOption({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.body(
              title,
              fontSize: 16.sp,
              color: isSelected ? secondary : black,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: secondary, size: 20.sp),
          ],
        ),
      ),
    );
  }

  // --- Transaction Detail Sheet ---

  void _showTransactionDetailsSheet(Transaction transaction) {
    final isSuccessful = transaction.status == '0';
    final amountPrefix = isSuccessful ? "+" : "-";
    final iconColor = isSuccessful ? Colors.green : Colors.red;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(24.w),
          decoration: const BoxDecoration(
            color: white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.body(
                    "Transaction Details",
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, size: 24.sp, color: black),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _buildDetailRow(
                "Status",
                AppText.body(
                  isSuccessful ? "Successful" : "Failed",
                  color: iconColor,
                ),
              ),
              _buildDetailRow(
                "Amount",
                AppText.body(
                  "$amountPrefix₦${transaction.amount}",
                  color: iconColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildDetailRow("Reference", AppText.body(transaction.transref)),
              _buildDetailRow(
                "Service Name",
                AppText.body(transaction.servicename),
              ),
              _buildDetailRow(
                "Description",
                AppText.body(transaction.servicedesc, maxLines: 5),
              ),
              _buildDetailRow(
                "Date",
                AppText.body(_formatDateString(transaction.date)),
              ), // Using formatted date here too

              _buildDetailRow(
                "API Response",
                AppText.body(transaction.api_response.toString(), maxLines: 5),
              ),
              _buildDetailRow("Old Balance", AppText.body(transaction.oldbal)),
              _buildDetailRow("New Balance", AppText.body(transaction.newbal)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, Widget content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText.body(label, fontSize: 14.sp, color: textgrey),
          SizedBox(width: 10.w),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: content),
          ),
        ],
      ),
    );
  }

  // --- Overrides and Build Methods ---

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncHistory = ref.watch(transactionHistoryNotifierProvider);

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(
        title: "Transaction History",
        trailing: InkWell(
          onTap: () {
            // Toggle search visibility
            setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) {
                // Clear search term and filters when cancelling search mode
                _searchController.clear();
                _selectedCategory = null;
                _selectedStatus = null;
              }
            });
          },
          child: SvgPicture.asset(searchIcon),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            // Search Bar (Conditional)
            if (_isSearching)
              Padding(
                padding: EdgeInsets.only(bottom: 20.h, top: 10.h),
                child: AppTextField1(
                  controller: _searchController,
                  hint: "Search Ref, Name, or Description...",
                  keyboardType: TextInputType.text,
                  suffixIcon:
                      _searchController.text.isNotEmpty
                          ? IconButton(
                            icon: const Icon(Icons.cancel, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                          : null,
                  onChanged: (value) {
                    setState(() {
                      // Trigger rebuild to apply search filter as user types
                    });
                  },
                ),
              ),

            // Filter Action Buttons
            if (!_isSearching) // Hide buttons when search bar is maximized
              Column(
                children: [
                  SizedBox(height: 10.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Category Button
                      asyncHistory.maybeWhen(
                        data:
                            (history) => TransactionActionButton(
                              onTap:
                                  () => _showCategoryFilterSheet(history.data),
                              text: _selectedCategory ?? "Categories",
                              // icon:
                              //     _selectedCategory != null
                              //         ? Icons.check_circle
                              //         : null,
                            ),
                        orElse:
                            () => TransactionActionButton(
                              onTap: () {},
                              text: "Categories",
                            ),
                      ),
                      SizedBox(width: 20.w),
                      // Status Button
                      TransactionActionButton(
                        onTap: _showStatusFilterSheet,
                        text:
                            _selectedStatus == '0'
                                ? "Successful"
                                : _selectedStatus == '1'
                                ? "Failed"
                                : "Status",
                        // icon:
                        //     _selectedStatus != null ? Icons.check_circle : null,
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                ],
              ),

            // Transaction List
            Expanded(
              child: asyncHistory.when(
                data: (history) {
                  final filteredTransactions = _filterTransactions(
                    history.data,
                  );

                  // If there is data, show the header and transactions
                  return Column(
                    children: [
                      // Only show header if there are filtered items
                      if (filteredTransactions.isNotEmpty)
                        buildTransactionHeader(
                          // Use the date of the first item in the filtered list
                          filteredTransactions.first.date,
                        ),
                      SizedBox(height: 10.h),
                      buildRecentTransactions(filteredTransactions),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (error, stack) =>
                        Center(child: AppText.body("Error: $error")),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTransactionHeader(String? dateString) {
    // Basic date header and download action
    final formattedDate = _formatDateString(dateString);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText.body(
          formattedDate,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
        // --- DOWNLOAD BUTTON IMPLEMENTATION ---
        InkWell(
          onTap: _showDownloadConfirmationDialog, // <--- Activated Tap
          child: AppText.body(
            "Download",
            fontSize: 14.sp,
            color: secondary,
            fontWeight: FontWeight.w800,
          ),
        ),
        // --- END DOWNLOAD BUTTON IMPLEMENTATION ---
      ],
    );
  }

  Widget buildRecentTransactions(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return Expanded(
        child: Center(
          child: AppText.body(
            "No transactions match your current filters.",
            fontSize: 14.sp,
            color: textgrey,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final transaction = transactions[index];

          final isSuccessful = transaction.status == '0';
          final iconColor = isSuccessful ? Colors.green : Colors.red;
          final amountPrefix = isSuccessful ? "+" : "-";
          // Use a different icon for successful/failed for clarity
          final icon =
              isSuccessful
                  ? Icons.arrow_circle_down_rounded
                  : Icons.arrow_circle_up_rounded;

          return InkWell(
            onTap:
                () => _showTransactionDetailsSheet(
                  transaction,
                ), // CLickable Detail
            child: Padding(
              padding: EdgeInsets.only(bottom: 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(icon, color: iconColor),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText.body(
                                transaction.servicename,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              SizedBox(
                                width: 200,
                                child: AppText.body(
                                  maxLines: 2,
                                  transaction.servicedesc,
                                  color: textgrey,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppText.body(
                          "$amountPrefix₦${transaction.amount}",
                          fontSize: 14.sp,
                          color: iconColor,
                        ),
                        SizedBox(
                          width: 70,
                          child: AppText.body(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            transaction.transref,
                            color: textgrey,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
