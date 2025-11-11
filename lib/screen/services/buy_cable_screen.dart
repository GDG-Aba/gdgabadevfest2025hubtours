import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/cable_provider/cable_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/screen/services/widget/cable_selection_sheet.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BuyCableTvScreen extends ConsumerStatefulWidget {
  const BuyCableTvScreen({super.key});

  @override
  ConsumerState<BuyCableTvScreen> createState() => _BuyCableTvScreenState();
}

class _BuyCableTvScreenState extends ConsumerState<BuyCableTvScreen> {
  CableTvProvider? selectedProvider;
  CableTvPackage? selectedPackage;
  final TextEditingController iucController = TextEditingController();

  void _showProviderSelection() async {
    final result = await CableTvProviderSelection.show(
      context: context,
      selectedProvider: selectedProvider,
    );

    if (result != null) {
      setState(() {
        selectedProvider = result;
        selectedPackage = null;
      });
    }
  }

  void _selectPackage(CableTvPackage package) {
    setState(() {
      selectedPackage = package;
    });
  }

  bool _isFormValid() {
    return selectedProvider != null &&
        selectedPackage != null &&
        iucController.text.trim().isNotEmpty;
  }

  // Updated method to handle continue button tap
  void _handleContinue() async {
    if (!_isFormValid()) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message:
                  "Please select a provider and package and enter a valid IUC number.",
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
      final cableTvNotifier = ref.read(cableTvNotifierProvider.notifier);

      // Verify the IUC/Smart Card number
      await cableTvNotifier.verifyIucNumber(
        selectedProvider!.name,
        iucController.text.trim(),
      );

      // process the subscription
      final subscriptionResult = await cableTvNotifier.processSubscription(
        provider: selectedProvider!.name,
        plan: selectedPackage!.name.split(" ")[1],
        cardNumber: iucController.text.trim(),
        service: "cable",
      );

      // Dismiss the loading dialog
      Navigator.pop(context);

      // Show the final result in a new dialog
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Subscription Result"),
              content: Text(
                subscriptionResult['message'] ?? "Subscription successful!",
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

      // Show a detailed error message from DioException
      String errorMessage = "An unknown error occurred.";
      if (e.response != null &&
          e.response!.data != null &&
          e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      } else {
        errorMessage = e.message ?? "Network error. Please try again.";
      }

      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Error"),
              content: Text(errorMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                ),
              ],
            ),
      );
    } catch (e) {
      // Handle other potential errors
      Navigator.pop(context);

      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Error"),
              content: Text("An unexpected error occurred: $e"),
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
      appBar: CustomAppbar(title: "Cable TV"),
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
                  CableTvSelectionButton(
                    label: "Service Provider",
                    selectedValue: selectedProvider?.name,
                    placeholder: "Select Cable TV Provider",
                    onTap: _showProviderSelection,
                  ),

                  SizedBox(height: 20.h),

                  // IUC Number Input
                  AppText.body(
                    "IUC Number",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    controller: iucController,
                    keyboardType: TextInputType.number,
                    hint: "Enter IUC/Smart Card number",
                    formatter: [FilteringTextInputFormatter.digitsOnly],
                  ),

                  SizedBox(height: 20.h),

                  // Package Selection Section
                  if (selectedProvider != null) ...[
                    AppText.body(
                      "Select Package",
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: 12.h),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: selectedProvider!.packages.length,
                      separatorBuilder:
                          (context, index) => SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final package = selectedProvider!.packages[index];
                        final bool isSelected = selectedPackage == package;

                        return GestureDetector(
                          onTap: () => _selectPackage(package),
                          child: AnimatedContainer(
                            duration: Duration(
                              milliseconds: 10,
                            ), // 10ms animation
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? selectedProvider!.color.withOpacity(.1)
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? selectedProvider!.color.withOpacity(
                                          0.5,
                                        )
                                        : Colors.grey.shade300,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              SizedBox(
                                                // width: 200,
                                                child: AppText.body(
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                  package.name,
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      isSelected
                                                          ? selectedProvider!
                                                              .color
                                                          : black,
                                                ),
                                              ),
                                              if (package.isPopular) ...[
                                                SizedBox(width: 10),
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.orange,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: AppText.body(
                                                    "POPULAR",
                                                    fontSize: 10.sp,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          AppText.body(
                                            package.description,
                                            fontSize: 13.sp,
                                            color: Colors.grey.shade600,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        AppText.amount(
                                          package.priceText,
                                          color:
                                              isSelected
                                                  ? selectedProvider!.color
                                                  : black,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16.sp,
                                        ),
                                        AppText.body(
                                          package.validity,
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade600,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children:
                                      package.features
                                          .map(
                                            (feature) => Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: selectedProvider!.color
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: AppText.body(
                                                feature,
                                                fontSize: 11.sp,
                                                color: selectedProvider!.color,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                ),
                                if (isSelected) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(
                                        Icons.check,
                                        color: selectedProvider!.color,
                                        size: 20,
                                      ),
                                      SizedBox(width: 4),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ] else ...[
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.tv, size: 48, color: Colors.grey.shade400),
                          SizedBox(height: 12),
                          AppText.body(
                            "Select a cable TV provider to view available packages",
                            fontSize: 14.sp,
                            color: Colors.grey.shade600,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Package Details (when package is selected)
                  if (selectedPackage != null) ...[
                    SizedBox(height: 24.h),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: selectedProvider!.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedProvider!.color.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: selectedProvider!.color,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              AppText.body(
                                "Subscription Details",
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: selectedProvider!.color,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            "Provider",
                            selectedProvider!.name,
                            selectedProvider!.icon,
                          ),
                          _buildDetailRow(
                            "Package",
                            selectedPackage!.name,
                            Icons.live_tv,
                          ),
                          _buildDetailRow(
                            "Price",
                            selectedPackage!.priceText,
                            Icons.monetization_on,
                          ),
                          _buildDetailRow(
                            "Validity",
                            selectedPackage!.validity,
                            Icons.access_time,
                          ),
                          _buildDetailRow(
                            "Channels",
                            "${selectedPackage!.features.length}+ channels",
                            Icons.live_tv,
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText.body(
                                "Total Amount",
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              AppText.amount(
                                selectedPackage!.priceText,
                                color: selectedProvider!.color,
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Subscription Summary
                  if (selectedProvider != null || selectedPackage != null) ...[
                    SizedBox(height: 20.h),
                    Container(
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
                            "Subscription Summary",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                          const SizedBox(height: 8),
                          if (selectedProvider != null)
                            Row(
                              children: [
                                Icon(
                                  selectedProvider!.icon,
                                  color: selectedProvider!.color,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Provider: ${selectedProvider!.name}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          if (selectedPackage != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.live_tv,
                                  color: selectedProvider!.color,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 200,
                                  child: Text(
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    "Package: ${selectedPackage!.name}",
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (iucController.text.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.credit_card,
                                  color: secondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "IUC: ${iucController.text}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          ],
                          if (selectedPackage != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: secondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Validity: ${selectedPackage!.validity}",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 40.h),

                  // Continue Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppButton.primary(
                      title: "Continue",
                      onTap: _handleContinue,
                    ),
                  ),

                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: selectedProvider!.color.withOpacity(0.7), size: 16),
          const SizedBox(width: 8),
          SizedBox(
            // width: 150,
            child: Text(
              overflow: TextOverflow.ellipsis,
              "$label: ",
              style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
            ),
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
    iucController.dispose();
    super.dispose();
  }
}
