import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// Dio and Model Imports
import 'package:dio/dio.dart';
import 'package:maxplug/constants/accountdeletionmodel.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
// Existing MaxPlug Imports
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// Assuming:
// - AppText, AppTextField1, AppButton, CustomAppbar are available.
// - scaffoldBackgroundColor, white, black are available color constants.

class AccountDeletionScreen extends ConsumerStatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  ConsumerState<AccountDeletionScreen> createState() =>
      _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends ConsumerState<AccountDeletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  String? _selectedReason;
  bool _isLoading = false;

  static const String _deletionUrl = 'deletion';

  final List<String> _deletionReasons = const [
    'Security or privacy concerns',
    'Switching to a different service',
    'Too complicated or difficult to use',
    'Unsatisfactory features or performance',
    'High fees or pricing structure',
    'No longer need the service',
    'Other (Please specify below)',
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitDeletionRequest() async {
    if (!_formKey.currentState!.validate() || _selectedReason == null) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            const NotificationData(
              title: 'Validation Error',
              message: 'Please select a reason and provide detailed feedback.',
              color: Colors.red,
              icon: Icons.info_outline,
            ),
          );
      return;
    }

    setState(() => _isLoading = true);
    final dio = ref.read(authenticatedDioProvider);

    final requestModel = AccountDeletionRequestModel(
      primaryReason: _selectedReason!,
      detailedFeedback: _feedbackController.text.trim(),
      requestedAt: DateTime.now().toIso8601String(),
    );

    try {
      final response = await dio.post(
        _deletionUrl,
        data: requestModel.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Deletion Request Sent!',
                message:
                    response.data['message'] ??
                    'Your request has been received. You will receive an email confirmation shortly.',
                color: Colors.green,
                icon: Icons.check_circle,
              ),
            );
        // Clear form and navigate away or show confirmation dialog
        _feedbackController.clear();
        setState(() {
          _selectedReason = null;
        });
        // Navigator.of(context).popUntil((route) => route.isFirst); // Example navigation
      } else {
        throw Exception('Unexpected response status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      final message =
          e.response?.data?['detail'] ??
          e.response?.data?['error'] ??
          'Network error. Please try again later.';

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Submission Failed',
              message: 'Could not send request: $message',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } catch (e) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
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
    // Default color values in case constants are missing
    const Color defaultScaffoldColor = Color(0xFFF5F5F5);
    const Color defaultWhite = Colors.white;
    const Color defaultBlack = Colors.black;

    return Scaffold(
      appBar: const CustomAppbar(title: "Account Deletion"),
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
                    "We're sorry to see you go! Please tell us why you wish to delete your account. This feedback helps us improve.",
                    fontSize: 16.sp,
                    color: defaultBlack.withOpacity(0.7),
                  ),
                  SizedBox(height: 25.h),
                  AppText.body(
                    "Primary Reason for Deletion",
                    fontWeight: FontWeight.w600,
                    fontSize: 15.sp,
                  ),
                  SizedBox(height: 8.h),

                  // Dropdown for Reason
                  DropdownButtonFormField<String>(
                    value: _selectedReason,
                    hint: AppText.body("Select a reason..."),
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
                        _deletionReasons
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: AppText.body(type, fontSize: 14.sp),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() => _selectedReason = value);
                    },
                    validator:
                        (value) =>
                            value == null ? 'Please select a reason' : null,
                  ),
                  SizedBox(height: 20.h),
                  AppText.body(
                    "Detailed Feedback (Optional but appreciated)",
                    fontWeight: FontWeight.w600,
                    fontSize: 15.sp,
                  ),
                  SizedBox(height: 8.h),
                  AppTextField1(
                    controller: _feedbackController,
                    hint: "E.g., Missing features, specific issues faced...",
                    maxLines: 5,
                    validator: (value) {
                      if (_selectedReason == 'Other (Please specify below)' &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Please describe your reason for "Other"';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 40.h),
                  AppText.body(
                    "Note: Account deletion is permanent and irreversible. All associated data will be removed.",
                    fontSize: 13.sp,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(height: 15.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      title:
                          _isLoading
                              ? "Sending Request..."
                              : "Confirm Account Deletion",
                      onTap: _isLoading ? null : _submitDeletionRequest,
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
