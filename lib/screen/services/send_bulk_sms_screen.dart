import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/data_type_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class SendBulkSmsScreen extends StatefulWidget {
  const SendBulkSmsScreen({super.key});

  @override
  State<SendBulkSmsScreen> createState() => _SendBulkSmsScreenState();
}

class _SendBulkSmsScreenState extends State<SendBulkSmsScreen> {
  String? selectedSubject;
  final TextEditingController senderController = TextEditingController();
  final TextEditingController bulkNumbersController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  int get bulkNumbersCount {
    if (bulkNumbersController.text.isEmpty) return 0;
    final numbers =
        bulkNumbersController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
    return numbers.length;
  }

  int get messageWordCount {
    if (messageController.text.isEmpty) return 0;
    final words =
        messageController.text
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .toList();
    return words.length;
  }

  int get totalCost {
    if (bulkNumbersCount == 0 || messageWordCount == 0) return 0;
    final pricePerNumber = messageWordCount <= 30 ? 10 : 15;
    return bulkNumbersCount * pricePerNumber;
  }

  void _showSubjectBottomSheet() {
    DataTypeBottomSheet.show(
      context: context,
      selectedDataType: selectedSubject,
      onDataTypeSelected: (subject) {
        setState(() {
          selectedSubject = subject;
        });
      },
    );
  }

  void _showComingSoonPopup() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Coming Soon",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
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

  @override
  void initState() {
    super.initState();
    bulkNumbersController.addListener(() => setState(() {}));
    messageController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    senderController.dispose();
    bulkNumbersController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Send Bulk SMS"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              AppText.body(
                "Subject",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showSubjectBottomSheet,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          selectedSubject != null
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
                          selectedSubject ?? "Select Subject",
                          fontSize: 14.sp,
                          color:
                              selectedSubject != null
                                  ? black
                                  : Colors.grey[600]!,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: black),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20.h),
              AppText.body(
                "Sender",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: senderController,
                keyboardType: TextInputType.text,
                hint: "Enter Sender Name",
              ),

              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.body(
                    "Bulk Numbers",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  AppText.body(
                    "$bulkNumbersCount numbers",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppTextField2(
                maxLines: 4,
                controller: bulkNumbersController,
                keyboardType: TextInputType.number,
                hint: "Enter bulk numbers separated with commas",
                formatter: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                ],
              ),

              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.body(
                    "Message",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  AppText.body(
                    "$messageWordCount words",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppTextField2(
                maxLines: 4,
                controller: messageController,
                keyboardType: TextInputType.text,
                hint: "Enter Message",
              ),

              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.body(
                    "Total Cost",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  AppText.body(
                    "₦$totalCost",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),

              SizedBox(height: 20.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap: _showComingSoonPopup,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
