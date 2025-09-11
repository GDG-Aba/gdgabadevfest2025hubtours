import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';

class WalletSelectionBottomSheet extends StatelessWidget {
  final List<String> walletOptions;
  final String selectedWallet;
  final Function(String) onWalletSelected;

  const WalletSelectionBottomSheet({
    super.key,
    required this.walletOptions,
    required this.selectedWallet,
    required this.onWalletSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Select Wallet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),

          // Wallet Options
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: walletOptions.length,
            itemBuilder: (context, index) {
              final wallet = walletOptions[index];
              final isSelected = wallet == selectedWallet;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: ListTile(
                  onTap: () {
                    onWalletSelected(wallet);
                    Navigator.pop(context);
                  },
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? primaryLight : Colors.grey[200]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  tileColor: isSelected ? primaryLight.withOpacity(0.05) : null,
                  title: AppText.body(
                    wallet,
                    fontSize: 16.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? primaryLight : Colors.black87,
                  ),
                  trailing:
                      isSelected
                          ? Icon(Icons.check, color: primaryLight)
                          : null,
                ),
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
