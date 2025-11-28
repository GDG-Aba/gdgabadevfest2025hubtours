// ignore_for_file: await_only_futures

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/airtime_data_provider/network_provider.dart';
import 'package:maxplug/controller/airtime_data_provider/purchase_notifier.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class BuyDataScreen extends ConsumerStatefulWidget {
  const BuyDataScreen({super.key});

  @override
  ConsumerState<BuyDataScreen> createState() => _BuyDataScreenState();
}

class _BuyDataScreenState extends ConsumerState<BuyDataScreen> {
  final TextEditingController phoneController = TextEditingController();

  int? selectedNetworkIndex;
  String? detectedNetworkName;
  String? selectedDataType;
  Map<String, dynamic>? selectedDataPlan;

  List<String> availableDataTypes = [];
  List<Map<String, dynamic>> availableDataPlans = [];

  bool isLoadingTypes = false;
  bool isLoadingPlans = false;
  bool hasDetectedNetwork = false;

  @override
  void initState() {
    super.initState();
    phoneController.addListener(_onPhoneNumberChanged);
  }

  void _onPhoneNumberChanged() {
    final phone = phoneController.text.trim();
    if (phone.length >= 4 && !hasDetectedNetwork) {
      _detectNetwork(phone);
    } else if (phone.length < 4) {
      setState(() {
        selectedNetworkIndex = null;
        detectedNetworkName = null;
        hasDetectedNetwork = false;
        selectedDataType = null;
        selectedDataPlan = null;
        availableDataTypes = [];
        availableDataPlans = [];
      });
    }
  }

  Future<void> _detectNetwork(String phone) async {
    final asyncNetworks = ref.read(getNetworksProvider);

    await asyncNetworks.when(
      data: (networks) {
        final prefix = phone.substring(0, 4);

        for (int i = 0; i < networks.length; i++) {
          final network = networks[i];
          final prefixes = network.prefix.split('|');

          if (prefixes.contains(prefix)) {
            setState(() {
              selectedNetworkIndex = i;
              detectedNetworkName = network.network;
              hasDetectedNetwork = true;
            });

            // Auto-fetch data types after network detection
            _fetchDataTypes(network.network);
            break;
          }
        }

        if (selectedNetworkIndex == null) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Network Detection',
                  message:
                      'Could not detect network from phone number. Please select manually.',
                  color: Colors.orange,
                  icon: Icons.info,
                ),
              );
        }
      },
      loading: () {},
      error: (error, stack) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error',
                message: 'Failed to load networks: $error',
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      },
    );
  }

  Future<void> _fetchDataTypes(String network) async {
    setState(() {
      isLoadingTypes = true;
      selectedDataType = null;
      selectedDataPlan = null;
      availableDataPlans = [];
    });

    try {
      final dio = ref.read(apiServiceProvider);
      final response = await dio.get(
        'https://maxplug.xyz/app/service/get-types/$network',
      );

      print('Data Types Response: ${response.data}');

      if (response.data is List) {
        setState(() {
          availableDataTypes = List<String>.from(response.data);
          isLoadingTypes = false;
        });
      } else {
        throw Exception('Invalid response format for data types');
      }
    } catch (e) {
      print('Error fetching data types: $e');
      setState(() {
        isLoadingTypes = false;
      });
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Failed to load data types: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  Future<void> _fetchDataPlans(String network, String type) async {
    print('_fetchDataPlans CALLED');
    setState(() {
      isLoadingPlans = true;
      selectedDataPlan = null;
    });

    try {
      final dio = ref.read(apiServiceProvider);
      final response = await dio.get(
        'https://maxplug.xyz/app/service/get-plans/$network/$type',
      );

      print('Data Plans Response: ${response.data}');

      if (response.data is List) {
        final allPlans = List<Map<String, dynamic>>.from(
          response.data.map((item) => Map<String, dynamic>.from(item)),
        );

        // Filter plans by selected type
        final filteredPlans =
            allPlans
                .where(
                  (plan) =>
                      plan['type']?.toString().toUpperCase() ==
                      type.toUpperCase(),
                )
                .toList();

        setState(() {
          availableDataPlans = filteredPlans;
          isLoadingPlans = false;
        });

        if (filteredPlans.isEmpty) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Info',
                  message: 'No plans available for $type',
                  color: Colors.orange,
                  icon: Icons.info,
                ),
              );
        }
      } else {
        throw Exception('Invalid response format for data plans');
      }
    } catch (e) {
      print('Error fetching data plans: $e');
      setState(() {
        isLoadingPlans = false;
      });
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error',
              message: 'Failed to load data plans: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  void _onNetworkManuallySelected(int index, String networkName) {
    setState(() {
      selectedNetworkIndex = index;
      detectedNetworkName = networkName;
      hasDetectedNetwork = true;
      selectedDataType = null;
      selectedDataPlan = null;
      availableDataPlans = [];
    });
    _fetchDataTypes(networkName);
  }

  void _onDataTypeSelected(String? type) {
    if (type != null && detectedNetworkName != null) {
      setState(() {
        selectedDataType = type;
      });
      print('detectedNetworkName');
      print(detectedNetworkName);
      print('type');
      print(type);
      _fetchDataPlans(detectedNetworkName!, type);
    }
  }

  void _onDataPlanSelected(Map<String, dynamic> plan) {
    setState(() {
      selectedDataPlan = plan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncNetworks = ref.watch(getNetworksProvider);
    final purchaseState = ref.watch(purchaseNotifierProvider);

    ref.listen<PurchaseState>(purchaseNotifierProvider, (previous, next) {
      next.when(
        initial: () {},
        loading: () {},
        success: (message) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Success!',
                  message: message,
                  color: Colors.green,
                  icon: Icons.check_box,
                ),
              );
          // Reset form after successful purchase
          setState(() {
            phoneController.clear();
            selectedNetworkIndex = null;
            detectedNetworkName = null;
            hasDetectedNetwork = false;
            selectedDataType = null;
            selectedDataPlan = null;
            availableDataTypes = [];
            availableDataPlans = [];
          });
        },
        error: (message) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Error!',
                  message: message,
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        },
      );
    });

    final isProcessing = purchaseState.when(
      initial: () => false,
      loading: () => true,
      success: (message) => false,
      error: (message) => false,
    );

    return Stack(
      children: [
        Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          appBar: CustomAppbar(title: "Data"),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),

                      // Step 1: Phone Number Input
                      AppText.body(
                        "Mobile Number",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      AppTextField2(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        hint: "Enter mobile number (e.g., 08012345678)",
                        formatter: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                      ),

                      if (hasDetectedNetwork &&
                          detectedNetworkName != null) ...[
                        SizedBox(height: 12.h),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Network detected: $detectedNetworkName',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      SizedBox(height: 20.h),

                      // Step 2: Network Selection (Manual Override)
                      if (phoneController.text.length >= 4) ...[
                        AppText.body(
                          "Select Network ${hasDetectedNetwork ? '(Change if needed)' : ''}",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        const SizedBox(height: 12),
                        asyncNetworks.when(
                          data: (networks) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(networks.length, (index) {
                                final network = networks[index];
                                final bool isSelected =
                                    selectedNetworkIndex == index;

                                return GestureDetector(
                                  onTap:
                                      () => _onNetworkManuallySelected(
                                        index,
                                        network.network,
                                      ),
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 200),
                                    height: 72.h,
                                    width: 72.w,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      // border: Border.all(
                                      //   color:
                                      //       isSelected
                                      //           ? primary
                                      //           : Colors.transparent,
                                      //   width: 2,
                                      // ),
                                    ),
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image.asset(
                                            'assets/images/${network.network.toLowerCase()}.png',
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {
                                              return Container(
                                                color: Colors.grey.shade300,
                                                child: Center(
                                                  child: Text(
                                                    network.network.substring(
                                                      0,
                                                      1,
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 24,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        if (isSelected)
                                          Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: Icon(
                                              Icons.check_circle,
                                              color: primary,
                                              size: 24,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                          loading:
                              () => Center(child: CircularProgressIndicator()),
                          error:
                              (error, stack) => Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Error loading networks: $error',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                        ),
                        SizedBox(height: 20.h),
                      ],

                      // Step 3: Data Type Selection
                      if (hasDetectedNetwork &&
                          availableDataTypes.isNotEmpty) ...[
                        AppText.body(
                          "Data Type",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedDataType,
                              hint: Text('Select data type'),
                              isExpanded: true,
                              items:
                                  availableDataTypes.map((type) {
                                    return DropdownMenuItem(
                                      value: type,
                                      child: Text(type),
                                    );
                                  }).toList(),
                              onChanged: _onDataTypeSelected,
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                      ],

                      if (isLoadingTypes)
                        Center(child: CircularProgressIndicator()),

                      // Step 4: Data Plans Grid
                      if (selectedDataType != null && !isLoadingPlans) ...[
                        AppText.body(
                          "Select Data Plan",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 12.h),

                        if (availableDataPlans.isEmpty)
                          Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.data_usage,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                SizedBox(height: 12),
                                AppText.body(
                                  "No plans available for this data type",
                                  fontSize: 14.sp,
                                  color: Colors.grey.shade600,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: availableDataPlans.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 1.3,
                                ),
                            itemBuilder: (context, index) {
                              final plan = availableDataPlans[index];
                              final bool isSelected =
                                  selectedDataPlan?['id'] == plan['id'];

                              return GestureDetector(
                                onTap: () => _onDataPlanSelected(plan),
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 200),
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? primary.withOpacity(.1)
                                            : Colors.grey.withOpacity(.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color:
                                          isSelected
                                              ? primary
                                              : Colors.grey.withOpacity(.4),
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppText.body(
                                        plan['datasize'] ?? '',
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? primary : black,
                                        textAlign: TextAlign.center,
                                        fontSize: 16.sp,
                                      ),
                                      SizedBox(height: 2),
                                      AppText.body(
                                        '${plan['day'] ?? ''} days',
                                        fontSize: 12.sp,
                                        color: Colors.grey.shade600,
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 6),
                                      AppText.amount(
                                        '₦${plan['price']}',
                                        color: isSelected ? primary : black,
                                        fontWeight:
                                            isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                        fontSize: 14.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                      ],

                      if (isLoadingPlans)
                        Center(child: CircularProgressIndicator()),

                      // Purchase Summary
                      if (selectedDataPlan != null) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: primary.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  AppText.body(
                                    "Purchase Summary",
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildDetailRow(
                                "Network",
                                detectedNetworkName ?? '',
                                Icons.network_cell,
                              ),
                              _buildDetailRow(
                                "Phone",
                                phoneController.text,
                                Icons.phone,
                              ),
                              _buildDetailRow(
                                "Data Type",
                                selectedDataType ?? '',
                                Icons.category,
                              ),
                              _buildDetailRow(
                                "Data Size",
                                selectedDataPlan!['datasize'] ?? '',
                                Icons.data_usage,
                              ),
                              _buildDetailRow(
                                "Validity",
                                '${selectedDataPlan!['day']} days',
                                Icons.access_time,
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  AppText.body(
                                    "Total Amount",
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  AppText.amount(
                                    "₦${selectedDataPlan!['price']}",
                                    color: primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18.sp,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 40),

                      // Purchase Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AppButton.primary(
                          title: "Purchase Data",
                          onTap:
                              selectedDataPlan != null
                                  ? () async {
                                    String? pin = await PinKeypad.show(
                                      context,
                                      title: 'Secure Access',
                                      subtitle:
                                          'Please enter your 4-digit PIN to continue',
                                      accentColor: primary,
                                    );

                                    if (pin == null || pin.isEmpty) {
                                      ref
                                          .read(
                                            notificationNotifierProvider
                                                .notifier,
                                          )
                                          .show(
                                            NotificationData(
                                              title: 'Error!',
                                              message:
                                                  "PIN not entered. Transaction aborted.",
                                              color: Colors.red,
                                              icon: Icons.error,
                                            ),
                                          );
                                      return;
                                    }

                                    final requestBody = {
                                      "network": detectedNetworkName,
                                      "type": selectedDataType,
                                      "plan": selectedDataPlan!['id'],
                                      "phone": phoneController.text,
                                      "service": "data",
                                      "pin": pin,
                                    };

                                    print(
                                      'Purchase Request Body: $requestBody',
                                    );

                                    ref
                                        .read(purchaseNotifierProvider.notifier)
                                        .processTransaction(requestBody);
                                  }
                                  : null,
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              const NotificationTab(),
            ],
          ),
        ),
        if (isProcessing)
          const IgnorePointer(
            child: Opacity(
              opacity: 0.6,
              child: ModalBarrier(dismissible: false, color: Colors.black),
            ),
          ),
        if (isProcessing) const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: primary.withOpacity(0.7), size: 16),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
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
    phoneController.removeListener(_onPhoneNumberChanged);
    phoneController.dispose();
    super.dispose();
  }
}
