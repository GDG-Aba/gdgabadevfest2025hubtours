import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

class FrequencyBottomSheet extends StatelessWidget {
  final String? selectedFrequency;
  final Function(String) onFrequencySelected;

  const FrequencyBottomSheet({
    super.key,
    required this.selectedFrequency,
    required this.onFrequencySelected,
  });

  static final List<String> frequencies = [
    "Daily",
    "Weekly",
    "Monthly",
    "Quarterly",
    "Yearly",
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20.h,
        left: 24.w,
        right: 24.w,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 20.h),

          // Title
          AppText.body(
            "Select Frequency",
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 20.h),

          // Frequency options
          ...frequencies.map((frequency) {
            final bool isSelected = selectedFrequency == frequency;
            return GestureDetector(
              onTap: () {
                onFrequencySelected(frequency);
                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                margin: EdgeInsets.only(bottom: 8.h),
                decoration: BoxDecoration(
                  color:
                      isSelected
                          ? secondaryLight.withOpacity(.1)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color:
                        isSelected
                            ? secondary.withOpacity(0.5)
                            : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 16.w),
                    Expanded(
                      child: AppText.body(
                        frequency,
                        fontSize: 16.sp,
                        color: isSelected ? primary : black,
                        fontWeight:
                            isSelected ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check, color: primary, size: 20.sp),
                    SizedBox(width: 16.w),
                  ],
                ),
              ),
            );
          }),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  static Future<String?> show({
    required BuildContext context,
    String? selectedFrequency,
    required Function(String) onFrequencySelected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => FrequencyBottomSheet(
            selectedFrequency: selectedFrequency,
            onFrequencySelected: onFrequencySelected,
          ),
    );
  }
}
