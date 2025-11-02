// bank_selection_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/transfer_provider/transfer_provider.dart'; // Import BankModel

// The BankModel should be imported from the transfer_provider, not redefined here.
// Re-importing it here for self-containment for the canvas environment.
// Note: In a real project, this class definition should only exist in transfer_provider.dart.
// I've commented out the placeholder to use the one from the imported file.

/*
class BankModel {
  final String name;
  final String code;
  final String icon;

  BankModel({required this.name, required this.code, required this.icon});
}
*/

// --- Updated Sheet to handle BankModel list and searching ---

class BankSelectionSheet extends ConsumerStatefulWidget {
  // We now accept the actual list of BankModel objects fetched from the API
  final List<BankModel> banks;
  final String? selectedBankCode; // Use code for comparison
  final Function(BankModel) onBankSelected;
  final String title;
  final String searchHint;

  const BankSelectionSheet({
    super.key,
    required this.banks,
    this.selectedBankCode,
    required this.onBankSelected,
    this.title = "Select Bank",
    this.searchHint = "Search banks...",
  });

  // Static method to show the bottom sheet
  static Future<BankModel?> show({
    required BuildContext context,
    required List<BankModel> banks,
    String? selectedBankCode,
    String title = "Select Bank",
    String searchHint = "Search banks...",
  }) {
    return showModalBottomSheet<BankModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => BankSelectionSheet(
            banks: banks,
            selectedBankCode: selectedBankCode,
            onBankSelected: (bank) => Navigator.pop(context, bank),
            title: title,
            searchHint: searchHint,
          ),
    );
  }

  @override
  ConsumerState<BankSelectionSheet> createState() => _BankSelectionSheetState();
}

class _BankSelectionSheetState extends ConsumerState<BankSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<BankModel> filteredBanks = [];

  @override
  void initState() {
    super.initState();
    // Initialize with the full list of banks passed from the parent
    filteredBanks = widget.banks;
    _searchController.addListener(_filterBanks);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterBanks);
    _searchController.dispose();
    super.dispose();
  }

  void _filterBanks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        // If query is empty, show the full original list
        filteredBanks = widget.banks;
      } else {
        // Filter the original list by name or code
        filteredBanks =
            widget.banks
                .where(
                  (bank) =>
                      bank.name.toLowerCase().contains(query) ||
                      bank.code.toLowerCase().contains(query),
                )
                .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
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

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.title,
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: black,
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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      style: GoogleFonts.inter(fontSize: 15, color: black),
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
                                  onTap: () {
                                    _searchController.clear();
                                    _filterBanks();
                                  },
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

                // Bank list
                Expanded(
                  child:
                      filteredBanks.isEmpty
                          ? _buildEmptyState()
                          : ListView.separated(
                            controller: scrollController,
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            itemCount: filteredBanks.length,
                            separatorBuilder:
                                (context, index) => SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final bank = filteredBanks[index];
                              final isSelected =
                                  widget.selectedBankCode == bank.code;

                              return GestureDetector(
                                onTap: () => widget.onBankSelected(bank),
                                child: BankListItem(
                                  bank: bank,
                                  isSelected: isSelected,
                                ),
                              );
                            },
                          ),
                ),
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
            "No banks found",
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Try adjusting your search",
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

// Separate Widget for Bank List Item to handle UI details
class BankListItem extends StatelessWidget {
  final BankModel bank;
  final bool isSelected;

  const BankListItem({super.key, required this.bank, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      padding: EdgeInsets.all(12), // Slightly reduced padding
      decoration: BoxDecoration(
        color: isSelected ? secondaryLight.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? secondary.withOpacity(0.3) : Colors.grey.shade200,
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
          // Bank Icon/Image
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryLight.withOpacity(0.1), // Placeholder color
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                bank.icon.isNotEmpty
                    ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        bank.icon,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => const Icon(
                              Icons.account_balance,
                              color: primary,
                              size: 20,
                            ),
                      ),
                    )
                    : const Icon(
                      Icons.account_balance,
                      color: primary,
                      size: 20,
                    ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bank.name,
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? primary : black,
                  ),
                ),
                Text(
                  "Code: ${bank.code}",
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected) Icon(Icons.check_circle, color: primary, size: 20),
        ],
      ),
    );
  }
}
