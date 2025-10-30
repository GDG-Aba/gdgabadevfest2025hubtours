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

// Assuming necessary dependencies (like AppText, AppTextField1, AppButton, etc.)
// are correctly imported or defined in your project environment.

class CardRelatedIssuesScreen extends ConsumerStatefulWidget {
  const CardRelatedIssuesScreen({super.key});

  @override
  ConsumerState<CardRelatedIssuesScreen> createState() =>
      _CardRelatedIssuesScreenState();
}

class _CardRelatedIssuesScreenState
    extends ConsumerState<CardRelatedIssuesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _issuedescription = TextEditingController();
  String? _selectedIssue;

  final List<String> _issueTypes = [
    'Lost or Stolen Card',
    'Activation/Deactivation Issue',
    'Card Transaction Failed',
    'Other Card Issue',
  ];
  bool _isLoading = false;

  // The URL path for the Django API endpoint
  static const String _cardIssueUrl = 'card';

  @override
  void dispose() {
    _descriptionController.dispose();
    _issuedescription.dispose();
    super.dispose();
  }

  Future<void> _submitIssue() async {
    // 1. Validation
    if (!_formKey.currentState!.validate() || _selectedIssue == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            const NotificationData(
              title: 'Validation Error',
              message: 'Please select an issue type and describe the problem.',
              color: Colors.red,
              icon: Icons.info_outline,
            ),
          );
      return;
    }

    setState(() => _isLoading = true);
    final dio = ref.read(authenticatedDioProvider);

    // Payload structure for the card issue API
    final payload = {
      'issue_category': _selectedIssue,
      'card_reference': _descriptionController.text.trim(),
      'issue_description': _issuedescription.text.trim(),
    };

    try {
      // 2. Make the POST request
      final response = await dio.post(_cardIssueUrl, data: payload);

      // 3. Handle successful response (assuming Django returns 201 Created or 200 OK)
      if (response.statusCode == 201 || response.statusCode == 200) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Submitted!',
                message:
                    response.data['message'] ??
                    'Your card issue has been received. We are investigating.',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );

        // Clear fields on success
        _descriptionController.clear();
        _issuedescription.clear();
        setState(() {
          _selectedIssue = null;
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
              message: 'Failed to submit card issue: $errorMessage',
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
    // Note: Assuming scaffoldBackgroundColor, black, and white are imported/defined
    const Color defaultScaffoldColor = Color(0xFFF5F5F5);
    const Color defaultWhite = Colors.white;
    const Color defaultBlack = Colors.black;

    return Scaffold(
      appBar: const CustomAppbar(title: "Card Related Issues"),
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
                    "Select the type of card issue and provide details.",
                    fontSize: 16.sp,
                    color: defaultBlack,
                  ),
                  SizedBox(height: 20.h),
                  // Dropdown for Issue Type
                  DropdownButtonFormField<String>(
                    value: _selectedIssue,
                    hint: AppText.body(
                      "Select Issue Type",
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
                        _issueTypes
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: AppText.body(
                                  type,
                                  fontSize: 14.sp,
                                  color: defaultBlack,
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() => _selectedIssue = value);
                    },
                    validator:
                        (value) =>
                            value == null
                                ? 'Please select an issue type'
                                : null,
                  ),
                  SizedBox(height: 15.h),
                  AppTextField1(
                    keyboardType: TextInputType.number,
                    controller: _descriptionController,
                    hint: "Card reference ID",
                  ),
                  SizedBox(height: 40.h),
                  AppTextField1(
                    maxLines: 5,
                    keyboardType: TextInputType.number,
                    controller: _issuedescription,
                    hint: "Descripion the issue here",
                  ),
                  SizedBox(height: 40.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      title: _isLoading ? "Submitting..." : "Submit Card Issue",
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
