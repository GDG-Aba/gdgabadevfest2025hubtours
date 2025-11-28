import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';
import 'package:maxplug/controller/notification_provider/notification_state.dart';
import 'package:maxplug/controller/profile_update_provider/personal_info_provider.dart';
import 'package:maxplug/controller/verification_provider/verification_status_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/notification_tab.dart';
import 'package:maxplug/utils/text.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool biometricLogin = false;
  bool darkMode = true;
  bool _isLoggingOut = false;
  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    // Fetch profile data when settings screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.invalidate(personalInfoNotifierProvider);

      const storage = FlutterSecureStorage();
      String? useBiometrics = await storage.read(key: 'use_biometrics');

      setState(() {
        biometricLogin = (useBiometrics == 'true');
      });
    });
  }

  Future<bool> authenticate() async {
    try {
      bool isBiometricSupported = await auth.isDeviceSupported();
      bool canCheckBiometrics = await auth.canCheckBiometrics;

      if (!isBiometricSupported || !canCheckBiometrics) {
        if (mounted) {
          ref
              .read(notificationNotifierProvider.notifier)
              .show(
                NotificationData(
                  title: 'Error',
                  message: "Biometrics not available on this device",
                  color: Colors.red,
                  icon: Icons.error,
                ),
              );
        }
        return false;
      }

      return await auth.authenticate(
        localizedReason: 'Authenticate to enable biometric login',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on PlatformException catch (e) {
      print("PlatformException: ${e.code} - ${e.message}");

      if (mounted) {
        String errorMessage;

        // Handle specific error codes
        switch (e.code) {
          case 'no_fragment_activity':
            errorMessage =
                "Biometric authentication not properly configured. Please restart the app.";
            break;
          case 'NotAvailable':
            errorMessage =
                "Biometric authentication is not available on this device.";
            break;
          case 'NotEnrolled':
            errorMessage =
                "No biometrics enrolled. Please set up fingerprint or face ID in your device settings.";
            break;
          case 'LockedOut':
            errorMessage =
                "Too many attempts. Biometric authentication is temporarily locked.";
            break;
          case 'PermanentlyLockedOut':
            errorMessage =
                "Biometric authentication is permanently locked. Please unlock your device.";
            break;
          default:
            errorMessage = "Error: ${e.message ?? 'Unknown error occurred'}";
        }

        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Biometric Error',
                message: errorMessage,
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
      return false;
    } catch (e) {
      debugPrint("Unexpected error using biometric auth: $e");
      if (mounted) {
        ref
            .read(notificationNotifierProvider.notifier)
            .show(
              NotificationData(
                title: 'Error',
                message: "An unexpected error occurred. Please try again.",
                color: Colors.red,
                icon: Icons.error,
              ),
            );
      }
      return false;
    }
  }

  Future<void> _handleLogout() async {
    if (!mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    const storage = FlutterSecureStorage();
    final dio = ref.read(apiServiceProvider);

    try {
      // Call logout API first
      await dio.post('https://maxplug.xyz/app/auth/logout');
    } catch (e) {
      print("Logout API failed but continuing: $e");
      await storage.deleteAll();
      ref.read(routerProvider).pushReplacementNamed(loginScreen);
    }

    // CLEAR ALL STORAGE
    await storage.deleteAll();

    if (!mounted) return;

    // Navigate to login and clear navigation stack
    ref.read(routerProvider).pushReplacementNamed(loginScreen);

    // Reset state after navigation
    setState(() {
      _isLoggingOut = false;
    });
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: AppText.body(
            'Confirm Logout',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: black,
          ),
          content: AppText.body(
            'Are you sure you want to log out of your account?',
            fontSize: 14,
            color: grey,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: AppText.body(
                'Cancel',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _handleLogout();
              },
              child: AppText.body(
                'Logout',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileAvatar(String? profileImageUrl) {
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      return Container(
        width: 60,
        height: 60,
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: primaryLight, width: 3),
        ),
        child: ClipOval(
          child: Image.network(
            profileImageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value:
                      loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                  strokeWidth: 2,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(userImg, fit: BoxFit.cover);
            },
          ),
        ),
      );
    } else {
      return Container(
        width: 60,
        height: 60,
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: primaryLight, width: 3),
        ),
        child: ClipOval(child: Image.asset(userImg, fit: BoxFit.cover)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncUsername = ref.watch(usernameProvider);
    final asyncVerificationStatus = ref.watch(
      verificationStatusNotifierProvider,
    );
    final asyncProfileData = ref.watch(personalInfoNotifierProvider);

    final isVerified = asyncVerificationStatus.value ?? false;
    final statusText = isVerified ? 'Verified' : 'Unverified';
    final statusColor = isVerified ? Colors.green : Colors.red.shade600;
    final isVerificationLoading = asyncVerificationStatus.isLoading;

    final String? profileImageUrl = asyncProfileData.value?.profileImageUrl;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor,
        body: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap:
                              () => ref
                                  .read(routerProvider)
                                  .pushNamed(updatePersonalInfo),
                          child: Stack(
                            children: [
                              _buildProfileAvatar(profileImageUrl),
                              Positioned(
                                left: 40.w,
                                right: 0,
                                top: 40.h,
                                child: Container(
                                  padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xffDDF2B4),
                                  ),
                                  child: Icon(
                                    Icons.edit,
                                    color: black,
                                    size: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  asyncUsername.when(
                                    data: (username) {
                                      return SizedBox(
                                        child: AppText.body(
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          username ?? 'John Doe',
                                          fontSize: 13.sp,
                                          color: black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      );
                                    },
                                    loading:
                                        () => AppText.body(
                                          "Loading...",
                                          fontSize: 16.sp,
                                          color: black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                    error:
                                        (err, stack) => AppText.body(
                                          "Welcome back!",
                                          fontSize: 16.sp,
                                          color: black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  SizedBox(width: 4),
                                  if (isVerified && !isVerificationLoading)
                                    Icon(
                                      Icons.verified,
                                      color: secondary,
                                      size: 15,
                                    ),
                                  if (isVerificationLoading)
                                    SizedBox(
                                      height: 15,
                                      width: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: secondary,
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  text: 'KYC Status: ',
                                  style: GoogleFonts.inclusiveSans(
                                    fontSize: 14.sp,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w600,
                                  ),
                                  children: [
                                    TextSpan(
                                      text:
                                          isVerificationLoading
                                              ? 'Checking...'
                                              : statusText,
                                      style: TextStyle(
                                        color:
                                            isVerificationLoading
                                                ? Colors.blue
                                                : statusColor,
                                        fontWeight: FontWeight.w600,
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

                    SizedBox(height: 20),

                    _buildSectionTitle('Personal'),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildSettingsItem(
                            'Update Personal info',
                            Icons.chevron_right,
                            onTap:
                                () => ref
                                    .read(routerProvider)
                                    .pushNamed(updatePersonalInfo),
                          ),
                          isVerified
                              ? _buildSettingsItem(
                                'KYC Verification',
                                Icons.verified,
                                onTap: () {
                                  ref
                                      .read(
                                        notificationNotifierProvider.notifier,
                                      )
                                      .show(
                                        NotificationData(
                                          title: 'Notice!',
                                          message:
                                              "Your KYC Verification has been completed successfully.",
                                          color: Colors.green,
                                          icon: Icons.warning,
                                        ),
                                      );
                                },
                              )
                              : _buildSettingsItem(
                                'KYC Verification',
                                Icons.chevron_right,
                                onTap:
                                    () => ref
                                        .read(routerProvider)
                                        .pushNamed(kycScreen),
                              ),
                          _buildSettingsItem(
                            onTap:
                                () => ref
                                    .read(routerProvider)
                                    .pushNamed(updatebankdetails),
                            'Add Bank Accounts',
                            Icons.chevron_right,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    _buildSectionTitle('Security'),
                    SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          _buildSettingsItem(
                            'Change Transaction PIN',
                            Icons.chevron_right,
                            onTap:
                                () => ref
                                    .read(routerProvider)
                                    .pushNamed(changePinScreen),
                          ),
                          _buildSettingsItem(
                            'Change Password',
                            Icons.chevron_right,
                            onTap:
                                () => ref
                                    .read(routerProvider)
                                    .pushNamed(changePasswordScreen),
                          ),
                          // _buildSettingsItem('2FA Security', Icons.chevron_right),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),
                    _buildSectionTitle('Preferences'),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildToggleItem('Biometric Login', biometricLogin, (
                            value,
                          ) async {
                            const storage = FlutterSecureStorage();

                            if (value) {
                              // User wants to ENABLE biometrics
                              bool didAuthenticate = await authenticate();

                              if (didAuthenticate) {
                                // Show dialog to explain we need credentials
                                if (!mounted) return;

                                // if (shouldContinue == true && mounted) {
                                if (mounted) {
                                  await storage.write(
                                    key: 'use_biometrics',
                                    value: 'true',
                                  );

                                  setState(() {
                                    biometricLogin = true;
                                  });
                                  ref
                                      .read(
                                        notificationNotifierProvider.notifier,
                                      )
                                      .show(
                                        NotificationData(
                                          title: 'Success enabling biometrics!',
                                          message:
                                              "Biometric login enabled. Please login once with your password.",
                                          color: Colors.green,
                                          icon: Icons.check,
                                        ),
                                      );
                                } else {
                                  setState(() {
                                    biometricLogin = false;
                                  });
                                }
                              } else {
                                // Authentication failed
                                setState(() {
                                  biometricLogin = false;
                                });
                              }
                            } else {
                              // User wants to DISABLE biometrics
                              await storage.delete(key: 'use_biometrics');
                              // await storage.delete(key: 'useremail');
                              // await storage.delete(key: 'userpassword');

                              setState(() {
                                biometricLogin = false;
                              });
                              ref
                                  .read(notificationNotifierProvider.notifier)
                                  .show(
                                    NotificationData(
                                      title: 'Success disabling biometrics!',
                                      message: "Biometric login disabled",
                                      color: Colors.orange,
                                      icon: Icons.notifications,
                                    ),
                                  );
                            }
                          }),
                          //   'Notification Settings',
                          //   Icons.chevron_right,
                          // ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),
                    _buildSectionTitle('More'),
                    SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          _buildSettingsItem(
                            'Help & Support',
                            Icons.chevron_right,
                            onTap: () {
                              ref
                                  .read(routerProvider)
                                  .pushNamed(helpAndSupportScreen);
                            },
                          ),
                          _buildSettingsItem(
                            'Deactivate Account',
                            Icons.chevron_right,
                            onTap: () {
                              ref
                                  .read(routerProvider)
                                  .pushNamed(accountdeletion);
                            },
                          ),
                          _buildLogoutItem(
                            "Logout",
                            () => _showLogoutConfirmationDialog(context),
                            _isLoggingOut,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 80),
                  ],
                ),
              ),
            ),
            const NotificationTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return AppText.body(
      title,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.black,
    );
  }

  Widget _buildSettingsItem(
    String title,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.body(title, fontSize: 14.sp, color: black),
            Icon(icon, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleItem(String title, bool value, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText.body(title, fontSize: 14.sp, color: Colors.black),
        Transform.scale(
          scale: 0.6,
          alignment: Alignment.centerRight,
          child: Switch(
            padding: EdgeInsets.zero,
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: primaryLight,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey[300],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutItem(
    String title,
    VoidCallback onTapAction,
    bool isLoading,
  ) {
    return InkWell(
      onTap: isLoading ? null : onTapAction,
      child: Container(
        margin: EdgeInsets.only(top: 10, bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.body(title, fontSize: 14.sp, color: black),
            isLoading
                ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primaryLight,
                  ),
                )
                : Icon(Icons.logout, color: grey, size: 18),
          ],
        ),
      ),
    );
  }
}
