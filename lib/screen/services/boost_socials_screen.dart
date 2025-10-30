import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart'; // Import Riverpod
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/controller/socials_provider/social_boost_components.dart';
import 'package:maxplug/controller/socials_provider/social_boost_notifier.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// Change from StatelessWidget to ConsumerStatefulWidget
class BoostSocialsScreen extends ConsumerStatefulWidget {
  const BoostSocialsScreen({super.key});

  @override
  ConsumerState<BoostSocialsScreen> createState() => _BoostSocialsScreenState();
}

class _BoostSocialsScreenState extends ConsumerState<BoostSocialsScreen> {
  // Use the models defined in boost_socials_selection_sheets.dart
  SocialCategory? selectedCategory;
  SocialService? selectedService;
  final TextEditingController linkController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  // --- Selection Logic using Riverpod Notifier ---

  void _showCategorySelection() async {
    // Read the notifier instance to get the data fetching function
    final notifier = ref.read(socialBoostNotifierProvider.notifier);

    final result = await SocialBoostSelectionSheet.show<SocialCategory>(
      context: context,
      title: "Select Category",
      // Pass the category fetching function from the notifier
      dataFetcher: notifier.fetchCategories,
      selectedItem: selectedCategory,
      itemBuilder: (category, isSelected) {
        return _buildCategoryItem(category, isSelected);
      },
      searchFilter:
          (item, query) => item.categoryName.toLowerCase().contains(query),
    );

    if (result != null) {
      setState(() {
        selectedCategory = result;
        selectedService = null; // Reset service when category changes
        quantityController.clear(); // Clear quantity
      });
    }
  }

  void _showServiceSelection() async {
    if (selectedCategory == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please select a category first",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final notifier = ref.read(socialBoostNotifierProvider.notifier);
    final categoryName = selectedCategory?.categoryName;

    final result = await SocialBoostSelectionSheet.show<SocialService>(
      context: context,
      title: "Select Service",
      // Pass the service fetching function using the selected category name
      dataFetcher: () => notifier.fetchServices(categoryName!),
      selectedItem: selectedService,
      itemBuilder: (service, isSelected) {
        return _buildServiceItem(
          service,
          isSelected,
          selectedCategory!.platformColor,
        );
      },
      searchFilter: (item, query) => item.name.toLowerCase().contains(query),
    );

    if (result != null) {
      setState(() {
        selectedService = result;
        // Set minimum quantity when service is selected
        quantityController.text = result.minOrder.toString();
      });
    }
  }

  // --- Helper Methods ---

  double _calculateTotal() {
    if (selectedService == null || quantityController.text.isEmpty) return 0;
    final quantity = int.tryParse(quantityController.text) ?? 0;
    // Use the rate from the service model (rate is per 1000 units, must divide by 1000)
    // Assuming 'rate' is cost per 1000, and 'pricePerUnit' calculation is in model/notifier
    // NOTE: If selectedService!.rate is the price per 1000, use:
    // final pricePerUnit = selectedService!.rate / 1000;
    // return quantity * pricePerUnit * 1635;
    // Since the original code used 'pricePerUnit', I'll assume 'rate' is the price per 1000 units
    // and use 1635 as the conversion factor (as in the original code)
    final pricePerUnit = selectedService!.rate / 1000;
    return quantity * pricePerUnit * 1635; // Convert USD to NGN
  }

  bool _isFormValid() {
    if (selectedCategory == null ||
        selectedService == null ||
        linkController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty) {
      return false;
    }

    final quantity = int.tryParse(quantityController.text) ?? 0;
    return quantity >= selectedService!.minOrder && // Use minOrder from model
        quantity <= selectedService!.maxOrder; // Use maxOrder from model
  }

  String? _getQuantityError() {
    if (selectedService == null || quantityController.text.isEmpty) return null;

    final quantity = int.tryParse(quantityController.text) ?? 0;
    if (quantity < selectedService!.minOrder) {
      return "Minimum: ${selectedService!.minOrder}";
    }
    if (quantity > selectedService!.maxOrder) {
      return "Maximum: ${selectedService!.maxOrder}";
    }
    return null;
  }

  void _submitOrder() async {
    print('_submitOrder CLICKED');
    // if (!_isFormValid()) return;
    if (!_isFormValid()) {
      print('_isFormValid FALSE');
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message:
                  'You have not filled in all required data, kindly complete the forms and try again',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // Show loading or disable button during submission
    try {
      final notifier = ref.read(socialBoostNotifierProvider.notifier);
      final quantity = int.tryParse(quantityController.text) ?? 0;

      // Assuming a loading indicator or state update would go here

      final result = await notifier.submitOrder(
        category: selectedCategory!.categoryName,
        serviceId: selectedService!.serviceId, // Use serviceId
        quantity: quantity,
        link: linkController.text.trim(),
      );
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Success!',
              message: result['message'] ?? "Order submitted successfully!",
              color: Colors.green,
              icon: Icons.check,
            ),
          );
    } catch (e) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: e.toString().replaceFirst('Exception: ', ''),
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } finally {
      // Hide loading
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Boost Social Media"),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Category Selection
                  SocialBoostSelectionButton(
                    label: "Category",
                    selectedValue: selectedCategory?.categoryName,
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
                        "Enter ${selectedCategory?.platformName.toLowerCase() ?? 'social'} link",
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
                            ? "Enter quantity (${selectedService!.minOrder}-${selectedService!.maxOrder})"
                            : "Enter quantity",

                    formatter: [FilteringTextInputFormatter.digitsOnly],
                    onChanged:
                        (_) => setState(() {}), // Recalculate total/validation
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
                        color: selectedCategory!.platformColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedCategory!.platformColor.withOpacity(
                            0.2,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                selectedService!.icon,
                                color: selectedCategory!.platformColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              AppText.body(
                                "Service Details",
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: selectedCategory!.platformColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            "Platform",
                            selectedCategory!.platformName,
                            selectedCategory!.platformIcon,
                          ),
                          _buildDetailRow(
                            "Service",
                            selectedService!.name,
                            selectedService!.icon,
                          ),
                          _buildDetailRow(
                            "Rate per 1000",
                            "\$${selectedService!.rate.toStringAsFixed(3)} (NGN Conversion: ₦${(selectedService!.rate * 1635).toStringAsFixed(2)})",
                            Icons.monetization_on,
                          ),
                          _buildDetailRow(
                            "Quantity Range",
                            "${selectedService!.minOrder} - ${selectedService!.maxOrder} units",
                            Icons.format_list_numbered,
                          ),
                          if (quantityController.text.isNotEmpty &&
                              _getQuantityError() == null) ...[
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppText.body(
                                  "Total Cost (NGN)",
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                                AppText.amount(
                                  "₦${_calculateTotal().toStringAsFixed(2)}",
                                  color: selectedCategory!.platformColor,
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
                                  selectedCategory!.platformIcon,
                                  color: selectedCategory!.platformColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 250,
                                  child: Text(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    "Platform: ${selectedCategory!.platformName} (${selectedCategory!.categoryName})",
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                ),
                              ],
                            ),
                          if (selectedService != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  selectedService!.icon,
                                  color: selectedCategory!.platformColor,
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
                                  "Quantity: ${quantityController.text} units",
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ],
                            ),
                          ],
                          if (_isFormValid()) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.wallet, color: primary, size: 16),
                                const SizedBox(width: 8),
                                AppText.amount(
                                  "Total: ₦${_calculateTotal().toStringAsFixed(2)}",
                                  color: primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.sp,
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
                      onTap: _submitOrder,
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

  // Helper widget to build Category item for the sheet
  Widget _buildCategoryItem(SocialCategory category, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            isSelected
                ? category.platformColor.withOpacity(0.15)
                : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? category.platformColor : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(category.platformIcon, color: category.platformColor, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(
                  category.platformName,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: category.platformColor,
                ),
                AppText.body(
                  category.categoryName,
                  fontSize: 12.sp,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
          if (isSelected)
            Icon(Icons.check_circle, color: category.platformColor),
        ],
      ),
    );
  }

  // Helper widget to build Service item for the sheet
  Widget _buildServiceItem(
    SocialService service,
    bool isSelected,
    Color categoryColor,
  ) {
    // Assuming service.rate is the price per 1000 in USD
    final pricePerUnitNGN = (service.rate / 1000) * 1635;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? categoryColor.withOpacity(0.15) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? categoryColor : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(service.icon, color: categoryColor, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: AppText.body(
                  service.name,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: categoryColor),
            ],
          ),
          SizedBox(height: 8),
          AppText.body(
            "Price: ₦${pricePerUnitNGN.toStringAsFixed(2)} per unit",
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: Colors.green.shade700,
          ),
          SizedBox(height: 4),
          AppText.body(
            "Range: ${service.minOrder}-${service.maxOrder}",
            fontSize: 12.sp,
            color: Colors.grey.shade600,
          ),
          SizedBox(height: 8),
          Text(
            service.description,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey.shade500,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Original helper for detail row
  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: selectedCategory!.platformColor.withOpacity(0.7),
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
    linkController.dispose();
    quantityController.dispose();
    super.dispose();
  }
}
