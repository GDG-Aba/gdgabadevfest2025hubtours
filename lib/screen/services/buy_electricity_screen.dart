import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/electricity_provider/electricity_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/services/widget/electricity_selection_sheets.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BuyElectricityScreen extends ConsumerStatefulWidget {
  const BuyElectricityScreen({super.key});

  @override
  ConsumerState<BuyElectricityScreen> createState() =>
      _BuyElectricityScreenState();
}

class _BuyElectricityScreenState extends ConsumerState<BuyElectricityScreen> {
  ElectricityProvider? selectedProvider;
  ServiceType? selectedServiceType;
  final TextEditingController meterController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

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
        amountController.text.trim().isNotEmpty &&
        meterController.text.trim().isNotEmpty;
  }

  void _handleContinue() async {
    // 1. Check for valid parameters
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message:
                  "Please select a provider, service type, enter meter number and amount.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // Show a loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Processing your request..."),
            ],
          ),
        );
      },
    );

    try {
      final electricityNotifier = ref.read(
        electricityNotifierProvider.notifier,
      );

      // 2. First API call: Verify the meter number
      final verifyResponse = await electricityNotifier.verifyMeter(
        providerId: selectedProvider!.id.toString(),
        type: selectedServiceType!.name,
        meterNumber: meterController.text.trim(),
      );

      // Optional: Check the verification response for a success status
      if (verifyResponse['status'] != 'success') {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message:
                    verifyResponse['message'] ?? 'Meter verification failed',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        throw Exception(
          verifyResponse['message'] ?? 'Meter verification failed.',
        );
      }

      // 3. Second API call: Process the purchase
      final processResponse = await electricityNotifier.processPurchase(
        providerId: selectedProvider!.planId,
        type: selectedServiceType!.name,
        meterNumber: meterController.text.trim(),
        amount:
            amountController.text.trim().isNotEmpty
                ? int.parse(amountController.text.trim())
                : 0,
        service: "electricity",
      );

      // Dismiss the loading dialog
      Navigator.pop(context);

      // Show the final result in a new dialog
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Purchase Result"),
              content: Text(
                processResponse['message'] ??
                    "Electricity purchase successful!",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                ),
              ],
            ),
      );
    } on DioException catch (e) {
      Navigator.pop(context);
      String errorMessage = "An unknown network error occurred.";
      if (e.response != null) {
        print(e.response);
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: e.response!.data['message'] ?? errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        // errorMessage = e.response!.data['message'] ?? errorMessage;
      }
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      Navigator.pop(context);
      print(e.toString());
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'An erro occured while verifying your meter number.',
              // message: e.toString(),
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Electricity"),
      body: Stack(
        children: [
          Padding(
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

                  // Meter Number Input
                  AppText.body(
                    "Amount",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    hint: "Enter token amount",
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
                      onTap: _handleContinue,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    meterController.dispose();
    super.dispose();
  }
}
