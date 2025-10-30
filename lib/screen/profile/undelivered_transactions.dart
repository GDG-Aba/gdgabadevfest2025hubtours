import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';

import '../../widgets/app_button.dart';

// Assuming the following constants/classes are defined in your imports:
// - scaffoldBackgroundColor
// - white
// - AppText, AppTextField1, AppButton, CustomAppbar, NotificationTab
// - NotificationData (from notification_state.dart)

class UndeliveredTransactionScreen extends ConsumerStatefulWidget {
  const UndeliveredTransactionScreen({super.key});

  @override
  ConsumerState<UndeliveredTransactionScreen> createState() =>
      _UndeliveredTransactionScreenState();
}

class _UndeliveredTransactionScreenState
    extends ConsumerState<UndeliveredTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _destinationController = TextEditingController();
  final _transactionIdController = TextEditingController();
  String? _selectedType;

  final List<String> _transactionTypes = [
    'Airtime Purchase',
    'Data Purchase',
    'Utility Bill Payment',
    'Money Transfer',
  ];
  bool _isLoading = false;

  // The URL path for the Django API endpoint
  static const String _transactionIssueUrl = 'transaction';

  @override
  void dispose() {
    _amountController.dispose();
    _destinationController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }

  Future<void> _submitIssue() async {
    // 1. Validation
    if (!_formKey.currentState!.validate() || _selectedType == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            const NotificationData(
              title: 'Validation Error',
              message: 'Please select a transaction type and fill all fields.',
              color: Colors.red,
              icon: Icons.info_outline,
            ),
          );
      return;
    }

    final double amount = double.tryParse(_amountController.text.trim()) ?? 0.0;

    // Safety check for amount
    if (amount <= 0.0) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            const NotificationData(
              title: 'Invalid Amount',
              message: 'Please enter a valid transaction amount.',
              color: Colors.orange,
              icon: Icons.warning,
            ),
          );
      return;
    }

    setState(() => _isLoading = true);

    final dio = ref.read(authenticatedDioProvider);

    // Payload structure matching the API requirements
    final payload = {
      'transaction_type': _selectedType,
      'amount': amount,
      'recipient_details': _destinationController.text.trim(),
      'transaction_id': _transactionIdController.text.trim(),
    };

    try {
      // 2. Make the POST request
      final response = await dio.post(_transactionIssueUrl, data: payload);

      // 3. Handle successful response (assuming Django returns 201 Created or 200 OK)
      if (response.statusCode == 201 || response.statusCode == 200) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Submitted!',
                message:
                    response.data['message'] ??
                    'Your transaction issue has been logged successfully.',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        // Clear fields on success
        _amountController.clear();
        _destinationController.clear();
        _transactionIdController.clear();
        setState(() {
          _selectedType = null;
        });
      } else {
        // Handle unexpected success status codes
        throw Exception('Unexpected response status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // 4. Handle Dio-specific errors
      final errorMessage =
          e.response?.data?['error'] ??
          e.response?.data?['detail'] ??
          'Network error or server failed to process request.';

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Failed to submit issue: $errorMessage',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      // 5. Handle all other unexpected errors
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Unexpected Error!',
              message: 'An unexpected error occurred: ${e.toString()}',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Note: Assuming scaffoldBackgroundColor and white are imported/defined
    const Color defaultScaffoldColor = Color(
      0xFFF5F5F5,
    ); // Default Flutter scaffold background
    const Color defaultWhite = Colors.white;

    return Scaffold(
      appBar: const CustomAppbar(title: "Undelivered Transaction"),
      backgroundColor: defaultScaffoldColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.body(
                    "We'll help you resolve failed transactions.",
                    fontSize: 16.sp,
                    color: Colors.black,
                  ),
                  SizedBox(height: 20.h),
                  // Dropdown for Transaction Type
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    hint: AppText.body(
                      "Select Transaction Type",
                      fontSize: 14.sp,
                      color: Colors.grey,
                    ),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: defaultWhite,
                    ),
                    items:
                        _transactionTypes
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: AppText.body(
                                  type,
                                  fontSize: 14.sp,
                                  color: Colors.black,
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() => _selectedType = value);
                    },
                    validator:
                        (value) =>
                            value == null ? 'Please select a type' : null,
                  ),
                  SizedBox(height: 15.h),
                  AppTextField1(
                    controller: _amountController,
                    hint: "Transaction Amount",
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 15.h),
                  AppTextField1(
                    controller: _destinationController,
                    hint: "Destination (Phone Number or Account)",
                    keyboardType: TextInputType.text,
                  ),
                  SizedBox(height: 15.h),
                  AppTextField1(
                    controller: _transactionIdController,
                    hint: "Transaction ID (From your MaxPlug history)",
                  ),
                  SizedBox(height: 40.h),
                  SizedBox(
                    // Note: AppButton.primary often assumes the width is handled by its parent
                    width: double.infinity,
                    child: AppButton.primary(
                      title:
                          _isLoading
                              ? "Submitting..."
                              : "Submit Transaction Issue",
                      onTap: _isLoading ? null : _submitIssue,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }
}
