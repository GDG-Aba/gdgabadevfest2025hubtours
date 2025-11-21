import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/savings_provider/savings_list_notifier.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ViewSavingsScreen extends ConsumerStatefulWidget {
  const ViewSavingsScreen({super.key});

  @override
  ConsumerState<ViewSavingsScreen> createState() => _ViewSavingsScreenState();
}

class _ViewSavingsScreenState extends ConsumerState<ViewSavingsScreen> {
  final dateFormatter = DateFormat('MMM dd, yyyy');

  @override
  void initState() {
    super.initState();
    // Fetch savings on screen load
    Future.microtask(
      () => ref.read(savingsListNotifierProvider.notifier).fetchSavings(),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'fixed':
        return Colors.blue;
      case 'flexible':
        return Colors.green;
      default:
        return primary;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'fixed':
        return Icons.lock_outline;
      case 'flexible':
        return Icons.trending_up;
      default:
        return Icons.savings_outlined;
    }
  }

  String _getStatusText(String? withdrawalDate) {
    if (withdrawalDate == null) return 'Active';
    try {
      final date = DateTime.parse(withdrawalDate);
      final now = DateTime.now();
      final difference = date.difference(now).inDays;

      if (difference < 0) {
        return 'Matured';
      } else if (difference == 0) {
        return 'Matures Today';
      } else if (difference <= 7) {
        return 'Matures in $difference days';
      } else {
        return 'Active';
      }
    } catch (e) {
      return 'Active';
    }
  }

  Color _getStatusColor(String status) {
    if (status.contains('Matured')) return Colors.green;
    if (status.contains('Today')) return Colors.orange;
    if (status.contains('days')) return Colors.amber;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    final savingsState = ref.watch(savingsListNotifierProvider);

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: const CustomAppbar(title: "My Savings Plans"),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              await ref
                  .read(savingsListNotifierProvider.notifier)
                  .fetchSavings();
            },
            color: primary,
            child: savingsState.when(
              initial:
                  () => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.savings_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        AppText.body(
                          "Loading your savings...",
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
              loading:
                  () => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: primary),
                        SizedBox(height: 16),
                        AppText.body(
                          "Fetching your savings plans...",
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
              success: (savings) {
                if (savings.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.savings_outlined,
                              size: 80,
                              color: primary,
                            ),
                          ),
                          SizedBox(height: 24),
                          AppText.body(
                            "No Savings Plans Yet",
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          SizedBox(height: 12),
                          AppText.body(
                            "Start your savings journey today!\nCreate your first savings plan.",
                            fontSize: 14.sp,
                            color: Colors.grey.shade600,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.add),
                            label: Text("Create Savings Plan"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(24),
                  itemCount: savings.length,
                  itemBuilder: (context, index) {
                    final saving = savings[index];
                    final categoryColor = _getCategoryColor(
                      saving.interestCategory,
                    );
                    final status = _getStatusText(saving.withdrawalDate);
                    final statusColor = _getStatusColor(status);

                    return Container(
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            _showSavingDetails(context, saving);
                          },
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Row
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: categoryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _getCategoryIcon(
                                          saving.interestCategory,
                                        ),
                                        color: categoryColor,
                                        size: 24,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AppText.body(
                                            saving.savingName,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: categoryColor
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: AppText.body(
                                                  saving.interestCategory,
                                                  fontSize: 11.sp,
                                                  color: categoryColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: statusColor
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: AppText.body(
                                                  status,
                                                  fontSize: 11.sp,
                                                  color: statusColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),

                                Divider(height: 24),

                                // Amount and Date Row
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppText.body(
                                          "Amount Saved",
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade600,
                                        ),
                                        SizedBox(height: 4),
                                        AppText.amount(
                                          "₦${NumberFormat('#,###').format(saving.amount)}",
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w700,
                                          color: primary,
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        AppText.body(
                                          "Withdrawal Date",
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade600,
                                        ),
                                        SizedBox(height: 4),
                                        AppText.body(
                                          saving.withdrawalDate != null
                                              ? dateFormatter.format(
                                                DateTime.parse(
                                                  saving.withdrawalDate!,
                                                ),
                                              )
                                              : "Not set",
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                // Progress Indicator (Optional)
                                if (saving.withdrawalDate != null) ...[
                                  SizedBox(height: 16),
                                  _buildProgressIndicator(
                                    saving.withdrawalDate!,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              error:
                  (message) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 80,
                            color: Colors.red.shade300,
                          ),
                          SizedBox(height: 24),
                          AppText.body(
                            "Oops! Something went wrong",
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          SizedBox(height: 12),
                          AppText.body(
                            message,
                            fontSize: 14.sp,
                            color: Colors.grey.shade600,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: () {
                              ref
                                  .read(savingsListNotifierProvider.notifier)
                                  .fetchSavings();
                            },
                            icon: Icon(Icons.refresh),
                            label: Text("Retry"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(String withdrawalDate) {
    try {
      final targetDate = DateTime.parse(withdrawalDate);
      final now = DateTime.now();
      final totalDays = targetDate.difference(now).inDays;
      final progress = totalDays > 0 ? 1 - (totalDays / 365) : 1.0;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.body(
                "Time Progress",
                fontSize: 12.sp,
                color: Colors.grey.shade600,
              ),
              AppText.body(
                "${(progress * 100).toStringAsFixed(0)}%",
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ],
          ),
          SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(primary),
              minHeight: 8,
            ),
          ),
        ],
      );
    } catch (e) {
      return SizedBox.shrink();
    }
  }

  void _showSavingDetails(BuildContext context, SavingsModel saving) {
    final categoryColor = _getCategoryColor(saving.interestCategory);
    final status = _getStatusText(saving.withdrawalDate);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getCategoryIcon(saving.interestCategory),
                        color: categoryColor,
                        size: 32,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            saving.savingName,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(height: 4),
                          AppText.body(
                            status,
                            fontSize: 14.sp,
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),

                SizedBox(height: 24),
                Divider(),
                SizedBox(height: 16),

                // Details Grid
                _buildDetailRow(
                  "Interest Category",
                  saving.interestCategory,
                  Icons.category_outlined,
                  categoryColor,
                ),
                SizedBox(height: 16),
                _buildDetailRow(
                  "Amount Saved",
                  "₦${NumberFormat('#,###').format(saving.amount)}",
                  Icons.account_balance_wallet_outlined,
                  Colors.green,
                ),
                SizedBox(height: 16),
                _buildDetailRow(
                  "Withdrawal Date",
                  saving.withdrawalDate != null
                      ? dateFormatter.format(
                        DateTime.parse(saving.withdrawalDate!),
                      )
                      : "Not set",
                  Icons.calendar_today_outlined,
                  Colors.blue,
                ),
                if (saving.createdAt != null) ...[
                  SizedBox(height: 16),
                  _buildDetailRow(
                    "Created On",
                    dateFormatter.format(DateTime.parse(saving.createdAt!)),
                    Icons.access_time,
                    Colors.grey,
                  ),
                ],

                SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          // Add withdrawal logic here
                        },
                        icon: Icon(Icons.download_outlined),
                        label: Text("Withdraw"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red),
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          // Add top-up logic here
                        },
                        icon: Icon(Icons.add),
                        label: Text("Top Up"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16),
              ],
            ),
          ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(label, fontSize: 12.sp, color: Colors.grey.shade600),
              SizedBox(height: 2),
              AppText.body(value, fontSize: 15.sp, fontWeight: FontWeight.w600),
            ],
          ),
        ),
      ],
    );
  }
}
