import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/data_type_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class ScheduleOrderScreen extends StatefulWidget {
  const ScheduleOrderScreen({super.key});

  @override
  State<ScheduleOrderScreen> createState() => _ScheduleOrderScreenState();
}

class _ScheduleOrderScreenState extends State<ScheduleOrderScreen> {
  int selectedNetwork = 0;
  String? selectedDataType;
  int? selectedPlanIndex;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  // Date and time variables
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final dateFormatter = DateFormat('dd/MM/yyyy');
  final timeFormatter = DateFormat('HH:mm');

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

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: secondary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: secondary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Widget _buildDateTimeField({
    required String label,
    required String hint,
    required String? value,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(label, fontSize: 15.sp, fontWeight: FontWeight.w500),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: value != null ? secondary.withOpacity(.5) : black,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppText.body(
                    value ?? hint,
                    fontSize: 14.sp,
                    color: value != null ? black : Colors.grey[600]!,
                  ),
                ),
                Icon(icon, color: black, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Schedule Order"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              AppText.body(
                "Service",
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
                          selectedDataType ?? "Select Service",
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
              _buildDateTimeField(
                label: "Date",
                hint: "Select Date",
                value:
                    selectedDate != null
                        ? dateFormatter.format(selectedDate!)
                        : null,
                onTap: _selectDate,
                icon: Icons.calendar_today,
              ),

              SizedBox(height: 20.h),
              _buildDateTimeField(
                label: "Time",
                hint: "Select Time",
                value: selectedTime?.format(context),
                onTap: _selectTime,
                icon: Icons.access_time,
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
