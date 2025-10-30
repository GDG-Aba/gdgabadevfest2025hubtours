import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/screen/card/card_topup_screen.dart';
import 'package:maxplug/screen/card/card_withdraw_screen.dart';
import 'package:maxplug/screen/card/more_options_screen.dart';

class ActionButtons extends StatelessWidget {
  final bool showCardDetails;
  final VoidCallback onViewTapped;
  final String selectedCurrency;
  // Added cardId to be passed to the top-up screen
  final String cardId;

  const ActionButtons({
    super.key,
    required this.showCardDetails,
    required this.onViewTapped,
    required this.selectedCurrency,
    required this.cardId, // Required to pass the ID of the active card
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          Icons.add,
          'TopUp',
          index: 0,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => CardTopUpScreen(
                      currencyType: selectedCurrency,
                      cardId: cardId, // Passing the active cardId
                    ),
              ),
            );
          },
        ),
        _buildActionButton(
          Icons.arrow_outward,
          'Withdraw',
          index: 1,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) =>
                        CardWithdrawScreen(currencyType: selectedCurrency),
              ),
            );
          },
        ),
        _buildActionButton(
          showCardDetails
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          'View',
          onTap: onViewTapped,
          index: 2,
        ),
        _buildActionButton(
          Icons.more_horiz,
          'More',
          index: 3,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MoreCardOptionScreen()),
              ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label, {
    VoidCallback? onTap,
    int? index,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48.w,
            height: 48.h,
            padding: EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Container(
              decoration: BoxDecoration(
                border: index == 2 ? null : Border.all(width: 1, color: grey),
                borderRadius:
                    index == 3
                        ? BorderRadius.circular(50)
                        : BorderRadius.circular(5),
              ),
              child: Icon(icon, color: Colors.grey[700], size: 20),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
