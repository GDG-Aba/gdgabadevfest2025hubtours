import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import 'package:maxplug/widgets/custom_appbar.dart';
import 'package:maxplug/widgets/pin_sheet.dart';
// Import your bulk SMS provider here
// import 'package:maxplug/controller/bulk_sms_provider/bulk_sms_notifier.dart';
// import 'package:maxplug/controller/bulk_sms_provider/bulk_sms_state.dart';

class SendBulkSmsScreen extends ConsumerStatefulWidget {
  const SendBulkSmsScreen({super.key});

  @override
  ConsumerState<SendBulkSmsScreen> createState() => _SendBulkSmsScreenState();
}

class _SendBulkSmsScreenState extends ConsumerState<SendBulkSmsScreen> {
  final TextEditingController selectedSubject = TextEditingController();
  final TextEditingController senderController = TextEditingController();
  final TextEditingController bulkNumbersController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  bool isLoading = false;

  int get bulkNumbersCount {
    if (bulkNumbersController.text.isEmpty) return 0;
    final numbers =
        bulkNumbersController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
    return numbers.length;
  }

  int get messageWordCount {
    if (messageController.text.isEmpty) return 0;
    final words =
        messageController.text
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .toList();
    return words.length;
  }

  int get totalCost {
    if (bulkNumbersCount == 0 || messageWordCount == 0) return 0;
    final pricePerNumber = messageWordCount <= 30 ? 10 : 15;
    return bulkNumbersCount * pricePerNumber;
  }

  bool _isFormValid() {
    return selectedSubject.text.trim().isNotEmpty &&
        senderController.text.trim().isNotEmpty &&
        bulkNumbersController.text.trim().isNotEmpty &&
        messageController.text.trim().isNotEmpty;
  }

  Future<void> _sendBulkSms(String pin) async {
    setState(() {
      isLoading = true;
    });

    try {
      // Uncomment and use your actual provider
      // final response = await ref.read(bulkSmsNotifierProvider.notifier).sendBulkSms(
      //   service: "sms",
      //   pin: pin,
      //   senderName: senderController.text.trim(),
      //   subject: selectedSubject.text.trim(),
      //   message: messageController.text.trim(),
      //   bulkNumbers: bulkNumbersController.text.trim(),
      // );

      // For testing purposes, simulate a response
      await Future.delayed(const Duration(seconds: 2));
      final response = {
        "status": "success",
        "message": "Bulk SMS sent successfully to $bulkNumbersCount numbers",
      };

      print('Response: $response');

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'SMS Sent Successfully!',
              message: response['message'] ?? 'Bulk SMS sent successfully!',
              color: Colors.green,
              icon: Icons.check_circle,
            ),
          );

      // Clear fields after successful send
      setState(() {
        selectedSubject.clear();
        senderController.clear();
        bulkNumbersController.clear();
        messageController.clear();
      });
    } catch (e) {
      print('Error: $e');

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'SMS Failed!',
              message: e.toString().replaceAll('Exception: ', ''),
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _handleContinue() async {
    // Validate form before showing PIN
    if (!_isFormValid()) {
      if (selectedSubject.text.trim().isEmpty) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: "Please enter subject",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        return;
      }

      if (senderController.text.trim().isEmpty) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: "Please enter sender name",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        return;
      }

      if (bulkNumbersController.text.trim().isEmpty) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: "Please enter bulk numbers",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        return;
      }

      if (messageController.text.trim().isEmpty) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error!',
                message: "Please enter a message",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
        return;
      }
    }

    // Show PIN keypad
    String? pin = await PinKeypad.show(
      context,
      title: 'Secure Access',
      subtitle: 'Please enter your 4-digit PIN to send bulk SMS',
      accentColor: primary,
    );

    if (pin != null && pin.isNotEmpty) {
      // PIN entered successfully, proceed with sending SMS
      await _sendBulkSms(pin);
    } else {
      // PIN not entered
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: "PIN not entered. Transaction aborted.",
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  @override
  void initState() {
    super.initState();
    bulkNumbersController.addListener(() => setState(() {}));
    messageController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    selectedSubject.dispose();
    senderController.dispose();
    bulkNumbersController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      appBar: CustomAppbar(title: "Send Bulk SMS"),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  AppText.body(
                    "Subject",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    controller: selectedSubject,
                    keyboardType: TextInputType.text,
                    hint: "Enter Subject",
                  ),

                  SizedBox(height: 20.h),
                  AppText.body(
                    "Sender",
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    controller: senderController,
                    keyboardType: TextInputType.text,
                    hint: "Enter Sender Name",
                  ),

                  SizedBox(height: 20.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        "Bulk Numbers",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      AppText.body(
                        "$bulkNumbersCount numbers",
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    maxLines: 4,
                    controller: bulkNumbersController,
                    keyboardType: TextInputType.number,
                    hint: "Enter bulk numbers separated with commas",
                    formatter: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                    ],
                  ),

                  SizedBox(height: 20.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.body(
                        "Message",
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      AppText.body(
                        "$messageWordCount words",
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField2(
                    maxLines: 4,
                    controller: messageController,
                    keyboardType: TextInputType.text,
                    hint: "Enter Message",
                  ),

                  SizedBox(height: 20.h),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppButton.primary(
                      title: "Continue",
                      onTap: isLoading ? null : _handleContinue,
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
          const NotificationTab(),
        ],
      ),
    );
  }
}
