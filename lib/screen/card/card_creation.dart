import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/card_provider/card_creation_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/amount_formatter.dart';
import 'package:maxplug/utils/currency_formatter.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

class CardCreationScreen extends ConsumerStatefulWidget {
  const CardCreationScreen({super.key});

  @override
  ConsumerState<CardCreationScreen> createState() => _CardCreationScreenState();
}

class _CardCreationScreenState extends ConsumerState<CardCreationScreen> {
  final TextEditingController _amountController = TextEditingController();

  String _selectedCardType = 'Dollar';
  String _idCardPath = '';
  String _utilityBillPath = '';

  final List<String> cardTypes = ['Dollar', 'Naira'];

  @override
  void initState() {
    super.initState();
    _amountController.addListener(() => setState(() {}));

    // Fetch KYC documents when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cardCreationProvider.notifier).fetchKycDocuments();
    });
  }

  double get calculatedTotalAmount {
    final amountText = _amountController.text.replaceAll(',', '');
    return double.tryParse(amountText) ?? 0.00;
  }

  String get currencySymbol {
    return _selectedCardType == "Naira" ? '₦' : '\$';
  }

  void _pickFile(Function(String) onPathSelected, String fileType) async {
    final cardState = ref.read(cardCreationProvider);
    if (cardState.isCreatingCard) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        onPathSelected(path);

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'File Selected',
                message: '$fileType selected: ${result.files.single.name}',
                color: Colors.blue,
                icon: Icons.upload_file,
              ),
            );
      }
    } catch (e) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'File Error',
              message: 'Failed to open file picker: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  Future<void> _createCard() async {
    final amountText = _amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "Please enter a valid amount to fund the card.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    final cardState = ref.read(cardCreationProvider);
    final hasKycDocs = cardState.kycDocuments?.hasRequiredDocuments ?? false;
    final hasLocalDocs = _idCardPath.isNotEmpty && _utilityBillPath.isNotEmpty;

    // Check if we have documents from either KYC or local selection
    if (!hasKycDocs && !hasLocalDocs) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Missing Documents',
              message: "Please complete your KYC or select documents.",
              color: Colors.red,
              icon: Icons.warning_amber,
            ),
          );

      // Redirect to KYC screen after 2 seconds
      await Future.delayed(Duration(seconds: 2));
      if (mounted) {
        ref.read(routerProvider).pushNamed(kycScreen);
      }
      return;
    }

    // Create the card
    final response = await ref
        .read(cardCreationProvider.notifier)
        .createVirtualCard(
          cardType: _selectedCardType,
          amount: amount,
          localIdCardPath: hasKycDocs ? null : _idCardPath,
          localUtilityBillPath: hasKycDocs ? null : _utilityBillPath,
        );

    // Show response
    if (mounted) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: response.isSuccess ? 'Success!' : 'Failed!',
              message: response.message,
              color: response.isSuccess ? Colors.green : Colors.red,
              icon: response.isSuccess ? Icons.check : Icons.error,
            ),
          );

      if (response.isSuccess) {
        // Navigate back after successful creation
        await Future.delayed(Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardState = ref.watch(cardCreationProvider);
    final currentTotal = calculatedTotalAmount;
    final hasKycDocs = cardState.kycDocuments?.hasRequiredDocuments ?? false;

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: const CustomAppbar(title: "Create New Virtual Card"),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // Card Type Section
                AppText.body(
                  'Card Type',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                const SizedBox(height: 8),
                _buildCardTypeSelector(),

                const SizedBox(height: 30),

                // Amount Section
                AppText.body(
                  'Initial Funding Amount',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                const SizedBox(height: 8),
                _buildAmountInput(),

                const SizedBox(height: 30),

                // Document Status Section
                AppText.body(
                  'Verification Documents',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: black,
                ),
                const SizedBox(height: 10),

                // Show loading state
                if (cardState.isLoadingDocuments)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: primary),
                          SizedBox(height: 8.h),
                          AppText.body(
                            'Checking your KYC documents...',
                            fontSize: 12.sp,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Show KYC documents status
                if (!cardState.isLoadingDocuments && hasKycDocs)
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: AppText.body(
                                'Your KYC documents are verified!',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        AppText.body(
                          '✓ ID Card: On File',
                          fontSize: 12.sp,
                          color: Colors.green.shade700,
                        ),
                        SizedBox(height: 4.h),
                        AppText.body(
                          '✓ Utility Bill: On File',
                          fontSize: 12.sp,
                          color: Colors.green.shade700,
                        ),
                      ],
                    ),
                  ),

                // Show error or manual upload option
                if (!cardState.isLoadingDocuments && !hasKycDocs) ...[
                  if (cardState.documentError != null)
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 20,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: AppText.body(
                              'KYC documents not found. Please upload manually or complete KYC.',
                              fontSize: 12.sp,
                              color: Colors.orange.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),

                  _buildDocumentSelector(
                    label: 'ID Card (Passport/Driver\'s License)',
                    currentPath: _idCardPath,
                    onTap:
                        () => _pickFile(
                          (path) => setState(() => _idCardPath = path),
                          'ID Card',
                        ),
                  ),
                  const SizedBox(height: 15),
                  _buildDocumentSelector(
                    label: 'Utility Bill (Address Proof)',
                    currentPath: _utilityBillPath,
                    onTap:
                        () => _pickFile(
                          (path) => setState(() => _utilityBillPath = path),
                          'Utility Bill',
                        ),
                  ),

                  SizedBox(height: 12.h),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        ref.read(routerProvider).pushNamed(kycScreen);
                      },
                      icon: Icon(Icons.arrow_forward, size: 16),
                      label: AppText.body(
                        'Complete KYC Verification',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                // Total Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 30,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        'Total Funding Amount',
                        fontSize: 14.sp,
                        color: black,
                        fontWeight: FontWeight.w500,
                      ),
                      const SizedBox(height: 4),
                      AppText.body(
                        '$currencySymbol${currentTotal.toAmountWithDecimal()}',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Creation Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppButton.primary(
                    title:
                        cardState.isCreatingCard
                            ? "Creating Card..."
                            : "Create Card",
                    onTap: cardState.isCreatingCard ? null : _createCard,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildCardTypeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: black),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCardType,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: black),
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
            color: black,
          ),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() => _selectedCardType = newValue);
            }
          },
          items:
              cardTypes.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: AppText.body(value),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return TextField(
      inputFormatters: [CurrencyFormatter.amountFormatter],
      controller: _amountController,
      keyboardType: TextInputType.number,
      style: TextStyle(
        fontSize: 16.sp,
        color: black,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        prefixIcon: Container(
          width: 20,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: _selectedCardType == "Naira" ? secondary : Colors.black,
            borderRadius: BorderRadius.circular(50),
          ),
          margin: const EdgeInsets.all(8),
          child: Center(
            child: AppText.body(
              currencySymbol,
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        border: InputBorder.none,
        hintText: '0.00',
        hintStyle: const TextStyle(color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(width: 1, color: black),
          borderRadius: BorderRadius.circular(30),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(width: 1, color: secondary),
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }

  Widget _buildDocumentSelector({
    required String label,
    required String currentPath,
    required VoidCallback onTap,
  }) {
    final fileName =
        currentPath.split('/').isNotEmpty
            ? currentPath.split('/').last
            : 'Tap to select $label';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: currentPath.isNotEmpty ? Colors.green : Colors.grey,
          ),
          color: currentPath.isNotEmpty ? Colors.green.shade50 : Colors.white,
        ),
        child: Row(
          children: [
            Icon(
              currentPath.isNotEmpty
                  ? Icons.check_circle
                  : Icons.cloud_upload_outlined,
              color: currentPath.isNotEmpty ? Colors.green : black,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppText.body(
                currentPath.isNotEmpty
                    ? 'Selected: $fileName'
                    : 'Tap to select $label',
                fontSize: 14.sp,
                fontWeight:
                    currentPath.isNotEmpty ? FontWeight.w600 : FontWeight.w500,
                color: currentPath.isNotEmpty ? Colors.green.shade800 : black,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
