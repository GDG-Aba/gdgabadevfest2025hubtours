import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/controller/profile_update_provider/personal_info_provider.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_text_field.dart';
import '../../widgets/custom_appbar.dart';

class UpdatePersonalInfo extends ConsumerStatefulWidget {
  const UpdatePersonalInfo({super.key});

  @override
  ConsumerState<UpdatePersonalInfo> createState() => _UpdatePersonalInfoState();
}

class _UpdatePersonalInfoState extends ConsumerState<UpdatePersonalInfo> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _newProfileImageFilePath;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(personalInfoNotifierProvider);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _preFillControllers(PersonalData data) {
    _nameController.text = data.fullname;
    _phoneController.text = data.phoneNumber;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        _newProfileImageFilePath = pickedFile.path;
      });

      // if (mounted) {
      //   ref
      //       .read(notificationNotifierProvider.notifier)
      //       .show(
      //         NotificationData(
      //           title: 'Success!',
      //           message: 'Image selected. Click "Update Profile" to save.',
      //           color: Colors.green,
      //           icon: Icons.check,
      //         ),
      //       );
      // }
    }
  }

  Future<void> _handleUpdate(BuildContext context) async {
    if (!mounted) return;

    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: 'Name and Phone fields cannot be empty.',
              color: Colors.red,
              icon: Icons.error,
            ),
          );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    final notifier = ref.read(personalInfoNotifierProvider.notifier);
    String resultMessage = 'Update failed.';

    try {
      resultMessage = await notifier.updatePersonalInfo(
        fullname: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        profileImageFilePath: _newProfileImageFilePath,
      );

      if (mounted) {
        setState(() {
          _newProfileImageFilePath = null;
        });
      }

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Success!',
              message: resultMessage,
              color: Colors.green,
              icon: Icons.check,
            ),
          );

      if (mounted) {
        context.go('/homeNav');
      }
    } catch (e) {
      resultMessage =
          e.toString().contains('Exception:')
              ? e.toString().split('Exception: ')[1].split('\n')[0]
              : 'Update failed. Check connection.';

      ref
          .read(notificationNotifierProvider.notifier)
          .show(
            NotificationData(
              title: 'Error!',
              message: resultMessage,
              color: Colors.red,
              icon: Icons.error,
            ),
          );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Widget _buildProfileImage(String? networkUrl) {
    // Priority: Local file > Network URL > Default placeholder
    if (_newProfileImageFilePath != null &&
        _newProfileImageFilePath!.isNotEmpty) {
      return ClipOval(
        child: Image.file(
          File(_newProfileImageFilePath!),
          width: 80.w,
          height: 80.w,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              userImg,
              width: 80.w,
              height: 80.w,
              fit: BoxFit.cover,
            );
          },
        ),
      );
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          networkUrl,
          width: 80.w,
          height: 80.w,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return SizedBox(
              width: 80.w,
              height: 80.w,
              child: Center(
                child: CircularProgressIndicator(
                  value:
                      loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              userImg,
              width: 80.w,
              height: 80.w,
              fit: BoxFit.cover,
            );
          },
        ),
      );
    } else {
      return ClipOval(
        child: Image.asset(
          userImg,
          width: 80.w,
          height: 80.w,
          fit: BoxFit.cover,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(personalInfoNotifierProvider);

    ref.listen<AsyncValue<PersonalData>>(personalInfoNotifierProvider, (
      previous,
      next,
    ) {
      if (next.hasValue && next.value!.isValid && !_isUpdating) {
        _preFillControllers(next.value!);
      }
    });

    final String? networkUrl = asyncData.value?.profileImageUrl;

    return Scaffold(
      appBar: const CustomAppbar(title: 'Update Personal Info'),
      body: Stack(
        children: [
          if (asyncData.hasValue)
            Padding(
              padding: EdgeInsets.all(24.w),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickImage,
                            child: Stack(
                              children: [
                                _buildProfileImage(networkUrl),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xffDDF2B4),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.black,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 12.h),
                          InkWell(
                            onTap: _pickImage,
                            child: AppText.body(
                              _newProfileImageFilePath != null
                                  ? 'Image Selected (Tap to Change)'
                                  : 'Change Profile Picture',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30.h),

                    AppText.body(
                      'Full Name',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 8.h),
                    AppTextField1(
                      controller: _nameController,
                      hint: 'Enter your full name',
                      keyboardType: TextInputType.name,
                    ),
                    SizedBox(height: 20.h),

                    AppText.body(
                      'Phone Number',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 8.h),
                    AppTextField1(
                      controller: _phoneController,
                      hint: 'Enter your phone number',
                      keyboardType: TextInputType.phone,
                    ),

                    SizedBox(height: 40.h),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            asyncData.isLoading || _isUpdating
                                ? null
                                : () => _handleUpdate(context),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child:
                            _isUpdating
                                ? SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                                : AppText.body(
                                  'Update Profile',
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (asyncData.isLoading && !_isUpdating)
            Container(
              color: Colors.white.withOpacity(0.9),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.blue),
                    SizedBox(height: 16),
                    AppText.body(
                      'Loading your profile details...',
                      fontSize: 14.sp,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
            ),

          if (asyncData.hasError)
            Center(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 40,
                    ),
                    SizedBox(height: 10.h),
                    AppText.body(
                      'Error loading profile: ${asyncData.error.toString()}',
                      color: Colors.red,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20.h),
                    TextButton(
                      onPressed:
                          () => ref.invalidate(personalInfoNotifierProvider),
                      child: AppText.body('Retry', color: Colors.blue),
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
