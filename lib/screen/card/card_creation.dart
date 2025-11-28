import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/card_provider/card_creation_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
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
      List<String> allowedExtensions;
      if (fileType == 'ID Card') {
        allowedExtensions = ['jpg', 'jpeg', 'png'];
      } else {
        allowedExtensions = ['pdf'];
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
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
              message: 'Failed to select file: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  Future<void> _createCard() async {
    final amountText = _amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText);

    // Validate amount
    if (amount == null || amount <= 0) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Invalid Amount',
              message: "Please enter a valid amount to fund the card.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // Validate documents
    if (_idCardPath.isEmpty || _utilityBillPath.isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Missing Documents',
              message: "Please upload both ID Card and Utility Bill.",
              color: Colors.red,
              icon: Icons.warning_amber,
            ),
          );
      return;
    }

    // Validate file types
    final notifier = ref.read(cardCreationProvider.notifier);

    if (!notifier.isValidIdCard(_idCardPath)) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Invalid ID Card',
              message: "ID Card must be an image file (JPG, JPEG, or PNG).",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    if (!notifier.isValidUtilityBill(_utilityBillPath)) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Invalid Utility Bill',
              message: "Utility Bill must be a PDF file.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    // Create the card
    final response = await notifier.createVirtualCard(
      cardType: _selectedCardType,
      amount: amount,
      idCardPath: _idCardPath,
      utilityBillPath: _utilityBillPath,
    );

    // Show response
    if (mounted) {
      if (response.isSuccess) {
        // Show success dialog with card details
        _showSuccessDialog(response);
      } else {
        // Show error notification
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Card Creation Failed',
                message: response.message,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    }
  }

  void _showSuccessDialog(CardCreationResponse response) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Card Created Successfully",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.body(
                    response.message,
                    fontSize: 14.sp,
                    color: Colors.grey.shade700,
                  ),

                  if (response.card != null) ...[
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            "Card Details",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          SizedBox(height: 12),

                          if (response.card!.cardNumber != null)
                            _buildDetailRow(
                              "Card Number",
                              response.card!.cardNumber!,
                            ),

                          if (response.card!.cardID != null)
                            _buildDetailRow("Card ID", response.card!.cardID!),

                          if (response.card!.brand != null)
                            _buildDetailRow("Brand", response.card!.brand!),

                          if (response.card!.expiry != null)
                            _buildDetailRow("Expiry", response.card!.expiry!),

                          if (response.card!.ccv != null)
                            _buildDetailRow("CCV", response.card!.ccv!),

                          if (response.card!.currency != null)
                            _buildDetailRow(
                              "Currency",
                              response.card!.currency!,
                            ),

                          if (response.card!.balance != null)
                            _buildDetailRow("Balance", response.card!.balance!),

                          if (response.card!.holderName != null)
                            _buildDetailRow(
                              "Holder",
                              response.card!.holderName!,
                            ),

                          if (response.card!.transId != null)
                            _buildDetailRow(
                              "Transaction ID",
                              response.card!.transId!,
                            ),
                        ],
                      ),
                    ),
                  ] else if (response.data != null) ...[
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.body(
                            "Response Data",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          SizedBox(height: 8),
                          AppText.body(
                            response.data.toString(),
                            fontSize: 12.sp,
                            color: Colors.grey.shade700,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context); // Go back to previous screen
                },
                child: AppText.body(
                  "OK",
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: AppText.body(
              "$label:",
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: AppText.body(
              value,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardState = ref.watch(cardCreationProvider);
    final currentTotal = calculatedTotalAmount;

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

                // Important Notice
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.body(
                              "Document Requirements",
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue.shade900,
                            ),
                            SizedBox(height: 8),
                            AppText.body(
                              "• ID Card: Must be an image file (JPG, JPEG, or PNG)\n"
                              "• Utility Bill: Must be a PDF file",
                              fontSize: 13.sp,
                              color: Colors.blue.shade800,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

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

                // Document Upload Section
                AppText.body(
                  'Upload Required Documents',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: black,
                ),
                const SizedBox(height: 10),

                _buildDocumentSelector(
                  label: 'ID Card',
                  subtitle: 'Image file only (JPG, JPEG, PNG)',
                  icon: Icons.credit_card,
                  currentPath: _idCardPath,
                  onTap:
                      () => _pickFile(
                        (path) => setState(() => _idCardPath = path),
                        'ID Card',
                      ),
                ),

                const SizedBox(height: 15),

                _buildDocumentSelector(
                  label: 'Utility Bill',
                  subtitle: 'PDF file only',
                  icon: Icons.description,
                  currentPath: _utilityBillPath,
                  onTap:
                      () => _pickFile(
                        (path) => setState(() => _utilityBillPath = path),
                        'Utility Bill',
                      ),
                ),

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
    required String subtitle,
    required IconData icon,
    required String currentPath,
    required VoidCallback onTap,
  }) {
    final fileName =
        currentPath.split('/').isNotEmpty ? currentPath.split('/').last : '';
    final hasFile = currentPath.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile ? Colors.green : Colors.grey.shade400,
            width: hasFile ? 2 : 1,
          ),
          color: hasFile ? Colors.green.shade50 : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    hasFile
                        ? Colors.green.withOpacity(0.2)
                        : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                hasFile ? Icons.check_circle : icon,
                color: hasFile ? Colors.green : Colors.grey.shade600,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.body(
                    label,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: hasFile ? Colors.green.shade900 : black,
                  ),
                  const SizedBox(height: 4),
                  AppText.body(
                    hasFile ? fileName : subtitle,
                    fontSize: 12.sp,
                    color:
                        hasFile ? Colors.green.shade700 : Colors.grey.shade600,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            Icon(
              hasFile ? Icons.edit : Icons.upload_file,
              color: hasFile ? Colors.green : Colors.grey.shade600,
              size: 20,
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
