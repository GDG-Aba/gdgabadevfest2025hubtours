import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';

import '../../widgets/app_button.dart';

// --- MOCK PLACEHOLDERS FOR EXTERNAL DEPENDENCIES ---
// NOTE: Replace these with your actual imports in your project.

class FixFundingIssuesScreen extends ConsumerStatefulWidget {
  const FixFundingIssuesScreen({super.key});

  @override
  ConsumerState<FixFundingIssuesScreen> createState() =>
      _FixFundingIssuesScreenState();
}

class _FixFundingIssuesScreenState
    extends ConsumerState<FixFundingIssuesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _refController = TextEditingController();
  final _dateController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isLoading = false;

  // The URL path for the Django API endpoint
  static const String _fundingIssueUrl = 'funding';

  @override
  void dispose() {
    _amountController.dispose();
    _refController.dispose();
    _dateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000), // Start from the year 2000
      lastDate: DateTime.now(), // Cannot pick a future date
    );

    if (picked != null) {
      setState(() {
        // Format the date as YYYY-MM-DD (e.g., 2024-05-15)
        _dateController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _submitIssue() async {
    // 1. Validate Form
    if (!_formKey.currentState!.validate()) return;

    // The Django view requires: deposit_amount, reference_id, issue_description
    final payload = {
      'deposit_amount': double.tryParse(_amountController.text.trim()) ?? 0.0,
      'reference_id': _refController.text.trim(),
      'issue_description': _descriptionController.text.trim(),
      // 'date_of_deposit': _dateController.text.trim(), // Include if your Django model supports it
    };

    // Safety check for amount
    if (payload['deposit_amount'] == 0.0) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Invalid Amount',
              message: 'Please enter a valid deposit amount.',
              color: Colors.orange,
              icon: Icons.warning,
            ),
          );
      return;
    }

    setState(() => _isLoading = true);
    final dio = ref.read(authenticatedDioProvider);

    try {
      // 2. Make the POST request
      final response = await dio.post(_fundingIssueUrl, data: payload);

      // 3. Handle successful response (assuming Django returns 201 Created)
      if (response.statusCode == 201) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Submitted!',
                message:
                    response.data['message'] ??
                    'Your funding issue has been logged.',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        // Clear the form on successful submission
        _amountController.clear();
        _refController.clear();
        _dateController.clear();
        _descriptionController.clear();
      } else {
        // Handle unexpected success status codes
        throw Exception('Unexpected response status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // 4. Handle Dio-specific errors (e.g., network issues, 400/500 from server)
      final errorMessage =
          e.response?.data?['error'] ??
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
    return Scaffold(
      appBar: const CustomAppbar(title: "Fix Funding Issues"),
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.body(
                    "Tell us about your missing deposit.",
                    fontSize: 16,
                    color: Colors.black,
                  ),
                  SizedBox(height: 20),
                  AppTextField1(
                    controller: _amountController,
                    hint: "Deposit Amount (e.g., 5000.00)",
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 15),
                  AppTextField1(
                    controller: _refController,
                    hint: "Transaction Reference/Receipt ID",
                  ),
                  SizedBox(height: 15),
                  AppTextField1(
                    controller: _dateController,
                    hint: "Date of Deposit (YYYY-MM-DD)",
                    readOnly: true, // Prevents manual typing
                    onTap: () => _selectDate(context), // Opens the calendar
                  ),
                  SizedBox(height: 15),
                  AppTextField1(
                    controller: _descriptionController,
                    hint:
                        "Brief explanation of the issue (e.g., Bank debited but MaxPlug not credited)",
                    maxLines: 4,
                  ),
                  SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      title:
                          _isLoading ? "Submitting..." : "Submit Funding Issue",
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
