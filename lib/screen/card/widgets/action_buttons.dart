import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/card_provider/virtual_card_provider.dart';
import 'package:maxplug/screen/card/fundcarddialog.dart';
import 'package:maxplug/screen/card/more_options_screen.dart';
import 'package:maxplug/utils/text.dart';

class ActionButtons extends ConsumerWidget {
  final String selectedCurrency;
  final bool showCardDetails;
  final VoidCallback onViewTapped;
  final String cardId;
  final bool isFrozen;
  final String currentBalance;

  const ActionButtons({
    super.key,
    required this.selectedCurrency,
    required this.showCardDetails,
    required this.onViewTapped,
    required this.cardId,
    required this.currentBalance,
    this.isFrozen = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionButton(
            icon: Icons.add_circle_outline,
            label: 'Fund',
            onTap: () async {
              print('Fund tapped for card: $cardId');
              final result = await showFundCardDialog(
                context,
                cardId: cardId,
                currency: selectedCurrency,
              );
              // Refresh cards if successful
              if (result == true) {
                ref.invalidate(virtualCardProvider);
              }
            },
          ),
          _ActionButton(
            icon: Icons.remove_circle_outline,
            label: 'Withdraw',
            onTap: () async {
              print('Withdraw tapped for card: $cardId');
              // You need to pass the current balance here
              // This should come from the parent widget
              final result = await showWithdrawCardDialog(
                context,
                cardId: cardId,
                currency: selectedCurrency,
                currentBalance: '0.00',
              );
              // Refresh cards if successful
              print('result');
              print(result);
              if (result == true) {
                ref.invalidate(virtualCardProvider);
              }
            },
          ),
          _ActionButton(
            icon: showCardDetails ? Icons.visibility_off : Icons.visibility,
            label: showCardDetails ? 'Hide' : 'View',
            onTap: onViewTapped,
          ),
          _ActionButton(
            icon: Icons.more_horiz,
            label: 'More',
            onTap: () {
              print('More tapped for card: $cardId');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => MoreCardOptionScreen(
                        cardId: cardId,
                        currency: selectedCurrency,
                        isFrozen: isFrozen,
                      ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: primary, size: 24.sp),
            ),
            SizedBox(height: 8.h),
            AppText.body(
              label,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ],
        ),
      ),
    );
  }
}
