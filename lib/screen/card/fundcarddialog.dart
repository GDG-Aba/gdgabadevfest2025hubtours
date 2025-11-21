import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/card/card_actions.dart';
import 'package:maxplug/utils/text.dart';

/// Dialog for funding a card
class FundCardDialog extends ConsumerStatefulWidget {
  final String cardId;
  final String currency;

  const FundCardDialog({
    super.key,
    required this.cardId,
    required this.currency,
  });

  @override
  ConsumerState<FundCardDialog> createState() => _FundCardDialogState();
}

class _FundCardDialogState extends ConsumerState<FundCardDialog> {
  final TextEditingController _amountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleFund() async {
    final amount = _amountController.text.trim();

    if (amount.isEmpty) {
      Navigator.pop(context);
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Please enter an amount',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final numAmount = double.tryParse(amount);
    if (numAmount == null || numAmount <= 0) {
      Navigator.pop(context);
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Please enter a valid amount',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() => _isLoading = true);

    final service = ref.read(cardActionServiceProvider);
    final result = await service.performCardAction(
      cardId: widget.cardId,
      action: CardAction.fund,
      amount: amount,
    );

    setState(() => _isLoading = false);

    if (result != null && mounted) {
      Navigator.of(context).pop(true); // Return true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = widget.currency == 'USD' ? '\$' : '₦';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_circle_outline,
                    color: primary,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppText.body(
                    'Fund Card',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed:
                      _isLoading ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            AppText.body(
              'Enter amount to fund',
              fontSize: 14.sp,
              color: Colors.grey.shade700,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                prefixText: currencySymbol,
                hintText: '0.00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: primary, width: 2),
                ),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleFund,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child:
                    _isLoading
                        ? SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : AppText.body(
                          'Fund Card',
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog for withdrawing from a card
class WithdrawCardDialog extends ConsumerStatefulWidget {
  final String cardId;
  final String currency;
  final String currentBalance;

  const WithdrawCardDialog({
    super.key,
    required this.cardId,
    required this.currency,
    required this.currentBalance,
  });

  @override
  ConsumerState<WithdrawCardDialog> createState() => _WithdrawCardDialogState();
}

class _WithdrawCardDialogState extends ConsumerState<WithdrawCardDialog> {
  final TextEditingController _amountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleWithdraw() async {
    final amount = _amountController.text.trim();

    if (amount.isEmpty) {
      Navigator.pop(context);
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Please enter an amount',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final numAmount = double.tryParse(amount);
    if (numAmount == null || numAmount <= 0) {
      Navigator.pop(context);
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Please enter a valid amount',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // final balance = double.tryParse(widget.currentBalance) ?? 0;
    // if (numAmount > balance) {
    //   ScaffoldMessenger.of(
    //     context,
    //   ).showSnackBar(const SnackBar(content: Text('Insufficient balance')));
    //   return;
    // }

    setState(() => _isLoading = true);

    final service = ref.read(cardActionServiceProvider);
    final result = await service.performCardAction(
      cardId: widget.cardId,
      action: CardAction.withdraw,
      amount: amount,
    );

    setState(() => _isLoading = false);

    if (result != null && mounted) {
      Navigator.of(context).pop(true); // Return true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = widget.currency == 'USD' ? '\$' : '₦';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.remove_circle_outline,
                    color: Colors.orange,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: AppText.body(
                    'Withdraw from Card',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed:
                      _isLoading ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
            // SizedBox(height: 12.h),
            // Container(
            //   padding: EdgeInsets.all(12.w),
            //   decoration: BoxDecoration(
            //     color: Colors.grey.shade100,
            //     borderRadius: BorderRadius.circular(8.r),
            //   ),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       AppText.body(
            //         'Available Balance',
            //         fontSize: 13.sp,
            //         color: Colors.grey.shade700,
            //       ),
            //       AppText.body(
            //         '$currencySymbol${widget.currentBalance}',
            //         fontSize: 14.sp,
            //         fontWeight: FontWeight.w600,
            //       ),
            //     ],
            //   ),
            // ),
            SizedBox(height: 20.h),
            AppText.body(
              'Enter amount to withdraw',
              fontSize: 14.sp,
              color: Colors.grey.shade700,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                prefixText: currencySymbol,
                hintText: '0.00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Colors.orange, width: 2),
                ),
              ),
              enabled: !_isLoading,
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleWithdraw,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child:
                    _isLoading
                        ? SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : AppText.body(
                          'Withdraw',
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper function to show fund dialog
Future<bool?> showFundCardDialog(
  BuildContext context, {
  required String cardId,
  required String currency,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => FundCardDialog(cardId: cardId, currency: currency),
  );
}

/// Helper function to show withdraw dialog
Future<bool?> showWithdrawCardDialog(
  BuildContext context, {
  required String cardId,
  required String currency,
  required String currentBalance,
}) {
  return showDialog<bool>(
    context: context,
    builder:
        (context) => WithdrawCardDialog(
          cardId: cardId,
          currency: currency,
          currentBalance: currentBalance,
        ),
  );
}
