import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/airtime_data_provider/network_provider.dart';
import 'package:maxplug/controller/airtime_data_provider/purchase_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class BuyAirtimeScreen extends ConsumerStatefulWidget {
  const BuyAirtimeScreen({super.key});

  @override
  ConsumerState<BuyAirtimeScreen> createState() => _BuyAirtimeScreenState();
}

class _BuyAirtimeScreenState extends ConsumerState<BuyAirtimeScreen> {
  int selectedNetwork = 0;
  String? selectedDataType;
  String selectedNetworkName = 'MTN';
  int? selectedPlanIndex;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  final List<String> networks = [mtnLogo, airtelLogo, gloLogo, etisalatLogo];

  final List<Map<String, dynamic>> dataPlans = [
    {"price": "₦100", "amount": 100},
    {"price": "₦200", "amount": 200},
    {"price": "₦350", "amount": 350},
    {"price": "₦700", "amount": 700},
    {"price": "₦1050", "amount": 1050},
    {"price": "₦1750", "amount": 1750},
  ];

  void _selectDataPlan(int index) {
    setState(() {
      selectedPlanIndex = index;
      // Auto-fill amount when plan is selected
      amountController.text = dataPlans[index]["amount"].toString();
    });
  }

  // ignore: unused_element
  bool _isFormValid() {
    return selectedDataType != null &&
        phoneController.text.trim().isNotEmpty &&
        selectedPlanIndex != null &&
        amountController.text.trim().isNotEmpty;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ref.invalidate(getNetworksProvider);
  }

  @override
  Widget build(BuildContext context) {
    final asyncNetworks = ref.watch(getNetworksProvider);
    final purchaseState = ref.watch(purchaseNotifierProvider);

    // Listening for state changes to show SnackBar or dialog
    ref.listen<PurchaseState>(purchaseNotifierProvider, (previous, next) {
      next.when(
        initial: () {},
        loading: () {},
        success: (message) {
          // Hide any loading indicators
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
          // ScaffoldMessenger.of(
          //   context,
          // ).showSnackBar(SnackBar(content: Text(message)));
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

    // FIX: Wrap the entire Scaffold in a Stack to allow the loading overlay
    // to cover the entire screen, including the AppBar.
    return Stack(
      children: [
        Scaffold(
          backgroundColor: scaffoldBackgroundColor,
          appBar: CustomAppbar(title: "Airtime"),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),
                      AppText.body(
                        "Select Network",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 12),
                      asyncNetworks.when(
                        data: (networks) {
                          final airtimeNetworks =
                              networks.where((n) => n.airtime == 'On').toList();
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(airtimeNetworks.length, (
                              index,
                            ) {
                              final bool isSelected = selectedNetwork == index;
                              final network = airtimeNetworks[index];
                              String logo = '';
                              // Map the network name to your local asset
                              if (network.network.toLowerCase() == 'mtn') {
                                logo = mtnLogo;
                              } else if (network.network.toLowerCase() ==
                                  'airtel') {
                                logo = airtelLogo;
                              } else if (network.network.toLowerCase() ==
                                  'glo') {
                                logo = gloLogo;
                              } else if (network.network.toLowerCase() ==
                                  '9mobile') {
                                logo = etisalatLogo;
                              }

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedNetwork = index;
                                    selectedNetworkName =
                                        airtimeNetworks[index].network;
                                  });
                                },
                                child: Container(
                                  height: 72.h,
                                  width: 72.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Stack(
                                    children: [
                                      if (logo.isNotEmpty)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image.asset(
                                            logo,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      if (isSelected)
                                        Positioned(
                                          bottom: -2.h,
                                          right: -3.w,
                                          child: SvgPicture.asset(chcekIcon),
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
                        error: (err, stack) {
                          // Template to use when there is an error
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(networks.length, (index) {
                              final bool isSelected = selectedNetwork == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() => selectedNetwork = index);
                                },
                                child: Container(
                                  height: 72.h,
                                  width: 72.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(
                                          networks[index],
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      if (isSelected)
                                        Positioned(
                                          bottom: -2.h,
                                          right: -3.w,
                                          child: SvgPicture.asset(chcekIcon),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),

                      SizedBox(height: 20.h),
                      AppText.body(
                        "Mobile Number",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      AppTextField2(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        hint: "Enter mobile number",
                      ),
                      SizedBox(height: 20.h),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: dataPlans.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.5,
                            ),
                        itemBuilder: (context, index) {
                          final bool isSelected = selectedPlanIndex == index;
                          return GestureDetector(
                            onTap: () => _selectDataPlan(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? secondaryLight.withOpacity(.1)
                                        : Colors.grey[300],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? secondary.withOpacity(0.5)
                                          : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppText.amount(
                                      dataPlans[index]["price"],

                                      color: isSelected ? primary : black,
                                      fontWeight:
                                          isSelected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      /// Amount
                      AppText.body(
                        "Amount",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),

                      const SizedBox(height: 8),
                      AppTextField2(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        hint: "Enter amount",
                        prefix: AppText.body("₦ "),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AppButton.primary(
                          title: "Continue",
                          onTap: () async {
                            // Validate form fields before showing the PIN keypad
                            if (phoneController.text.trim().isEmpty) {
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: "Please enter a mobile number.",
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                              return; // Stop execution if validation fails
                            }

                            if (amountController.text.trim().isEmpty ||
                                int.tryParse(amountController.text) == null) {
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: "Please enter a valid amount.",
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                              return;
                            }

                            // Get the networks data synchronously
                            final networksData =
                                ref.read(getNetworksProvider).asData?.value;

                            final airtimeNetworks =
                                networksData
                                    ?.where((n) => n.airtime == 'On')
                                    .toList() ??
                                [];

                            if (airtimeNetworks.isEmpty &
                                selectedNetworkName.isEmpty) {
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: "Please select a network.",
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                              return;
                            }

                            String? pin = await PinKeypad.show(
                              context,
                              title: 'Secure Access',
                              subtitle:
                                  'Please enter your 4-digit PIN to continue',
                              accentColor: primary,
                            );

                            // Check if a PIN was entered. If not, the user likely canceled.
                            if (pin != null && pin.isNotEmpty) {
                              print('pin');
                              print(pin);

                              if (selectedNetwork == 0) {
                                setState(() {
                                  selectedNetworkName = 'MTN';
                                });
                              } else if (selectedNetwork == 1) {
                                setState(() {
                                  selectedNetworkName = 'Airtel';
                                });
                              } else if (selectedNetwork == 2) {
                                setState(() {
                                  selectedNetworkName = 'Glo';
                                });
                              } else if (selectedNetwork == 3) {
                                setState(() {
                                  selectedNetworkName = '9mobile';
                                });
                              }

                              // Construct the full request body including the PIN
                              final requestBody = {
                                "network": selectedNetworkName,
                                "type": "VTU",
                                "amount": int.parse(amountController.text),
                                "phone": phoneController.text,
                                "service": "airtime",
                                "pin": pin,
                              };

                              // Now you can call your API service with the request body
                              ref
                                  .read(purchaseNotifierProvider.notifier)
                                  .processTransaction(requestBody);
                            } else {
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message:
                                          "PIN not entered. Transaction aborted.",
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                              print("PIN not entered. Transaction aborted.");
                            }
                          },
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
        // Global loading overlay is outside the Scaffold's body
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
}
