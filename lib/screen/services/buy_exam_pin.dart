import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/data_type_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BuyExamPinScreen extends StatefulWidget {
  const BuyExamPinScreen({super.key});

  @override
  State<BuyExamPinScreen> createState() => _BuyExamPinScreenState();
}

class _BuyExamPinScreenState extends State<BuyExamPinScreen> {
  String? selectedExamType;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  void _showPaymentMethodBottomSheet() {
    DataTypeBottomSheet.show(
      context: context,
      selectedDataType: selectedExamType,
      onDataTypeSelected: (paymentMethod) {
        setState(() {
          selectedExamType = paymentMethod;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Buy Exam Pin"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              AppText.body(
                "Exam Type",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showPaymentMethodBottomSheet,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          selectedExamType != null
                              ? secondary.withOpacity(.5)
                              : black,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText.body(
                          selectedExamType ?? "Select Payment Method",
                          fontSize: 14.sp,
                          color:
                              selectedExamType != null
                                  ? black
                                  : Colors.grey[600]!,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: black),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              AppText.body(
                "Quantity",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                hint: "Enter Quantity",
              ),
              SizedBox(height: 20.h),
              AppText.body(
                "Amount",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  child: Container(
                    width: 30.w,
                    height: 30.h,
                    decoration: BoxDecoration(
                      color: primaryLight,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(child: AppText.amount("₦", color: white)),
                  ),
                ),
                controller: amountController,
                keyboardType:
                    TextInputType.number, // Changed from phone to number
                hint: "Enter Amount",
              ),

              SizedBox(height: 20.h),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(title: "Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
