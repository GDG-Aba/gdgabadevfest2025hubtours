import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/data_type_sheet.dart';
import 'package:maxplug/screen/services/widget/network_selection_sheet.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class SwapAirtimeScreen extends StatefulWidget {
  const SwapAirtimeScreen({super.key});

  @override
  State<SwapAirtimeScreen> createState() => _SwapAirtimeScreenState();
}

class _SwapAirtimeScreenState extends State<SwapAirtimeScreen> {
  String? selectedPaymentMethod;
  String? selectedNetwork;
  int? selectedPlanIndex;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  // Helper method to get network icon
  String? _getNetworkIcon(String? networkName) {
    if (networkName == null) return null;
    const networks = [mtnLogo, airtelLogo, gloLogo, etisalatLogo];
    const networkNames = ["Mtn", "Airtel", "Glo", "9mobile"];
    final index = networkNames.indexOf(networkName);
    return index != -1 ? networks[index] : null;
  }

  void _showPaymentMethodBottomSheet() {
    DataTypeBottomSheet.show(
      context: context,
      selectedDataType: selectedPaymentMethod,
      onDataTypeSelected: (paymentMethod) {
        setState(() {
          selectedPaymentMethod = paymentMethod;
        });
      },
    );
  }

  void _showNetworkBottomSheet() {
    NetworkSelctionBottomSheet.show(
      context: context,
      selectedDataType: selectedNetwork,
      onDataTypeSelected: (network) {
        setState(() {
          selectedNetwork = network;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    void showComingSoonPopup() {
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

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Airtime Swap"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              AppText.body(
                "Network",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showNetworkBottomSheet,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          selectedNetwork != null
                              ? secondary.withOpacity(.5)
                              : black,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      // Show network icon if selected
                      if (selectedNetwork != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            _getNetworkIcon(selectedNetwork)!,
                            width: 32.w,
                            height: 32.h,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 12.w),
                      ],
                      Expanded(
                        child: AppText.body(
                          selectedNetwork ?? "Select Network",
                          fontSize: 14.sp,
                          color:
                              selectedNetwork != null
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
                "Payment Method",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showPaymentMethodBottomSheet,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          selectedPaymentMethod != null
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
                          selectedPaymentMethod ?? "Select Payment Method",
                          fontSize: 14.sp,
                          color:
                              selectedPaymentMethod != null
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
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  child: Container(
                    width: 30.w,
                    height: 30.h,
                    decoration: BoxDecoration(
                      color: primaryLight,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(child: AppText.amount("₦", color: white)),
                  ),
                ),
                controller: amountController,
                keyboardType: TextInputType.number,
                hint: "Enter Amount",
              ),
              SizedBox(height: 20.h),
              AppText.body(
                "Phone Number",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                hint: "Enter Phone Number",
              ),
              SizedBox(height: 20.h),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap: () {
                    showComingSoonPopup();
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
