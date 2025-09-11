import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/utils/text.dart';

class DataTypeBottomSheet extends StatelessWidget {
  final String? selectedDataType;
  final Function(String) onDataTypeSelected;

  const DataTypeBottomSheet({
    super.key,
    required this.selectedDataType,
    required this.onDataTypeSelected,
  });

  static final List<String> dataTypes = [
    "CG Data",
    "Direct Data",
    "Corporate Gifting",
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
            "Select Data Type",
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 20.h),

          // Data type options
          ...dataTypes.map((dataType) {
            final bool isSelected = selectedDataType == dataType;
            return GestureDetector(
              onTap: () {
                onDataTypeSelected(dataType);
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
                        dataType,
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
    String? selectedDataType,
    required Function(String) onDataTypeSelected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DataTypeBottomSheet(
            selectedDataType: selectedDataType,
            onDataTypeSelected: onDataTypeSelected,
          ),
    );
  }
}
