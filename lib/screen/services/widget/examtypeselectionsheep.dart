import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart'; // Added for context/flexibility
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/exam_provider/examdataoptionmodel.dart';
import 'package:maxplug/utils/text.dart';

// Changed to ConsumerWidget for consistency with your existing setup
class DataTypeBottomSheet extends ConsumerWidget {
  final ExamDataOption? selectedOption; // Updated type
  final Function(ExamDataOption) onOptionSelected; // Updated signature
  final List<ExamDataOption> options; // New field to pass the data

  const DataTypeBottomSheet({
    super.key,
    required this.selectedOption,
    required this.onOptionSelected,
    required this.options,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            "Select Exam Type", // Updated title for clarity
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: 20.h),

          // Exam type options
          ...options.map((option) {
            final bool isSelected =
                selectedOption?.id == option.id; // Compare by ID
            return GestureDetector(
              onTap: () {
                onOptionSelected(option); // Pass the ExamDataOption object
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            option.name, // Display the exam name
                            fontSize: 16.sp,
                            color: isSelected ? primary : black,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                          SizedBox(height: 4.h),
                          AppText.body(
                            "Price: ₦${option.price.toStringAsFixed(2)} ${option.discount}", // Display price and discount
                            fontSize: 12.sp,
                            color: isSelected ? primary : Colors.grey.shade600,
                            fontWeight: FontWeight.normal,
                          ),
                        ],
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

  // Updated static show method
  static Future<ExamDataOption?> show({
    required BuildContext context,
    ExamDataOption? selectedOption, // Updated type
    required List<ExamDataOption> options, // New parameter
    required Function(ExamDataOption) onOptionSelected, // Updated signature
  }) {
    return showModalBottomSheet<ExamDataOption>(
      // Return type is now ExamDataOption
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DataTypeBottomSheet(
            selectedOption: selectedOption,
            onOptionSelected: onOptionSelected,
            options: options,
          ),
    );
  }
}
