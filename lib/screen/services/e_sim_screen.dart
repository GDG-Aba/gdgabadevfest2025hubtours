import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/data_type_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ESimScreen extends StatefulWidget {
  const ESimScreen({super.key});

  @override
  State<ESimScreen> createState() => _ESimScreenState();
}

class _ESimScreenState extends State<ESimScreen> {
  int selectedNetwork = 0;
  String? selectedDataType;
  int? selectedPlanIndex;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  void _showDataTypeBottomSheet() {
    DataTypeBottomSheet.show(
      context: context,
      selectedDataType: selectedDataType,
      onDataTypeSelected: (dataType) {
        setState(() {
          selectedDataType = dataType;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    void _showComingSoonPopup() {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              "Coming Soon",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(
              "This feature is not active currently. Please check back soon!",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "E-sim"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30),
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Image.asset(flagLogo, height: 80),
                      SizedBox(height: 5),
                      AppText.body(
                        "Nigeria",
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 40.h),
              AppText.body(
                "Choose package",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showDataTypeBottomSheet,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          selectedDataType != null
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
                          selectedDataType ?? "Choose package",
                          fontSize: 14.sp,
                          color:
                              selectedDataType != null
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
                "Amount",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                hint: "Enter amount",
              ),
              SizedBox(height: 40.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Pay",
                  onTap: () {
                    _showComingSoonPopup();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
