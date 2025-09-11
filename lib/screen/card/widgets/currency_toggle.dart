import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/utils/text.dart';

class CurrencyToggle extends StatelessWidget {
  final String selectedCurrency;
  final Function(String) onCurrencyChanged;

  const CurrencyToggle({
    super.key,
    required this.selectedCurrency,
    required this.onCurrencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.transparent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCurrencyButton('NGN'),
              _buildCurrencyButton('USD'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCurrencyButton(String currency) {
    final bool isSelected = selectedCurrency == currency;

    return GestureDetector(
      onTap: () => onCurrencyChanged(currency),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? (currency == 'NGN' ? secondary : Colors.black)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: AppText.body(
          currency,
          color: isSelected ? Colors.white : black,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
