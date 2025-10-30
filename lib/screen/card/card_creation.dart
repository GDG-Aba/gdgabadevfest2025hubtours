import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/amount_formatter.dart';
import 'package:maxplug/utils/currency_formatter.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// Using ConsumerStatefulWidget to access Riverpod providers (like apiServiceProvider)
class CardCreationScreen extends ConsumerStatefulWidget {
  const CardCreationScreen({super.key});

  @override
  ConsumerState<CardCreationScreen> createState() => _CardCreationScreenState();
}

class _CardCreationScreenState extends ConsumerState<CardCreationScreen> {
  final TextEditingController _amountController = TextEditingController();
  bool _isLoading = false;

  // Card Creation State
  String _selectedCardType = 'Dollar'; // Default card type
  String _idCardPath = ''; // Actual path for ID Card file
  String _utilityBillPath = ''; // Actual path for Utility Bill file

  // Available card types for selection
  final List<String> cardTypes = ['Dollar', 'Naira'];

  @override
  void initState() {
    _amountController.addListener(() => setState(() {}));
    super.initState();
  }

  // Helper to calculate the amount displayed in the 'Total' section.
  double get calculatedTotalAmount {
    final amountText = _amountController.text.replaceAll(',', '');
    return double.tryParse(amountText) ?? 0.00;
  }

  // Helper to get currency symbol based on selected card type
  String get currencySymbol {
    return _selectedCardType == "Naira" ? '₦' : '\$';
  }

  // --- ACTUAL File Selection Logic using file_picker ---
  void _pickFile(Function(String) onPathSelected, String fileType) async {
    if (_isLoading) return; // Prevent multiple taps

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        // Allow common document and image types for KYC verification
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      // Check if a file was successfully picked
      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;

        onPathSelected(path);
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'File Selected',
                // Display the file name for confirmation
                message:
                    '$fileType selected successfully: ${result.files.single.name}',
                color: Colors.blue,
                icon: Icons.upload_file,
              ),
            );
      } else {
        // User canceled the picker
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Selection Canceled',
                message: 'No file selected for $fileType.',
                color: Colors.orange,
                icon: Icons.cancel,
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Handles the Card Creation API call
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

    if (_idCardPath.isEmpty || _utilityBillPath.isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Missing Documents',
              message: "Please select both ID Card and Utility Bill.",
              color: Colors.red,
              icon: Icons.warning_amber,
            ),
          );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final dio = ref.read(apiServiceProvider);

      // IMPORTANT: In a production environment, you would use FormData
      // and MultipartFile to send the actual file binary data.
      // E.g., 'id_card': await MultipartFile.fromFile(_idCardPath)
      // Since the requested API payload only expects file *paths* // (or mock strings like "sample_id.jpg") we submit the collected paths.

      final payload = {
        "card_type": _selectedCardType,
        "amount": amount,
        "id_card": _idCardPath, // Submitting the actual selected file path
        "utility_bill":
            _utilityBillPath, // Submitting the actual selected file path
      };

      print('Card Creation Payload: $payload');

      final response = await dio.post(
        'https://maxplug.xyz/app/service/virtual-cards',
        data: payload,
      );

      final responseData = response.data as Map<String, dynamic>?;

      // Check for API-level logical errors (200 OK status but error in body)
      if (responseData?['status'] == 'error') {
        final errorMessage =
            responseData?['message'] ?? 'Unknown card creation error.';
        if (mounted) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Creation Failed!',
                  message: errorMessage,
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
          return;
        }
      }

      // Success
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Success!',
                message: "Virtual Card created successfully!",
                color: Colors.green,
                icon: Icons.check,
              ),
            );
        // Navigate back after successful creation
        Navigator.pop(context);
      }
    } on DioException catch (e) {
      // Handle network errors and bad HTTP status codes
      final errorMessage =
          e.response?.data?['message'] ??
          'Card creation failed. Network error.';
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Creation Failed!',
                message: errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } catch (e) {
      // Handle unexpected errors
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: "An unexpected error occurred during card creation.",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  'Verification Documents',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: black,
                ),
                const SizedBox(height: 10),
                _buildDocumentSelector(
                  label: 'ID Card (Passport/Driver\'s License)',
                  currentPath: _idCardPath,
                  onTap:
                      () => _pickFile((path) => _idCardPath = path, 'ID Card'),
                ),
                const SizedBox(height: 15),
                _buildDocumentSelector(
                  label: 'Utility Bill (Address Proof)',
                  currentPath: _utilityBillPath,
                  onTap:
                      () => _pickFile(
                        (path) => _utilityBillPath = path,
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
                    title: _isLoading ? "Creating Card..." : "Create Card",
                    onTap: _isLoading ? null : _createCard,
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

  // Widget to build the Card Type Selector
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
              setState(() {
                _selectedCardType = newValue;
              });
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

  // Widget to build the Amount Input field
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

  // Widget to build the Document Selection button
  Widget _buildDocumentSelector({
    required String label,
    required String currentPath,
    required VoidCallback onTap,
  }) {
    // Determine the displayed file name from the full path
    final fileName =
        currentPath.split('/').isNotEmpty
            ? currentPath.split('/').last
            : 'Tap to select $label';

    return GestureDetector(
      onTap: _isLoading ? null : onTap,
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
