import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/giftcard_provider/giftcard_model.dart';
import 'package:maxplug/controller/giftcard_provider/giftcard_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/pin_sheet.dart';

class SellGiftCardTab extends ConsumerStatefulWidget {
  const SellGiftCardTab({super.key});

  @override
  ConsumerState<SellGiftCardTab> createState() => _SellGiftCardTabState();
}

class _SellGiftCardTabState extends ConsumerState<SellGiftCardTab> {
  List<GiftCardModel> availableGiftCards = [];
  GiftCardModel? selectedGiftCard;
  String? selectedCountry;
  int? selectedAmountIndex;
  double selectedAmount = 0;
  int quantity = 1;
  bool isLoading = false;

  // Card codes controller
  final TextEditingController _cardCodesController = TextEditingController();

  // Image picker
  final ImagePicker _picker = ImagePicker();
  List<XFile> selectedImages = [];

  @override
  void initState() {
    super.initState();
    _fetchGiftCards();
  }

  @override
  void dispose() {
    _cardCodesController.dispose();
    super.dispose();
  }

  Future<void> _fetchGiftCards() async {
    setState(() => isLoading = true);

    try {
      final giftcardNotifier = ref.read(giftcardNotifierProvider.notifier);
      final cards = await giftcardNotifier.fetchAvailableGiftCards();

      setState(() {
        availableGiftCards = cards;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showNotification(
        title: 'Error!',
        message: "Failed to load gift cards: ${e.toString()}",
        color: Colors.red,
        icon: Icons.error,
      );
    }
  }

  void _showNotification({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: title,
            message: message,
            color: color,
            icon: icon,
          ),
        );
  }

  List<Map<String, dynamic>> get availableAmounts {
    if (selectedGiftCard == null) return [];

    return selectedGiftCard!.amounts
        .map((amount) => {"price": "\$$amount", "amount": amount})
        .toList();
  }

  void _selectAmount(int index) {
    setState(() {
      selectedAmountIndex = index;
      selectedAmount = availableAmounts[index]["amount"].toDouble();
    });
  }

  void _showGiftCardSelection() async {
    final result = await showModalBottomSheet<GiftCardModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        "Select Gift Card",
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: availableGiftCards.length,
                    padding: EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final card = availableGiftCards[index];
                      final isSelected = selectedGiftCard?.name == card.name;

                      return GestureDetector(
                        onTap: () => Navigator.pop(context, card),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? primary.withOpacity(0.1)
                                    : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? primary : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.card_giftcard,
                                  color: primary,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText.body(
                                      card.name,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    SizedBox(height: 4),
                                    AppText.body(
                                      "Rate: ₦${card.rate.toStringAsFixed(0)}/\$",
                                      fontSize: 12.sp,
                                      color: Colors.green.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    SizedBox(height: 2),
                                    AppText.body(
                                      card.acceptableTypes,
                                      fontSize: 11.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_circle, color: primary),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );

    if (result != null) {
      setState(() {
        selectedGiftCard = result;
        selectedCountry = null;
        selectedAmountIndex = null;
        selectedAmount = 0;
      });
    }
  }

  void _showCountrySelection() async {
    if (selectedGiftCard == null) {
      _showNotification(
        title: 'Info',
        message: "Please select a gift card first",
        color: Colors.orange,
        icon: Icons.info,
      );
      return;
    }

    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.body(
                  "Select Country",
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: 16),
                ...selectedGiftCard!.country.map((country) {
                  final isSelected = selectedCountry == country;
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, country),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? primary.withOpacity(0.1)
                                : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppText.body(country, fontSize: 16.sp),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle, color: primary),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
    );

    if (result != null) {
      setState(() {
        selectedCountry = result;
        selectedAmountIndex = null;
        selectedAmount = 0;
      });
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 85, // Compress images to prevent memory issues
      );

      if (images.isNotEmpty) {
        // Validate file sizes
        for (var image in images) {
          final file = File(image.path);
          final fileSize = await file.length();

          // Check if file size is too large (e.g., 10MB limit)
          if (fileSize > 10 * 1024 * 1024) {
            _showNotification(
              title: 'Error',
              message:
                  "Some images are too large. Please select images under 10MB.",
              color: Colors.orange,
              icon: Icons.warning,
            );
            return;
          }
        }

        setState(() {
          selectedImages.addAll(images);
        });

        _showNotification(
          title: 'Success',
          message: "${images.length} image(s) added successfully",
          color: Colors.green,
          icon: Icons.check_circle,
        );
      }
    } catch (e) {
      debugPrint("Error picking images: $e");
      _showNotification(
        title: 'Error!',
        message:
            "Failed to pick images. Please check permissions and try again.",
        color: Colors.red,
        icon: Icons.error,
      );
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Compress image
      );

      if (image != null) {
        // Validate file size
        final file = File(image.path);
        final fileSize = await file.length();

        if (fileSize > 10 * 1024 * 1024) {
          _showNotification(
            title: 'Error',
            message: "Image is too large. Please try again.",
            color: Colors.orange,
            icon: Icons.warning,
          );
          return;
        }

        setState(() {
          selectedImages.add(image);
        });

        _showNotification(
          title: 'Success',
          message: "Image captured successfully",
          color: Colors.green,
          icon: Icons.check_circle,
        );
      }
    } catch (e) {
      debugPrint("Error capturing image: $e");
      _showNotification(
        title: 'Error!',
        message: "Failed to capture image. Please check camera permissions.",
        color: Colors.red,
        icon: Icons.error,
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  double _calculateTotal() {
    if (selectedGiftCard == null || selectedAmount == 0) return 0;
    return selectedAmount * selectedGiftCard!.rate * quantity;
  }

  bool _isFormValid() {
    return selectedGiftCard != null &&
        selectedCountry != null &&
        selectedAmount > 0 &&
        quantity > 0 &&
        _cardCodesController.text.trim().isNotEmpty &&
        selectedImages.isNotEmpty;
  }

  String _getValidationErrors() {
    List<String> errors = [];

    if (selectedGiftCard == null) errors.add("gift card");
    if (selectedCountry == null) errors.add("country");
    if (selectedAmount == 0) errors.add("card amount");
    if (_cardCodesController.text.trim().isEmpty) errors.add("card codes");
    if (selectedImages.isEmpty) errors.add("card images");

    return errors.join(", ");
  }

  void _handleContinue(String pin) async {
    if (!_isFormValid()) {
      final missingFields = _getValidationErrors();

      _showNotification(
        title: 'Incomplete Form',
        message: "Please provide the following: $missingFields",
        color: Colors.orange,
        icon: Icons.warning,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: primary),
                SizedBox(height: 16),
                Text(
                  "Processing your sale...",
                  style: TextStyle(fontSize: 14.sp),
                ),
                SizedBox(height: 8),
                Text(
                  "This may take a moment",
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
    );

    try {
      final giftcardNotifier = ref.read(giftcardNotifierProvider.notifier);
      final result = await giftcardNotifier.sellGiftcard(
        giftcardName: selectedGiftCard!.name,
        countryCode: selectedCountry!,
        amount: selectedAmount.toInt(),
        quantity: quantity,
        cards: _cardCodesController.text.trim(),
        cardImages: selectedImages,
        pin: pin,
      );

      print('result');
      print(result['status']);

      if (result['status'] == 'fail') {
        Navigator.pop(context);
        _showNotification(
          title: 'Error!',
          message:
              result['message'] ??
              "Gift card sale was unsuccessful, kindly try again!",
          color: Colors.red,
          icon: Icons.check_circle,
        );
        return;
      } else {
        if (!mounted) return;
        Navigator.pop(context);

        _showNotification(
          title: 'Success!',
          message:
              result['message'] ?? "Gift card sale initiated successfully!",
          color: Colors.green,
          icon: Icons.check_circle,
        );

        // Show success dialog
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text("Sale Submitted", style: TextStyle(fontSize: 20)),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Your gift card has been submitted for review."),
                    SizedBox(height: 8),
                    Text(
                      "You will be credited once the card is verified.",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("OK"),
                  ),
                ],
              ),
        );

        // Reset form
        setState(() {
          selectedGiftCard = null;
          selectedCountry = null;
          selectedAmountIndex = null;
          selectedAmount = 0;
          quantity = 1;
          _cardCodesController.clear();
          selectedImages.clear();
        });
      }
    } on DioException catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      String errorMessage =
          e.response?.data['message'] ??
          "Network error occurred. Please check your connection and try again.";

      _showNotification(
        title: 'Error!',
        message: errorMessage,
        color: Colors.red,
        icon: Icons.error,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      _showNotification(
        title: 'Error!',
        message: "An unexpected error occurred: ${e.toString()}",
        color: Colors.red,
        icon: Icons.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primary),
            SizedBox(height: 16),
            Text("Loading gift cards...", style: TextStyle(fontSize: 14.sp)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            // Info Banner
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade50, Colors.blue.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.blue, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.body(
                          "Important Tips",
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade900,
                        ),
                        SizedBox(height: 4),
                        AppText.body(
                          "• Upload clear, readable images\n• Enter correct card codes\n• Unused cards get better rates",
                          fontSize: 11.sp,
                          color: Colors.blue.shade800,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Gift Card Selection
            GestureDetector(
              onTap: _showGiftCardSelection,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        selectedGiftCard != null
                            ? primary.withOpacity(0.5)
                            : Colors.grey.shade300,
                    width: selectedGiftCard != null ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            "Gift Card",
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                          SizedBox(height: 4),
                          AppText.body(
                            selectedGiftCard?.name ?? "Select gift card",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: selectedGiftCard != null ? primary : black,
                          ),
                          if (selectedGiftCard != null) ...[
                            SizedBox(height: 4),
                            AppText.body(
                              "Rate: ₦${selectedGiftCard!.rate.toStringAsFixed(0)}/\$",
                              fontSize: 12.sp,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: selectedGiftCard != null ? primary : Colors.grey,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16.h),

            // Country Selection
            GestureDetector(
              onTap: _showCountrySelection,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        selectedCountry != null
                            ? primary.withOpacity(0.5)
                            : Colors.grey.shade300,
                    width: selectedCountry != null ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.body(
                          "Country",
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                        SizedBox(height: 4),
                        AppText.body(
                          selectedCountry ?? "Select country",
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: selectedCountry != null ? primary : black,
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: selectedCountry != null ? primary : Colors.grey,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24.h),

            // Amount Selection
            if (selectedGiftCard != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.body(
                    "Select Card Amount",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  AppText.body(
                    "(USD)",
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: availableAmounts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final bool isSelected = selectedAmountIndex == index;
                  final isEnabled = selectedCountry != null;

                  return GestureDetector(
                    onTap: isEnabled ? () => _selectAmount(index) : null,
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color:
                            !isEnabled
                                ? Colors.grey.shade200
                                : isSelected
                                ? primary.withOpacity(0.2)
                                : lightGreen.withOpacity(.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              !isEnabled
                                  ? Colors.grey.shade300
                                  : isSelected
                                  ? primary.withOpacity(0.8)
                                  : Colors.transparent,
                          width: isSelected ? 2.5 : 2,
                        ),
                      ),
                      child: Center(
                        child: AppText.amount(
                          availableAmounts[index]["price"],
                          color:
                              !isEnabled
                                  ? Colors.grey.shade500
                                  : isSelected
                                  ? primary
                                  : black,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: isSelected ? 16.sp : 14.sp,
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 24.h),
            ],

            // Quantity Selector
            if (selectedAmount > 0) ...[
              AppText.body(
                "Quantity of Cards",
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed:
                          quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                      icon: Icon(Icons.remove_circle),
                      color: quantity > 1 ? primary : Colors.grey,
                      iconSize: 32,
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: primary.withOpacity(0.3)),
                      ),
                      child: AppText.body(
                        quantity.toString(),
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => quantity++),
                      icon: Icon(Icons.add_circle),
                      color: primary,
                      iconSize: 32,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Card Codes Input
              AppText.body(
                "Enter Card Codes",
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 8.h),
              AppText.body(
                "Separate multiple codes with commas",
                fontSize: 11.sp,
                color: Colors.grey.shade600,
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _cardCodesController,
                maxLines: 4,
                style: TextStyle(fontSize: 14.sp),
                decoration: InputDecoration(
                  hintText: "e.g., XXXX-XXXX-XXXX, YYYY-YYYY-YYYY",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primary, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
              SizedBox(height: 24.h),

              // Image Upload Section
              AppText.body(
                "Upload Card Images",
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 12.h),

              // Upload Buttons Row
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: primary.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.photo_library, color: primary, size: 28),
                            SizedBox(height: 8),
                            AppText.body(
                              "Gallery",
                              fontSize: 13.sp,
                              color: primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickImageFromCamera,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: secondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: secondary.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.camera_alt, color: secondary, size: 28),
                            SizedBox(height: 8),
                            AppText.body(
                              "Camera",
                              fontSize: 13.sp,
                              color: secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Display Selected Images
              if (selectedImages.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText.body(
                            "Selected Images (${selectedImages.length})",
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() => selectedImages.clear());
                            },
                            icon: Icon(Icons.clear_all, size: 16),
                            label: Text("Clear All"),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            selectedImages.asMap().entries.map((entry) {
                              return Stack(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: primary.withOpacity(0.3),
                                        width: 2,
                                      ),
                                      image: DecorationImage(
                                        image: FileImage(
                                          File(entry.value.path),
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(entry.key),
                                      child: Container(
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 24.h),
            ],

            // Total Display
            if (_calculateTotal() > 0)
              Container(
                padding: EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade50, Colors.green.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade400, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.shade100,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body(
                          "Card Amount in dollars",
                          fontSize: 14.sp,
                          color: Colors.grey.shade700,
                        ),
                        AppText.body(
                          "${selectedAmount.toInt()}",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body(
                          "Quantity",
                          fontSize: 14.sp,
                          color: Colors.grey.shade700,
                        ),
                        AppText.body(
                          "x$quantity",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body(
                          "Exchange Rate",
                          fontSize: 14.sp,
                          color: Colors.grey.shade700,
                        ),
                        AppText.body(
                          "₦${selectedGiftCard?.rate.toStringAsFixed(0)}/\$",
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade800,
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        color: Colors.green.shade300,
                        thickness: 1.5,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.body(
                              "You'll Receive",
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                            AppText.body(
                              "(after verification)",
                              fontSize: 10.sp,
                              color: Colors.grey.shade600,
                            ),
                          ],
                        ),
                        AppText.amount(
                          "₦${_calculateTotal().toStringAsFixed(2)}",
                          color: Colors.green.shade900,
                          fontWeight: FontWeight.w700,
                          fontSize: 22.sp,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            SizedBox(height: 32.h),

            // Continue Button
            AppButton.primary(
              title: "Sell Gift Card",
              onTap:
                  _isFormValid()
                      ? () async {
                        String? pin = await PinKeypad.show(
                          context,
                          title: 'Secure Access',
                          subtitle: 'Enter your 4-digit PIN to continue',
                          accentColor: primary,
                        );

                        if (pin != null && pin.isNotEmpty) {
                          _handleContinue(pin);
                        }
                      }
                      : () {
                        // Show error notification when form is invalid
                        final missingFields = _getValidationErrors();
                        _showNotification(
                          title: 'Incomplete Form',
                          message:
                              "Please provide the following: $missingFields",
                          color: Colors.orange,
                          icon: Icons.warning,
                        );
                      },
            ),

            SizedBox(height: 16.h),

            // Terms Notice
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: AppText.body(
                      "Your card will be verified within 24 hours. Payment is processed after successful verification.",
                      fontSize: 11.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }
}
