import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
// Assuming this path is correct for your project structure
import 'package:maxplug/controller/profile_update_provider/personal_info_provider.dart';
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
    // Re-fetch on Page Reopen:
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

  // --- Image Picking Logic (Simplified check) ---
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      // We don't need the verbose check here. We'll handle the invalid path
      // where the image is actually rendered (in the build method)

      setState(() {
        _newProfileImageFilePath = pickedFile.path;
      });
      if (mounted) {
        // Only show success message if the path looks remotely valid to avoid confusion
        if (pickedFile.path.length > 10) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Error!',
                  message: 'Image selected. Ready to upload.',
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        } else {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Error!',
                  message: 'Warning: Placeholder image path received.',
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        }
      }
    }
  }

  // --- UPDATED: Handle Update Logic with GoRouter ---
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
      // 2. Call the update function
      resultMessage = await notifier.updatePersonalInfo(
        fullname: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        profileImageFilePath: _newProfileImageFilePath,
      );

      // 3. Clear the local image path state on success
      if (mounted) {
        setState(() {
          _newProfileImageFilePath = null;
        });
      }

      // 4. Show success feedback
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

      // 5. Navigate to the desired route using GoRouter!
      if (mounted) {
        context.go('/homeNav');
      }
    } catch (e) {
      // 6. Handle error (e is the exception thrown by the notifier)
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
      // 7. Stop loading state regardless of outcome
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  String? _getCompleteImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) {
      return null;
    }
    if (rawUrl.toLowerCase().startsWith('http://') ||
        rawUrl.toLowerCase().startsWith('https://')) {
      return rawUrl;
    }
    // Prepend https:// if no protocol is found
    return 'https:/$rawUrl';
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(personalInfoNotifierProvider);

    // Effect to pre-fill the form when data loads successfully
    ref.listen<AsyncValue<PersonalData>>(personalInfoNotifierProvider, (
      previous,
      next,
    ) {
      if (next.hasValue && next.value!.isValid && !_isUpdating) {
        _preFillControllers(next.value!);
      }
    });

    // --- Safely determine if the new locally picked path is valid ---
    final bool isNewPathValid =
        _newProfileImageFilePath != null &&
        _newProfileImageFilePath!.length > 10;

    // --- Safely determine the URL for the NetworkImage (with scheme) ---
    final String? networkUrl = _getCompleteImageUrl(
      asyncData.value?.profileImageUrl,
    );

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
                    // --- Profile Image Section ---
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickImage,
                            child: CircleAvatar(
                              radius: 40.w,
                              backgroundColor: Colors.grey.shade300,
                              // backgroundImage:
                              //     isNewPathValid
                              //         ? FileImage(
                              //           File(_newProfileImageFilePath!),
                              //         )
                              //         : (networkUrl != null
                              //                 ? NetworkImage(networkUrl)
                              //                 : null)
                              //             as ImageProvider?,

                              // Show placeholder if no image is available
                              child:
                                  (!isNewPathValid && networkUrl == null)
                                      ? Icon(
                                        Icons.person,
                                        size: 50.w,
                                        color: Colors.white,
                                      )
                                      : Image(
                                        image: NetworkImage(
                                          networkUrl.toString(),
                                        ),
                                      ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          InkWell(
                            onTap:
                                _pickImage, // Use the new pick image function
                            child: AppText.body(
                              isNewPathValid
                                  ? 'Image Selected (Tap to Change)'
                                  : 'Change Profile Picture',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30.h),

                    // --- Form Fields ---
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

                    // --- Update Button ---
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

          // --- Full Screen Loading Overlay for Initial Fetch ---
          if (asyncData.isLoading && !_isUpdating)
            Container(
              color: Colors.white.withOpacity(0.8),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    AppText.body('Loading your current profile details...'),
                  ],
                ),
              ),
            ),

          // --- Error Display ---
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
                    ),
                    TextButton(
                      onPressed:
                          () => ref.invalidate(personalInfoNotifierProvider),
                      child: AppText.body('Retry Load'),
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
