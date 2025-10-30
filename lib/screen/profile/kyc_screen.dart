import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maxplug/constants/nigeria_locations.dart';
import 'package:maxplug/controller/kyc_provider/kyc_status_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/controller/verification_provider/verification_status_provider.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_button.dart';
import 'package:maxplug/widgets/app_text_field.dart';

class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  // Map of field titles to their corresponding database keys and input types
  final List<Map<String, dynamic>> kycFields = [
    // Level 1 - Personal Details
    {
      'title': 'Add Home Address',
      'key': 'homeaddress',
      'isImage': false,
      'section': 'Personal Details - Level 1',
    },
    {
      'title': 'Add Date of Birth',
      'key': 'birthDate',
      'isImage': false,
      'section': 'Personal Details - Level 1',
    },
    {
      'title': 'NIN (National Identity Number)',
      'key': 'NIN',
      'isImage': false,
      'section': 'Personal Details - Level 1',
    },
    {
      'title': 'BVN (Bank Verification Number)',
      'key': 'BVN',
      'isImage': false,
      'section': 'Personal Details - Level 1',
    },
    // Level 2 - Documents
    {
      'title': 'Upload Your NIN Slip',
      'key': 'idcard',
      'isImage': true,
      'section': 'Documents - Level 2',
    },
    {
      'title': 'Upload Utility Bill',
      'key': 'utilitybillimage',
      'isImage': true,
      'section': 'Documents - Level 2',
    },
    {
      'title': 'Your Passport Photograph',
      'key': 'passportphotograph',
      'isImage': true,
      'section': 'Documents - Level 2',
    },
  ];

  // Helper to get the verification status based on the key
  bool _getVerificationStatus(KycStatusModel data, String key) {
    switch (key) {
      case 'homeaddress':
        return data.isAddressVerified;
      case 'birthDate':
        return data.isBirthDateVerified;
      case 'NIN':
        return data.isNINVerified;
      case 'BVN':
        return data.isBVNVerified;
      case 'idcard':
        return data.isIdCardVerified;
      case 'utilitybillimage':
        return data.isUtilityBillVerified;
      case 'passportphotograph':
        return data.passportPhotoVerified;
      default:
        return false;
    }
  }

  // Check if all Level 1 fields are completed (filled out by user)
  bool _isLevel1Complete(KycStatusModel data) {
    return data.isAddressVerified &&
        data.isBirthDateVerified &&
        data.isNINVerified &&
        data.isBVNVerified;
  }

  // Check if all Level 2 fields are completed (filled out by user)
  bool _isLevel2Complete(KycStatusModel data) {
    return data.isIdCardVerified &&
        data.isUtilityBillVerified &&
        data.passportPhotoVerified;
  }

  // Get incomplete fields for Level 1
  List<String> _getIncompleteLevel1Fields(KycStatusModel data) {
    List<String> incomplete = [];
    if (!data.isAddressVerified) incomplete.add('Home Address');
    if (!data.isBirthDateVerified) incomplete.add('Date of Birth');
    if (!data.isNINVerified) incomplete.add('NIN');
    if (!data.isBVNVerified) incomplete.add('BVN');
    return incomplete;
  }

  // Get incomplete fields for Level 2
  List<String> _getIncompleteLevel2Fields(KycStatusModel data) {
    List<String> incomplete = [];
    if (!data.isIdCardVerified) incomplete.add('NIN Slip');
    if (!data.isUtilityBillVerified) incomplete.add('Utility Bill');
    if (!data.passportPhotoVerified) incomplete.add('Passport Photograph');
    return incomplete;
  }

  // Check external approval status from storage
  Future<bool> _isLevel1Approved() async {
    final status = await _storage.read(key: 'levelonekycapproval');
    return status == 'true';
  }

  Future<bool> _isLevel2Approved() async {
    final status = await _storage.read(key: 'leveltwokycapproval');
    return status == 'true';
  }

  // Get error message from storage
  Future<String?> _getLevel1ErrorMessage() async {
    return await _storage.read(key: 'levelonekycerror');
  }

  Future<String?> _getLevel2ErrorMessage() async {
    return await _storage.read(key: 'leveltwokycerror');
  }

  @override
  Widget build(BuildContext context) {
    final kycAsyncValue = ref.watch(kycStatusNotifierProvider);
    final verificationResult = ref.watch(verificationControllerProvider);

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   ref.invalidate(verificationStatusNotifierProvider);
    // });
    if (verificationResult != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Clear the result after showing
        ref.read(verificationControllerProvider.notifier).clearResult();
      });
    }

    return Scaffold(
      appBar: const CustomAppbar(title: "KYC Verification"),
      backgroundColor: scaffoldBackgroundColor,
      body: Stack(
        children: [
          kycAsyncValue.when(
            loading:
                () => const Center(
                  child: CircularProgressIndicator(color: primary),
                ),
            error:
                (e, st) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText.body('Error fetching KYC status'),
                        TextButton(
                          onPressed:
                              () => ref.invalidate(kycStatusNotifierProvider),
                          child: AppText.body('Retry', color: primary),
                        ),
                      ],
                    ),
                  ),
                ),
            data:
                (kycData) => FutureBuilder(
                  future: Future.wait([
                    _isLevel1Approved(),
                    _isLevel2Approved(),
                    _getLevel1ErrorMessage(),
                    _getLevel2ErrorMessage(),
                  ]),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: primary),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: AppText.body('Error loading approval status'),
                      );
                    }

                    final level1Approved = snapshot.data?[0] as bool? ?? false;
                    final level2Approved = snapshot.data?[1] as bool? ?? false;
                    final level1Error = snapshot.data?[2] as String?;
                    final level2Error = snapshot.data?[3] as String?;

                    return _buildKycBody(
                      context,
                      kycData,
                      level1Approved,
                      level2Approved,
                      level1Error,
                      level2Error,
                    );
                  },
                ),
          ),
          const NotificationTab(),
        ],
      ),
    );
  }

  Widget _buildKycBody(
    BuildContext context,
    KycStatusModel kycData,
    bool level1Approved,
    bool level2Approved,
    String? level1Error,
    String? level2Error,
  ) {
    final level1Complete = _isLevel1Complete(kycData);
    final level2Complete = _isLevel2Complete(kycData);
    final isKycComplete = kycData.isKycComplete;

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LEVEL 1 SECTION
                  _buildLevelSection(
                    context: context,
                    title: 'Level 1 - Personal Details',
                    isComplete: level1Complete,
                    isApproved: level1Approved,
                    kycData: kycData,
                    sectionKey: 'Personal Details - Level 1',
                    levelNumber: 1,
                    errorMessage: level1Error,
                  ),

                  SizedBox(height: 24.h),

                  // LEVEL 2 SECTION - Only enabled if Level 1 is approved
                  _buildLevelSection(
                    context: context,
                    title: 'Level 2 - Documents',
                    isComplete: level2Complete,
                    isApproved: level2Approved,
                    kycData: kycData,
                    sectionKey: 'Documents - Level 2',
                    levelNumber: 2,
                    errorMessage: level2Error,
                    isEnabled:
                        level1Approved, // Level 2 only enabled if Level 1 is approved
                  ),

                  SizedBox(height: 32.h),

                  // FINAL VERIFICATION BUTTON
                  if (level1Approved && level2Approved)
                    Column(
                      children: [
                        AppButton.primary(
                          title:
                              isKycComplete
                                  ? "Verification Complete ✅"
                                  : "Get Verification Tag",
                          onTap:
                              isKycComplete
                                  ? null
                                  : () {
                                    ref.invalidate(
                                      verificationStatusNotifierProvider,
                                    );
                                  },
                        ),
                        SizedBox(height: 8.h),
                        if (isKycComplete)
                          AppText.body(
                            'Your profile is now verified!',
                            color: Colors.green,
                            fontSize: 14.sp,
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelSection({
    required BuildContext context,
    required String title,
    required bool isComplete,
    required bool isApproved,
    required KycStatusModel kycData,
    required String sectionKey,
    required int levelNumber,
    String? errorMessage,
    bool isEnabled = true,
    // REMOVED: isEnabled parameter - all sections are always editable
  }) {
    final sectionItems =
        kycFields.where((item) => item['section'] == sectionKey).toList();

    final incompleteFields =
        levelNumber == 1
            ? _getIncompleteLevel1Fields(kycData)
            : _getIncompleteLevel2Fields(kycData);

    // Determine section status
    final String status;
    final Color statusColor;

    if (isApproved) {
      status = 'Approved';
      statusColor = Colors.green;
    } else if (isComplete) {
      status = 'Pending';
      statusColor = Colors.orange;
    } else {
      status = 'In Progress';
      statusColor = Colors.blue;
    }

    return Container(
      decoration: BoxDecoration(
        color: scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isEnabled ? Colors.grey.shade300 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SECTION HEADER WITH APPROVAL STATUS
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            decoration: BoxDecoration(
              color:
                  isApproved
                      ? Colors.green.shade50
                      : (isComplete
                          ? Colors.orange.shade50
                          : Colors.blue.shade50),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (isApproved)
                      Icon(Icons.verified, color: Colors.green, size: 20.r),
                    SizedBox(width: 8.w),
                    AppText.body(
                      title,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: AppText.body(
                    status,
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // SECTION ITEMS
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              children: [
                ...sectionItems.map((item) {
                  return Opacity(
                    opacity: isEnabled ? 1.0 : 0.5,
                    child: _buildSettingsItem(
                      title: item['title'] as String,
                      keyName: item['key'] as String,
                      isImage: item['isImage'] as bool,
                      isVerified: _getVerificationStatus(
                        kycData,
                        item['key'] as String,
                      ),
                      onTap:
                          () =>
                              item['isImage']
                                  ? _showImagePickerDialog(
                                    context,
                                    item['title'],
                                    item['key'],
                                  )
                                  : _showDataInputDialog(
                                    context,
                                    item['title'],
                                    item['key'],
                                    kycData,
                                  ),
                    ),
                  );
                }),

                SizedBox(height: 16.h),

                // INCOMPLETE FIELDS NOTE
                if (incompleteFields.isNotEmpty && !isComplete)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.orange,
                              size: 16.r,
                            ),
                            SizedBox(width: 8.w),
                            AppText.body(
                              'Fields to complete:',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange.shade800,
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        AppText.body(
                          incompleteFields.join(', '),
                          fontSize: 13.sp,
                          color: Colors.orange.shade700,
                        ),
                      ],
                    ),
                  ),

                // ERROR MESSAGE (if submission failed)
                if (errorMessage != null && isComplete && !isApproved)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 16.r,
                            ),
                            SizedBox(width: 8.w),
                            AppText.body(
                              'Verification Failed:',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade800,
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        AppText.body(
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          errorMessage,
                          fontSize: 13.sp,
                          color: Colors.red.shade700,
                        ),
                      ],
                    ),
                  ),

                // SUBMISSION/RETRY BUTTON
                if (isComplete && !isApproved)
                  Column(
                    children: [
                      SizedBox(height: 16.h),
                      AppButton.primary(
                        title:
                            errorMessage != null
                                ? "Retry Verification"
                                : "Submit for Verification",
                        onTap: () {
                          _requestLevelVerification(context, levelNumber);
                        },
                      ),
                    ],
                  ),

                // RE-VERIFICATION BUTTON (if already approved)
                if (isApproved)
                  Column(
                    children: [
                      SizedBox(height: 16.h),
                      AppButton.primary(
                        title: "Level One Verification Was Successfull",
                        onTap: () {
                          // _requestLevelVerification(context, levelNumber);
                        },
                      ),
                    ],
                  ),

                // DISABLED MESSAGE FOR LEVEL 2
                if (levelNumber == 2 && !isEnabled)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: Colors.grey,
                          size: 16.r,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: AppText.body(
                            'Complete Level 1 verification to unlock Level 2',
                            fontSize: 13.sp,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required String title,
    required String keyName,
    required bool isImage,
    required bool isVerified,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: AppText.body(title, fontSize: 15.sp, color: black)),
            Row(
              children: [
                if (isVerified)
                  Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green.shade600,
                      size: 20.r,
                    ),
                  ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey, // Always enabled color
                  size: 20.r,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestLevelVerification(
    BuildContext context,
    int levelNumber,
  ) async {
    print('_requestLevelVerification CALLED');
    print('_requestLevelVerification CALLED');
    final verificationController = ref.read(
      verificationControllerProvider.notifier,
    );
    ref.invalidate(verificationStatusNotifierProvider);

    ref
        .read(notificationNotifierProvider.notifier)
        .show(
          NotificationData(
            title: 'Verification Requested!',
            message: 'Level $levelNumber verification request sent.',
            color: Colors.blue,
            icon: Icons.verified_user,
          ),
        );

    try {
      print('levelNumber');
      print('levelNumber');
      print(levelNumber);
      final result =
          levelNumber == 1
              ? await verificationController.submitLevelOneVerification()
              : await verificationController.submitLevelTwoVerification();

      // Show notification based on result
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title:
                  result['success'] == true
                      ? 'Success!'
                      : 'Verification Failed',
              message: result['message'] ?? '',
              color: result['success'] == true ? Colors.green : Colors.red,
              icon: result['success'] == true ? Icons.check : Icons.error,
            ),
          );

      // Invalidate providers to refresh data
      ref.invalidate(verificationStatusNotifierProvider);
      ref.invalidate(kycStatusNotifierProvider);
    } catch (e) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Failed to submit verification: $e',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    }
  }

  // --- DIALOGS IMPLEMENTATION ---
  // [Keep all your existing dialog methods exactly as they are]
  Future<void> _showDataInputDialog(
    BuildContext context,
    String title,
    String keyName,
    KycStatusModel currentData,
  ) async {
    if (keyName == 'homeaddress') {
      return _showAddressDialog(context, title, keyName, currentData);
    } else if (keyName == 'birthDate') {
      return _showBirthDateDialog(context, title, keyName, currentData);
    }
    return _showSimpleTextInputDialog(context, title, keyName, currentData);
  }

  Future<void> _showSimpleTextInputDialog(
    BuildContext context,
    String title,
    String keyName,
    KycStatusModel currentData,
  ) async {
    final controller = TextEditingController();
    String initialValue = '';

    switch (keyName) {
      case 'NIN':
        initialValue = currentData.NIN?.toString() ?? '';
        break;
      case 'BVN':
        initialValue = currentData.BVN?.toString() ?? '';
        break;
    }
    controller.text = initialValue;

    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            bool isFieldFilled = controller.text.trim().isNotEmpty;
            final notifier = ref.read(kycStatusNotifierProvider.notifier);
            bool localLoading = false;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              title: AppText.body(title, fontWeight: FontWeight.bold),
              content: AppTextField1(
                controller: controller,
                hint: title,
                keyboardType:
                    (keyName == 'NIN' || keyName == 'BVN')
                        ? TextInputType.number
                        : TextInputType.streetAddress,
                onChanged: (value) {
                  setDialogState(() {
                    isFieldFilled = value?.trim().isNotEmpty == true;
                  });
                },
              ),
              actions: <Widget>[
                TextButton(
                  child: AppText.body('Cancel', color: black),
                  onPressed:
                      localLoading
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  onPressed:
                      localLoading || !isFieldFilled
                          ? null
                          : () async {
                            if (controller.text.trim().isEmpty) {
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    const NotificationData(
                                      title: 'Error!',
                                      message: 'Field cannot be empty.',
                                      color: Colors.red,
                                      icon: Icons.info_outline,
                                    ),
                                  );
                              return;
                            }

                            setDialogState(() {
                              localLoading = true;
                            });

                            try {
                              final result = await notifier.updateKycField(
                                fieldKey: keyName,
                                textValue: controller.text.trim(),
                                combinedData: null,
                              );

                              setDialogState(() {
                                localLoading = false;
                              });

                              if (result.contains('success')) {
                                Navigator.of(dialogContext).pop();
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Success!',
                                        message: result,
                                        color: Colors.green,
                                        icon: Icons.check,
                                      ),
                                    );
                              } else {
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Error!',
                                        message: 'Update failed: $result',
                                        color: Colors.red,
                                        icon: Icons.error,
                                      ),
                                    );
                              }
                            } catch (e) {
                              setDialogState(() {
                                localLoading = false;
                              });

                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: 'Error: $e',
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                            }
                          },
                  child:
                      localLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: white,
                              strokeWidth: 2,
                            ),
                          )
                          : AppText.body('Submit', color: white),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // [Keep all other dialog methods exactly as they were...]
  Future<void> _showBirthDateDialog(
    BuildContext context,
    String title,
    String keyName,
    KycStatusModel currentData,
  ) async {
    DateTime? selectedDate;
    if (currentData.birthDate?.isNotEmpty == true) {
      selectedDate = DateTime.tryParse(currentData.birthDate!);
    }

    String _formatDate(DateTime date) {
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }

    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            bool localLoading = false;
            final notifier = ref.read(kycStatusNotifierProvider.notifier);

            final currentDisplayDate =
                selectedDate != null
                    ? _formatDate(selectedDate!)
                    : 'Select Date';

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              title: AppText.body(title, fontWeight: FontWeight.bold),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.body(currentDisplayDate),
                  TextButton(
                    onPressed:
                        localLoading
                            ? null
                            : () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    selectedDate ??
                                    DateTime.now().subtract(
                                      const Duration(days: 365 * 18),
                                    ),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                setDialogState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                    child: AppText.body('Pick Date', color: primary),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  child: AppText.body('Cancel', color: black),
                  onPressed:
                      localLoading
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  onPressed:
                      localLoading || selectedDate == null
                          ? null
                          : () async {
                            final dateValue = _formatDate(selectedDate!);

                            setDialogState(() {
                              localLoading = true;
                            });

                            try {
                              final result = await notifier.updateKycField(
                                fieldKey: 'birth_date',
                                textValue: dateValue,
                                combinedData: null,
                              );

                              setDialogState(() {
                                localLoading = false;
                              });

                              if (result.contains('success')) {
                                Navigator.of(dialogContext).pop();
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Success!',
                                        message: result,
                                        color: Colors.green,
                                        icon: Icons.check,
                                      ),
                                    );
                              } else {
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Error!',
                                        message: 'Update failed: $result',
                                        color: Colors.red,
                                        icon: Icons.error,
                                      ),
                                    );
                              }
                            } catch (e) {
                              setDialogState(() {
                                localLoading = false;
                              });

                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: 'Error: $e',
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                            }
                          },
                  child:
                      localLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: white,
                              strokeWidth: 2,
                            ),
                          )
                          : AppText.body('Submit', color: white),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAddressDialog(
    BuildContext context,
    String title,
    String keyName,
    KycStatusModel currentData,
  ) async {
    String? selectedState =
        currentData.addressState?.isNotEmpty == true
            ? currentData.addressState
            : null;
    String? selectedCity =
        currentData.city?.isNotEmpty == true ? currentData.city : null;
    final addressController = TextEditingController(
      text: currentData.streetAddress ?? '',
    );

    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            bool areAllFieldsFilled =
                selectedState != null &&
                selectedCity != null &&
                addressController.text.trim().isNotEmpty;

            bool localLoading = false;
            final notifier = ref.read(kycStatusNotifierProvider.notifier);

            final List<String> availableCities =
                selectedState != null
                    ? (nigeriaLocations[selectedState] ?? [])
                    : [];

            void updateSelectedState(String? newValue) {
              setDialogState(() {
                selectedState = newValue;
                selectedCity = null;
                areAllFieldsFilled =
                    selectedState != null &&
                    selectedCity != null &&
                    addressController.text.trim().isNotEmpty;
              });
            }

            void updateSelectedCity(String? newValue) {
              setDialogState(() {
                selectedCity = newValue;
                areAllFieldsFilled =
                    selectedState != null &&
                    selectedCity != null &&
                    addressController.text.trim().isNotEmpty;
              });
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              title: AppText.body(title, fontWeight: FontWeight.bold),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDropdownField(
                      context,
                      'Select State',
                      selectedState,
                      nigerianStates,
                      updateSelectedState,
                    ),
                    SizedBox(height: 15.h),
                    _buildDropdownField(
                      context,
                      selectedState == null
                          ? 'Select State first'
                          : 'Select City',
                      selectedCity,
                      availableCities,
                      updateSelectedCity,
                      enabled: selectedState != null,
                    ),
                    SizedBox(height: 15.h),
                    AppTextField1(
                      controller: addressController,
                      hint: 'Street Address',
                      keyboardType: TextInputType.streetAddress,
                      validator:
                          (v) => v?.trim().isEmpty == true ? 'Required' : null,
                      onChanged: (value) {
                        setDialogState(() {
                          areAllFieldsFilled =
                              selectedState != null &&
                              selectedCity != null &&
                              addressController.text.trim().isNotEmpty;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: AppText.body('Cancel', color: black),
                  onPressed:
                      localLoading
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  onPressed:
                      localLoading || !areAllFieldsFilled
                          ? null
                          : () async {
                            if (selectedState == null ||
                                selectedCity == null ||
                                addressController.text.trim().isEmpty) {
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message:
                                          'All address fields are required.',
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                              return;
                            }

                            setDialogState(() {
                              localLoading = true;
                            });

                            try {
                              final result = await notifier.updateKycField(
                                fieldKey: 'homeaddress',
                                combinedData: {
                                  'state': selectedState!,
                                  'city': selectedCity!,
                                  'address': addressController.text.trim(),
                                },
                              );

                              setDialogState(() {
                                localLoading = false;
                              });

                              if (result.contains('success')) {
                                Navigator.of(dialogContext).pop();
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Success!',
                                        message: result,
                                        color: Colors.green,
                                        icon: Icons.check,
                                      ),
                                    );
                              } else {
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Error!',
                                        message: 'Update failed: $result',
                                        color: Colors.red,
                                        icon: Icons.error,
                                      ),
                                    );
                              }
                            } catch (e) {
                              setDialogState(() {
                                localLoading = false;
                              });

                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: 'Error: $e',
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                            }
                          },
                  child:
                      localLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: white,
                              strokeWidth: 2,
                            ),
                          )
                          : AppText.body('Submit', color: white),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showImagePickerDialog(
    BuildContext context,
    String title,
    String keyName,
  ) async {
    File? pickedImageFile;

    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            bool localLoading = false;
            final notifier = ref.read(kycStatusNotifierProvider.notifier);

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              title: AppText.body(title, fontWeight: FontWeight.bold),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Image Preview Area
                    Container(
                      height: 150.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child:
                          pickedImageFile != null
                              ? ClipRRect(
                                borderRadius: BorderRadius.circular(12.r),
                                child: Image.file(
                                  pickedImageFile!,
                                  fit: BoxFit.cover,
                                ),
                              )
                              : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.photo,
                                      size: 40.r,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 8.h),
                                    AppText.body(
                                      'No image selected',
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),
                              ),
                    ),
                    SizedBox(height: 15.h),
                    // Image Picker Button
                    AppButton.primary(
                      title:
                          pickedImageFile == null
                              ? 'Select Image'
                              : 'Change Image',
                      onTap:
                          localLoading
                              ? null
                              : () async {
                                final picker = ImagePicker();
                                final XFile? xFile = await picker.pickImage(
                                  source: ImageSource.gallery,
                                );
                                if (xFile != null) {
                                  setDialogState(() {
                                    pickedImageFile = File(xFile.path);
                                  });
                                }
                              },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: AppText.body('Cancel', color: black),
                  onPressed:
                      localLoading
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                ),
                ElevatedButton(
                  onPressed:
                      localLoading || pickedImageFile == null
                          ? null
                          : () async {
                            setDialogState(() {
                              localLoading = true;
                            });

                            try {
                              final result = await notifier.updateKycField(
                                fieldKey: keyName,
                                imageFile: pickedImageFile!,
                                combinedData: null,
                              );

                              setDialogState(() {
                                localLoading = false;
                              });

                              if (result.contains('success')) {
                                Navigator.of(dialogContext).pop();
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Success!',
                                        message: result,
                                        color: Colors.green,
                                        icon: Icons.check,
                                      ),
                                    );
                              } else {
                                ref
                                    .read(notificationNotifierProvider.notifier)
                                    .show(
                                      NotificationData(
                                        title: 'Error!',
                                        message: 'Upload failed: $result',
                                        color: Colors.red,
                                        icon: Icons.error,
                                      ),
                                    );
                              }
                            } catch (e) {
                              setDialogState(() {
                                localLoading = false;
                              });
                              Navigator.of(dialogContext).pop();

                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Error!',
                                      message: 'Upload error: $e',
                                      color: Colors.red,
                                      icon: Icons.error,
                                    ),
                                  );
                            }
                          },
                  child:
                      localLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: white,
                              strokeWidth: 2,
                            ),
                          )
                          : AppText.body('Upload', color: Colors.white),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDropdownField(
    BuildContext context,
    String hint,
    String? value,
    List<String> items,
    void Function(String?) onChanged, {
    bool enabled = true,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: AppText.body(hint, fontSize: 14.sp, color: Colors.grey),
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items:
          items
              .map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: AppText.body(type, fontSize: 14.sp, color: black),
                ),
              )
              .toList(),
      onChanged: enabled ? onChanged : null,
      validator: (v) => v == null ? 'Required' : null,
      menuMaxHeight: 300,
    );
  }
}
