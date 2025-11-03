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

  @override
  void dispose() {
    meterController.dispose();
    amountController.dispose();
    super.dispose();
  }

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
              title: 'Error! ⚠️',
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
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Processing request..."),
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

      // Dismiss loading dialog if meter verification fails
      if (verifyResponse['status'] != 'success') {
        // Dismiss the loading dialog
        Navigator.pop(context);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Verification Failed ❌',
                message:
                    verifyResponse['message'] ?? 'Meter verification failed',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        // Throw an exception to stop further execution if verification fails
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
              title: const Text("Purchase Result ✅"),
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
      // Dismiss the loading dialog
      Navigator.pop(context);

      String errorMessage =
          "An unknown network error occurred. Please check your connection.";

      if (e.response != null && e.response!.data is Map) {
        final Map<String, dynamic> responseData = e.response!.data;

        // Try to get the main message field
        if (responseData.containsKey('message') &&
            responseData['message'] is String) {
          errorMessage = responseData['message'];
        }

        // Check for specific 'errors' dictionary (for validation failures)
        if (responseData.containsKey('errors') &&
            responseData['errors'] is Map) {
          final Map<String, dynamic> errors = responseData['errors'];

          // Combine specific field error messages
          if (errors.isNotEmpty) {
            final List<String> errorMessages = [];
            errors.forEach((key, value) {
              if (value is List && value.isNotEmpty) {
                // Format: FIELD_NAME: Error message
                errorMessages.add("${key.toUpperCase()}: ${value.join(' ')}");
              }
            });

            // If we have specific field errors, use them.
            if (errorMessages.isNotEmpty) {
              // Prepend the main message if it's descriptive (e.g., "Validation failed")
              if (responseData['message'] != null &&
                  responseData['message'].toString().toLowerCase().contains(
                    'validation',
                  )) {
                errorMessage =
                    "${responseData['message']}\n${errorMessages.join('\n')}";
              } else {
                errorMessage = errorMessages.join('\n');
              }
            }
          }
        }
      }

      // Show the extracted error message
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
      // Dismiss the loading dialog
      Navigator.pop(context);

      // Handle non-Dio, general exceptions (like the one thrown if verification fails)
      print(e.toString());
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'An unexpected error occurred: ${e.toString()}',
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
      appBar: const CustomAppbar(title: "Electricity"),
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

                  // Amount Input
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
                                const Icon(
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
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }
}

// NOTE: The ElectricitySelectionButton, ElectricityProvider, and ServiceType 
// classes are assumed to be defined in your project elsewhere (e.g., in 
// 'package:maxplug/screen/services/widget/electricity_selection_sheets.dart').
// They are not included here as they were not part of the required change.