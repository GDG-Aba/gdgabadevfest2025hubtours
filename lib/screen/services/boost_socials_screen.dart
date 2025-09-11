import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/screen/services/widget/boost_socials_selection_sheets.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class BoostSocialsScreen extends StatefulWidget {
  const BoostSocialsScreen({super.key});

  @override
  State<BoostSocialsScreen> createState() => _BoostSocialsScreenState();
}

class _BoostSocialsScreenState extends State<BoostSocialsScreen> {
  SocialCategory? selectedCategory;
  SocialService? selectedService;
  final TextEditingController linkController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  void _showCategorySelection() async {
    final result = await SocialCategorySelection.show(
      context: context,
      selectedCategory: selectedCategory,
    );

    if (result != null) {
      setState(() {
        selectedCategory = result;
        selectedService = null; // Reset service when category changes
      });
    }
  }

  void _showServiceSelection() async {
    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select a category first"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final result = await SocialServiceSelection.show(
      context: context,
      services: selectedCategory!.services,
      selectedService: selectedService,
      categoryColor: selectedCategory!.color,
    );

    if (result != null) {
      setState(() {
        selectedService = result;
        // Set minimum quantity when service is selected
        quantityController.text = result.minQuantity.toString();
      });
    }
  }

  double _calculateTotal() {
    if (selectedService == null || quantityController.text.isEmpty) return 0;
    final quantity = int.tryParse(quantityController.text) ?? 0;
    return quantity *
        selectedService!.pricePerUnit *
        1635; // Convert USD to NGN
  }

  bool _isFormValid() {
    if (selectedCategory == null ||
        selectedService == null ||
        linkController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty) {
      return false;
    }

    final quantity = int.tryParse(quantityController.text) ?? 0;
    return quantity >= selectedService!.minQuantity &&
        quantity <= selectedService!.maxQuantity;
  }

  String? _getQuantityError() {
    if (selectedService == null || quantityController.text.isEmpty) return null;

    final quantity = int.tryParse(quantityController.text) ?? 0;
    if (quantity < selectedService!.minQuantity) {
      return "Minimum: ${selectedService!.minQuantity} ${selectedService!.unit}";
    }
    if (quantity > selectedService!.maxQuantity) {
      return "Maximum: ${selectedService!.maxQuantity} ${selectedService!.unit}";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Boost Social Media"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Category Selection
              SocialBoostSelectionButton(
                label: "Category",
                selectedValue: selectedCategory?.name,
                placeholder: "Select category",
                onTap: _showCategorySelection,
              ),

              SizedBox(height: 20.h),

              // Service Selection
              SocialBoostSelectionButton(
                label: "Service",
                selectedValue: selectedService?.name,
                placeholder: "Select Service",
                onTap: _showServiceSelection,
                isEnabled: selectedCategory != null,
              ),

              SizedBox(height: 20.h),

              // Link Input
              AppText.body(
                "Link",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: linkController,
                keyboardType: TextInputType.url,
                hint:
                    "Enter ${selectedCategory?.name.toLowerCase() ?? 'social'} link",
              ),

              SizedBox(height: 20.h),

              // Quantity Input
              AppText.body(
                "Quantity",
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 8),
              AppTextField2(
                controller: quantityController,
                keyboardType: TextInputType.number,
                hint:
                    selectedService != null
                        ? "Enter quantity (${selectedService!.minQuantity}-${selectedService!.maxQuantity})"
                        : "Enter quantity",

                formatter: [FilteringTextInputFormatter.digitsOnly],
              ),

              // Quantity validation error
              if (_getQuantityError() != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      _getQuantityError()!,
                      style: TextStyle(color: Colors.red, fontSize: 12.sp),
                    ),
                  ],
                ),
              ],

              SizedBox(height: 20.h),

              // Service Details (when service is selected)
              if (selectedService != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selectedCategory!.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedCategory!.color.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selectedService!.icon,
                            color: selectedCategory!.color,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          AppText.body(
                            "Service Details",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: selectedCategory!.color,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        "Platform",
                        selectedCategory!.name,
                        selectedCategory!.icon,
                      ),
                      _buildDetailRow(
                        "Service",
                        selectedService!.name,
                        selectedService!.icon,
                      ),
                      _buildDetailRow(
                        "Price per ${selectedService!.unit}",
                        "₦${(selectedService!.pricePerUnit * 1635).toStringAsFixed(2)}",
                        Icons.monetization_on,
                      ),
                      _buildDetailRow(
                        "Quantity Range",
                        "${selectedService!.minQuantity} - ${selectedService!.maxQuantity} ${selectedService!.unit}",
                        Icons.format_list_numbered,
                      ),
                      if (quantityController.text.isNotEmpty &&
                          _getQuantityError() == null) ...[
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppText.body(
                              "Total Cost",
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            AppText.amount(
                              "₦${_calculateTotal().toStringAsFixed(2)}",
                              color: selectedCategory!.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

              // Selection Summary
              if (selectedCategory != null || selectedService != null) ...[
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
                        "Order Summary",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                      const SizedBox(height: 8),
                      if (selectedCategory != null)
                        Row(
                          children: [
                            Icon(
                              selectedCategory!.icon,
                              color: selectedCategory!.color,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Platform: ${selectedCategory!.name}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      if (selectedService != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              selectedService!.icon,
                              color: selectedCategory!.color,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Service: ${selectedService!.name}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ],
                      if (linkController.text.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.link, color: secondary, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Link: ${linkController.text}",
                                style: TextStyle(fontSize: 14.sp),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (quantityController.text.isNotEmpty &&
                          _getQuantityError() == null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.format_list_numbered,
                              color: secondary,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Quantity: ${quantityController.text} ${selectedService?.unit ?? ''}",
                              style: TextStyle(fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              SizedBox(height: 120.h),

              // Continue Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppButton.primary(
                  title: "Continue",
                  onTap: _isFormValid() ? () {} : null,
                ),
              ),

              SizedBox(height: 32.h),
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
          Icon(icon, color: selectedCategory!.color.withOpacity(0.7), size: 16),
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
    linkController.dispose();
    quantityController.dispose();
    super.dispose();
  }
}
