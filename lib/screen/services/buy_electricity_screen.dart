import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/electricity_provider/electricity_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/services/widget/electricity_selection_sheets.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class BuyElectricityScreen extends ConsumerStatefulWidget {
  const BuyElectricityScreen({super.key});

  @override
  ConsumerState<BuyElectricityScreen> createState() =>
      _BuyElectricityScreenState();
}

class _BuyElectricityScreenState extends ConsumerState<BuyElectricityScreen> {
  final TextEditingController meterController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  ElectricityProvider? selectedProvider;
  ServiceType? selectedServiceType;
  Map<String, dynamic>? verificationData;

  bool isLoadingProviders = true;
  bool isVerifyingMeter = false;
  bool isProcessing = false;
  bool isMeterVerified = false;

  List<ElectricityProvider> availableProviders = [];

  // Suggested amounts
  final List<int> suggestedAmounts = [500, 1000, 2000, 5000, 10000];
  int? selectedSuggestedAmount;

  @override
  void initState() {
    super.initState();
    _fetchElectricityProviders();
  }

  Future<void> _fetchElectricityProviders() async {
    setState(() {
      isLoadingProviders = true;
    });

    try {
      final dio = ref.read(apiServiceProvider);
      final response = await dio.get(
        'https://maxplug.xyz/app/service/get-electricity',
      );

      print('Electricity Providers Response: ${response.data}');

      if (response.data is List) {
        final providers =
            (response.data as List).map((item) {
              final data = Map<String, dynamic>.from(item);
              return ElectricityProvider(
                id: data['id'] ?? 0,
                name: data['name'] ?? '',
                planId: data['planId'] ?? '',
                code: data['abb'] ?? '',
                icon: Icons.electrical_services,
                color: _getProviderColor(data['name'] ?? ''),
              );
            }).toList();

        setState(() {
          availableProviders = providers;
          isLoadingProviders = false;
        });
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      print('Error fetching electricity providers: $e');
      setState(() {
        isLoadingProviders = false;
      });

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Failed to load electricity providers: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  Color _getProviderColor(String name) {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];
    return colors[name.hashCode % colors.length];
  }

  Future<void> _showProviderSelection() async {
    if (availableProviders.isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Info',
              message: 'No electricity providers available',
              color: Colors.orange,
              icon: Icons.info,
            ),
          );
      return;
    }

    final result = await ElectricityProviderSelection.show(
      context: context,
      providers: availableProviders,
      selectedProvider: selectedProvider,
    );

    if (result != null) {
      setState(() {
        selectedProvider = result;
        // Reset verification when provider changes
        isMeterVerified = false;
        verificationData = null;
      });
    }
  }

  Future<void> _showServiceTypeSelection() async {
    final result = await ServiceTypeSelection.show(
      context: context,
      selectedType: selectedServiceType,
    );

    if (result != null) {
      setState(() {
        selectedServiceType = result;
        // Reset verification when service type changes
        isMeterVerified = false;
        verificationData = null;
      });
    }
  }

  Future<void> _verifyMeter() async {
    if (selectedProvider == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Please select a provider first',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (selectedServiceType == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Please select service type (Prepaid/Postpaid)',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (meterController.text.trim().isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Please enter meter number',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() {
      isVerifyingMeter = true;
      isMeterVerified = false;
      verificationData = null;
    });

    try {
      final dio = ref.read(apiServiceProvider);
      final response = await dio.post(
        'https://maxplug.xyz/app/service/verify-electricity',
        data: {
          "provider": selectedProvider!.id.toString(),
          "type": selectedServiceType!.name.toLowerCase(),
          "meter": meterController.text.trim(),
        },
      );

      print('Meter Verification Response: ${response.data}');

      setState(() {
        isVerifyingMeter = false;
      });

      if (response.data != null && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data);

        // Check if verification was successful
        if (data.containsKey('customer') || data.containsKey('address')) {
          setState(() {
            isMeterVerified = true;
            verificationData = data;
          });

          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Meter Verified ✅',
                  message:
                      'Meter verified successfully. You can now proceed to purchase.',
                  color: Colors.green,
                  icon: Icons.check_circle,
                ),
              );
        } else {
          // Show error message from response
          final errorMessage = data['message'] ?? 'Meter verification failed';
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Verification Failed',
                  message: errorMessage,
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        }
      }
    } on DioException catch (e) {
      print('DioException during verification: ${e.response?.data}');

      setState(() {
        isVerifyingMeter = false;
      });

      String errorMessage = 'Failed to verify meter';
      if (e.response?.data != null && e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? errorMessage;
      }

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Verification Failed',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      print('Error verifying meter: $e');

      setState(() {
        isVerifyingMeter = false;
      });

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'An unexpected error occurred: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  Future<void> _processPurchase() async {
    if (!isMeterVerified) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Please verify meter number first',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (amountController.text.trim().isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Please enter amount',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final amount = int.tryParse(amountController.text.trim());
    if (amount == null || amount < 100) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Please enter a valid amount (minimum ₦100)',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // Show PIN dialog
    String? pin = await PinKeypad.show(
      context,
      title: 'Confirm Purchase',
      subtitle: 'Enter your 4-digit PIN to complete the transaction',
      accentColor: primary,
    );

    if (pin == null || pin.isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Cancelled',
              message: 'Transaction cancelled',
              color: Colors.orange,
              icon: Icons.info,
            ),
          );
      return;
    }

    setState(() {
      isProcessing = true;
    });

    try {
      final dio = ref.read(apiServiceProvider);
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: {
          "provider": selectedProvider!.id.toString(),
          "type": selectedServiceType!.name.toLowerCase(),
          "meter": meterController.text.trim(),
          "amount": amount,
          "service": "electricity",
          "pin": pin,
        },
      );

      print('Purchase Response: ${response.data}');

      setState(() {
        isProcessing = false;
      });

      if (response.data != null) {
        final data =
            response.data is Map
                ? Map<String, dynamic>.from(response.data)
                : <String, dynamic>{};

        final message = data['message'] ?? 'Electricity purchase successful!';
        final status = data['status'] ?? 'success';

        if (status == 'success' || response.statusCode == 200) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Success! ✅',
                  message: message,
                  color: Colors.green,
                  icon: Icons.check_circle,
                ),
              );

          // Show detailed success dialog
          _showSuccessDialog(data);

          // Reset form
          setState(() {
            meterController.clear();
            amountController.clear();
            selectedProvider = null;
            selectedServiceType = null;
            verificationData = null;
            isMeterVerified = false;
            selectedSuggestedAmount = null;
          });
        } else {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Transaction Failed',
                  message: message,
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        }
      }
    } on DioException catch (e) {
      print('DioException during purchase: ${e.response?.data}');

      setState(() {
        isProcessing = false;
      });

      String errorMessage = 'Failed to complete purchase';
      if (e.response?.data != null && e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? errorMessage;
      }

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Purchase Failed',
              message: errorMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      print('Error processing purchase: $e');

      setState(() {
        isProcessing = false;
      });

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'An unexpected error occurred: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  void _showSuccessDialog(Map<String, dynamic> data) {
    // Determine status - check both 'status' and 'Status' fields
    final status =
        (data['status'] ?? data['Status'] ?? 'unknown')
            .toString()
            .toLowerCase();
    final isSuccess = status == 'success';

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  isSuccess ? Icons.check_circle : Icons.error,
                  color: isSuccess ? Colors.green : Colors.red,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isSuccess ? "Purchase Successful" : "Purchase Failed",
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isSuccess ? Colors.green : Colors.red).withOpacity(
                      0.1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Transaction Details",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 12),

                      // Status
                      if (data['status'] != null || data['Status'] != null)
                        _buildDetailItem("Status", status.toUpperCase()),

                      // Message
                      if (data['message'] != null)
                        _buildDetailItem("Message", data['message'].toString()),

                      // Amount
                      if (data['amount'] != null)
                        _buildDetailItem("Amount", "₦${data['amount']}"),

                      // Response (API response or error details)
                      if (data['response'] != null)
                        _buildDetailItem(
                          "Response",
                          data['response'].toString(),
                        ),

                      // Meter Type
                      if (data['meter_type'] != null)
                        _buildDetailItem(
                          "Meter Type",
                          data['meter_type'].toString().toUpperCase(),
                        ),

                      // Meter Number
                      if (data['meter_number'] != null)
                        _buildDetailItem(
                          "Meter Number",
                          data['meter_number'].toString(),
                        ),

                      // Token (if available and successful)
                      if (data['token'] != null &&
                          data['token'].toString() != 'null')
                        _buildDetailItem("Token", data['token'].toString()),

                      // Units (if available)
                      if (data['units'] != null)
                        _buildDetailItem("Units", data['units'].toString()),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Close", style: TextStyle(color: primary)),
              ),
            ],
          ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13.sp,
              color: Colors.grey.shade700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 13.sp, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  void _onSuggestedAmountTapped(int amount) {
    setState(() {
      selectedSuggestedAmount = amount;
      amountController.text = amount.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          appBar: CustomAppbar(title: "Electricity"),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child:
                    isLoadingProviders
                        ? Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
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
                                placeholder:
                                    "Select Service Type (Prepaid/Postpaid)",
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
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField2(
                                      controller: meterController,
                                      keyboardType: TextInputType.number,
                                      hint: "Enter meter number",
                                      formatter: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: AppButton.primary(
                                      title:
                                          isVerifyingMeter ? "..." : "Verify",
                                      onTap:
                                          isVerifyingMeter
                                              ? null
                                              : _verifyMeter,
                                    ),
                                  ),
                                ],
                              ),

                              // Verification Result
                              if (verificationData != null &&
                                  isMeterVerified) ...[
                                SizedBox(height: 16.h),
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.green.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 20,
                                          ),
                                          SizedBox(width: 8),
                                          AppText.body(
                                            "Meter Verified",
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.green.shade700,
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 12),
                                      if (verificationData!['customer'] != null)
                                        _buildVerificationRow(
                                          "Customer",
                                          verificationData!['customer']
                                              .toString(),
                                          Icons.person,
                                        ),
                                      if (verificationData!['address'] != null)
                                        _buildVerificationRow(
                                          "Address",
                                          verificationData!['address']
                                              .toString(),
                                          Icons.location_on,
                                        ),
                                      if (verificationData!['meter'] != null)
                                        _buildVerificationRow(
                                          "Meter",
                                          verificationData!['meter'].toString(),
                                          Icons.electric_meter,
                                        ),
                                    ],
                                  ),
                                ),
                              ],

                              SizedBox(height: 20.h),

                              // Amount Section (only show if meter is verified)
                              if (isMeterVerified) ...[
                                AppText.body(
                                  "Select Amount",
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                SizedBox(height: 12.h),

                                // Suggested Amounts
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children:
                                      suggestedAmounts.map((amount) {
                                        final isSelected =
                                            selectedSuggestedAmount == amount;
                                        return GestureDetector(
                                          onTap:
                                              () => _onSuggestedAmountTapped(
                                                amount,
                                              ),
                                          child: AnimatedContainer(
                                            duration: Duration(
                                              milliseconds: 200,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  isSelected
                                                      ? primary
                                                      : Colors.grey.withOpacity(
                                                        0.1,
                                                      ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color:
                                                    isSelected
                                                        ? primary
                                                        : Colors.grey.shade300,
                                              ),
                                            ),
                                            child: Text(
                                              "₦${amount.toString()}",
                                              style: TextStyle(
                                                color:
                                                    isSelected
                                                        ? Colors.white
                                                        : black,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14.sp,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                ),

                                SizedBox(height: 16.h),
                                AppText.body(
                                  "Or Enter Custom Amount",
                                  fontSize: 13.sp,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(height: 8),
                                AppTextField2(
                                  controller: amountController,
                                  keyboardType: TextInputType.number,
                                  hint: "Enter amount (min. ₦100)",
                                  prefix: AppText.body("₦ "),
                                  formatter: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                ),
                              ],

                              SizedBox(height: 20.h),

                              // Purchase Summary
                              if (selectedProvider != null ||
                                  selectedServiceType != null)
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: secondary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: secondary.withOpacity(0.2),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText.body(
                                        "Purchase Summary",
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        color: primary,
                                      ),
                                      SizedBox(height: 12),
                                      if (selectedProvider != null)
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.electrical_services,
                                              color: selectedProvider!.color,
                                              size: 16,
                                            ),
                                            SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                "Provider: ${selectedProvider!.name}",
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (selectedServiceType != null) ...[
                                        SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              selectedServiceType!.icon,
                                              color: secondary,
                                              size: 16,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              "Type: ${selectedServiceType!.name}",
                                              style: TextStyle(fontSize: 14.sp),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (isMeterVerified) ...[
                                        SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: Colors.green,
                                              size: 16,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              "Meter: ${meterController.text} (Verified)",
                                              style: TextStyle(fontSize: 14.sp),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (amountController.text.isNotEmpty) ...[
                                        SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.payments,
                                              color: secondary,
                                              size: 16,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              "Amount: ₦${amountController.text}",
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                              SizedBox(height: 40.h),

                              // Purchase Button
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: AppButton.primary(
                                  title:
                                      isProcessing
                                          ? "Processing..."
                                          : "Purchase Token",
                                  onTap:
                                      (isProcessing || !isMeterVerified)
                                          ? null
                                          : _processPurchase,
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
        ),
        if (isProcessing || isVerifyingMeter)
          IgnorePointer(
            child: Opacity(
              opacity: 0.6,
              child: ModalBarrier(dismissible: false, color: Colors.black),
            ),
          ),
        if (isProcessing || isVerifyingMeter)
          Center(child: CircularProgressIndicator()),
      ],
    );
  }

  Widget _buildVerificationRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green.shade700, size: 16),
          SizedBox(width: 8),
          Text(
            "$label: ",
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    meterController.dispose();
    amountController.dispose();
    super.dispose();
  }
}
