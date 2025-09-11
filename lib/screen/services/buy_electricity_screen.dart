import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/electricity_selection_sheets.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BuyElectricityScreen extends StatefulWidget {
  const BuyElectricityScreen({super.key});

  @override
  State<BuyElectricityScreen> createState() => _BuyElectricityScreenState();
}

class _BuyElectricityScreenState extends State<BuyElectricityScreen> {
  ElectricityProvider? selectedProvider;
  ServiceType? selectedServiceType;
  final TextEditingController meterController = TextEditingController();

  void _showProviderSelection() async {
    final result = await ElectricityProviderSelection.show(
      context: context,
      selectedProvider: selectedProvider,
    );

    if (result != null) {
      setState(() {
        selectedProvider = result;
      });
    }
  }

  void _showServiceTypeSelection() async {
    final result = await ServiceTypeSelection.show(
      context: context,
      selectedType: selectedServiceType,
    );

    if (result != null) {
      setState(() {
        selectedServiceType = result;
      });
    }
  }

  bool _isFormValid() {
    return selectedProvider != null &&
        selectedServiceType != null &&
        meterController.text.trim().isNotEmpty;
  }

  void _handleContinue() {
    if (_isFormValid()) {
      // Handle continue action
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Electricity Purchase"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Provider: ${selectedProvider!.name}"),
                  Text("Service Type: ${selectedServiceType!.name}"),
                  Text("Meter Number: ${meterController.text}"),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                ),
              ],
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Electricity"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Service Provider Selection
              ElectricitySelectionButton(
                label: "Service Provider",
                selectedValue: selectedProvider?.name,
                placeholder: "Select Service Provider",
                onTap: _showProviderSelection,
              ),

              SizedBox(height: 20.h),

              // Service Type Selection
              ElectricitySelectionButton(
                label: "Service Type",
                selectedValue: selectedServiceType?.name,
                placeholder: "Select Service Type",
                onTap: _showServiceTypeSelection,
              ),

              SizedBox(height: 20.h),

              // Meter Number Input
              AppText.body(
                "Meter Number",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: meterController,
                keyboardType: TextInputType.number,
                hint: "Enter meter number",
              ),

              SizedBox(height: 20.h),

              // Selection Summary (shows when items are selected)
              if (selectedProvider != null || selectedServiceType != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: secondary.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        "Selection Summary",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                      const SizedBox(height: 8),
                      if (selectedProvider != null)
                        Row(
                          children: [
                            Icon(
                              Icons.electrical_services,
                              color: selectedProvider!.color,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Provider: ${selectedProvider!.name}",
                                style: TextStyle(fontSize: 14.sp),
                              ),
                            ),
                          ],
                        ),
                      if (selectedServiceType != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              selectedServiceType!.icon,
                              color: secondary,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Type: ${selectedServiceType!.name}",
                                style: TextStyle(fontSize: 14.sp),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (meterController.text.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.electric_meter,
                              color: secondary,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Meter: ${meterController.text}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

              // Continue Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap: _isFormValid() ? _handleContinue : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    meterController.dispose();
    super.dispose();
  }
}
