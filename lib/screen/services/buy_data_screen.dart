import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/data_selection_sheets.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BuyDataScreen extends StatefulWidget {
  const BuyDataScreen({super.key});

  @override
  State<BuyDataScreen> createState() => _BuyDataScreenState();
}

class _BuyDataScreenState extends State<BuyDataScreen> {
  int selectedNetworkIndex = 0;
  DataType? selectedDataType;
  DataPlan? selectedDataPlan;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  NetworkProvider get selectedNetwork =>
      NetworkData.networks[selectedNetworkIndex];

  void _selectDataPlan(DataPlan plan) {
    setState(() {
      selectedDataPlan = plan;
      amountController.text = plan.price.toStringAsFixed(0);
    });
  }

  void _showDataTypeBottomSheet() {
    if (selectedNetwork.dataTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("No data types available for ${selectedNetwork.name}"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    DataTypeSelection.show(
      context: context,
      dataTypes: selectedNetwork.dataTypes,
      selectedType: selectedDataType,
      networkColor: selectedNetwork.primaryColor,
    ).then((result) {
      if (result != null) {
        setState(() {
          selectedDataType = result;
          selectedDataPlan = null;
          amountController.clear();
        });
      }
    });
  }

  bool _isFormValid() {
    return selectedDataType != null &&
        phoneController.text.trim().isNotEmpty &&
        selectedDataPlan != null &&
        amountController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Data"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),
              AppText.body(
                "Select Network",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(NetworkData.networks.length, (index) {
                  final bool isSelected = selectedNetworkIndex == index;
                  final network = NetworkData.networks[index];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedNetworkIndex = index;
                        selectedDataType = null;
                        selectedDataPlan = null;
                        amountController.clear();
                      });
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 10),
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
                              network.logo,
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
              ),

              SizedBox(height: 20.h),

              // Data Type Selection
              DataSelectionButton(
                label: "Data Type",
                selectedValue: selectedDataType?.name,
                placeholder: "Select data type",
                onTap: _showDataTypeBottomSheet,
              ),

              SizedBox(height: 20.h),

              // Mobile Number Input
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
                formatter: [FilteringTextInputFormatter.digitsOnly],
              ),
              SizedBox(height: 20.h),

              // Data Plans Section
              if (selectedDataType != null) ...[
                AppText.body(
                  "Select Data Plan",
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 12.h),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: selectedDataType!.plans.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.3,
                  ),
                  itemBuilder: (context, index) {
                    final plan = selectedDataType!.plans[index];
                    final bool isSelected = selectedDataPlan == plan;

                    return GestureDetector(
                      onTap: () => _selectDataPlan(plan),
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 10), // 10ms animation
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? selectedNetwork.primaryColor.withOpacity(.1)
                                  : Colors.grey.withOpacity(.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                isSelected
                                    ? selectedNetwork.primaryColor.withOpacity(
                                      0.5,
                                    )
                                    : Colors.grey.withOpacity(.4),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppText.body(
                              plan.size,
                              fontWeight: FontWeight.w600,
                              color:
                                  isSelected
                                      ? selectedNetwork.primaryColor
                                      : black,
                              textAlign: TextAlign.center,
                              fontSize: 16.sp,
                            ),
                            SizedBox(height: 2),
                            AppText.body(
                              plan.validity,
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 6),
                            AppText.amount(
                              plan.priceText,
                              color:
                                  isSelected
                                      ? selectedNetwork.primaryColor
                                      : black,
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
              ] else ...[
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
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
                        "Select a data type to view available plans",
                        fontSize: 14.sp,
                        color: Colors.grey.shade600,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Amount Display
              AppText.body(
                "Amount",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: amountController,
                keyboardType: TextInputType.number,
                readOnly: true,
                hint:
                    selectedDataPlan != null
                        ? "₦${selectedDataPlan!.price.toStringAsFixed(0)}"
                        : "Amount will auto-fill when you select a plan",
                prefix: AppText.body("₦ "),
              ),

              // Plan Details (when plan is selected)
              if (selectedDataPlan != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selectedNetwork.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedNetwork.primaryColor.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: selectedNetwork.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          AppText.body(
                            "Plan Details",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: selectedNetwork.primaryColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        "Network",
                        selectedNetwork.name,
                        Icons.network_cell,
                      ),
                      _buildDetailRow(
                        "Data Type",
                        selectedDataType!.name,
                        selectedDataType!.icon,
                      ),
                      _buildDetailRow(
                        "Data Size",
                        selectedDataPlan!.size,
                        Icons.data_usage,
                      ),
                      _buildDetailRow(
                        "Validity",
                        selectedDataPlan!.validity,
                        Icons.access_time,
                      ),
                      _buildDetailRow(
                        "Description",
                        selectedDataPlan!.description,
                        Icons.description,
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
                            "₦${selectedDataPlan!.price.toStringAsFixed(0)}",
                            color: selectedNetwork.primaryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              // Purchase Summary
              if (selectedDataType != null || selectedDataPlan != null) ...[
                const SizedBox(height: 20),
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
                        "Purchase Summary",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: selectedNetwork.primaryColor.withOpacity(
                                0.2,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              Icons.network_cell,
                              color: selectedNetwork.primaryColor,
                              size: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Network: ${selectedNetwork.name}",
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ],
                      ),
                      if (selectedDataType != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              selectedDataType!.icon,
                              color: selectedNetwork.primaryColor,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Type: ${selectedDataType!.name}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ],
                      if (selectedDataPlan != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.data_usage, color: secondary, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              "Plan: ${selectedDataPlan!.displayName}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ],
                      if (phoneController.text.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.phone, color: secondary, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              "Phone: ${phoneController.text}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),

              // Continue Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap: _isFormValid() ? () {} : null,
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: selectedNetwork.primaryColor.withOpacity(0.7),
            size: 16,
          ),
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
    phoneController.dispose();
    amountController.dispose();
    super.dispose();
  }
}
