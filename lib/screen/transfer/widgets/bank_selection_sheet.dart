// bank_selection_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';

class BankModel {
  final String? name;
  final IconData icon;
  final Color color;
  final String code;

  const BankModel({
    required this.name,
    this.icon = Icons.local_post_office_outlined,
    this.color = Colors.black45,
    this.code = '1111',
  });
}

class BankSelectionSheet extends StatefulWidget {
  final String? selectedBank;
  final Function(BankModel) onBankSelected;
  final List<BankModel>? customBanks;
  final String title;
  final String searchHint;
  final bool showSearch;

  const BankSelectionSheet({
    super.key,
    this.selectedBank,
    required this.onBankSelected,
    this.customBanks,
    this.title = "Select Bank",
    this.searchHint = "Search banks...",
    this.showSearch = true,
  });

  // Static method to show the bottom sheet
  static Future<BankModel?> show({
    required BuildContext context,
    String? selectedBank,
    List<BankModel>? customBanks,
    String title = "Select Bank",
    String searchHint = "Search banks...",
    bool showSearch = true,
  }) {
    return showModalBottomSheet<BankModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => BankSelectionSheet(
            selectedBank: selectedBank,
            onBankSelected: (bank) => Navigator.pop(context, bank),
            customBanks: customBanks,
            title: title,
            searchHint: searchHint,
            showSearch: showSearch,
          ),
    );
  }

  @override
  State<BankSelectionSheet> createState() => _BankSelectionSheetState();
}

class _BankSelectionSheetState extends State<BankSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<BankModel> filteredBanks = [];

  // Default banks list
  static const List<BankModel> _defaultBanks = [
    BankModel(
      name: "Access Bank",
      icon: Icons.account_balance,
      color: Colors.orange,
      code: "044",
    ),
    BankModel(
      name: "GTBank",
      icon: Icons.account_balance,
      color: Colors.red,
      code: "058",
    ),
    BankModel(
      name: "First Bank",
      icon: Icons.account_balance,
      color: Colors.blue,
      code: "011",
    ),
    BankModel(
      name: "UBA",
      icon: Icons.account_balance,
      color: Color(0xFF8B0000),
      code: "033",
    ),
    BankModel(
      name: "Zenith Bank",
      icon: Icons.account_balance,
      color: Color(0xFFDC143C),
      code: "057",
    ),
    BankModel(
      name: "Fidelity Bank",
      icon: Icons.account_balance,
      color: Color(0xFF228B22),
      code: "070",
    ),
    BankModel(
      name: "Union Bank",
      icon: Icons.account_balance,
      color: Color(0xFF1E90FF),
      code: "032",
    ),
    BankModel(
      name: "Sterling Bank",
      icon: Icons.account_balance,
      color: Color(0xFF32CD32),
      code: "232",
    ),
    BankModel(
      name: "Stanbic IBTC",
      icon: Icons.account_balance,
      color: Color(0xFF0066CC),
      code: "221",
    ),
    BankModel(
      name: "Ecobank",
      icon: Icons.account_balance,
      color: Color(0xFFFF6600),
      code: "050",
    ),
  ];

  @override
  void initState() {
    super.initState();
    filteredBanks = widget.customBanks ?? _defaultBanks;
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
      filteredBanks =
          (widget.customBanks ?? _defaultBanks)
              .where((bank) => bank.name!.toLowerCase().contains(query))
              .toList();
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
                                  widget.selectedBank == bank.name;

                              return GestureDetector(
                                onTap: () => widget.onBankSelected(bank),
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 200),
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? secondaryLight.withOpacity(0.1)
                                            : Colors.white,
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
                                          color: bank.color.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          bank.icon,
                                          color: bank.color,
                                          size: 20,
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AppText.body(
                                              bank.name.toString(),
                                              fontSize: 15.sp,
                                              fontWeight:
                                                  isSelected
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
                                              color:
                                                  isSelected ? primary : black,
                                            ),
                                            if (bank.code != null)
                                              AppText.body(
                                                "Code: ${bank.code}",
                                                fontSize: 12.sp,
                                                color: Colors.grey.shade600,
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        Icon(
                                          Icons.check,
                                          color: primary,
                                          size: 20,
                                        ),
                                    ],
                                  ),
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
          AppText.body(
            "No banks found",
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

class BankSelectionButton extends StatelessWidget {
  final String? selectedBank;
  final VoidCallback onTap;
  final String placeholder;
  final bool isEnabled;

  const BankSelectionButton({
    super.key,
    this.selectedBank,
    required this.onTap,
    this.placeholder = "Select Bank",
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                selectedBank != null
                    ? primaryLight
                    : isEnabled
                    ? black
                    : Colors.grey.shade200,
            width: .8,
          ),
          borderRadius: BorderRadius.circular(10),
          color: scaffoldBackgroundColor,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.body(
              selectedBank ?? placeholder,
              fontSize: 15.sp,
              color:
                  selectedBank != null
                      ? (isEnabled ? black : Colors.grey.shade500)
                      : Colors.grey.shade500,
              fontWeight:
                  selectedBank != null ? FontWeight.w500 : FontWeight.normal,
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: isEnabled ? black : Colors.grey.shade300,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class BankSelection {
  static Future<BankModel?> show({
    required BuildContext context,
    String? selectedBank,
    List<BankModel>? customBanks,
    String title = "Select Bank",
    String searchHint = "Search banks...",
    bool showSearch = true,
  }) {
    return BankSelectionSheet.show(
      context: context,
      selectedBank: selectedBank,
      customBanks: customBanks,
      title: title,
      searchHint: searchHint,
      showSearch: showSearch,
    );
  }
}
