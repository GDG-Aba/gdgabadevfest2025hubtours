import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/verification_provider/verification_status_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool biometricLogin = true;
  bool darkMode = true;
  bool _isLoggingOut = false;
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> authenticate() async {
    try {
      bool isBiometricSupported = await auth.isDeviceSupported();
      bool canCheckBiometrics = await auth.canCheckBiometrics;

      if (!isBiometricSupported || !canCheckBiometrics) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Biometrics not available on this device")),
        );
        return false;
      }

      return await auth.authenticate(
        localizedReason: 'Authenticate to enable biometric login',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (e) {
      print("Error using biometric auth: $e");
      return false;
    }
  }

  // --- LOGOUT LOGIC ---
  Future<void> _handleLogout() async {
    // Check if the widget is mounted before setting state
    if (!mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    const storage = FlutterSecureStorage();
    final dio = ref.read(apiServiceProvider);

    // 1. Clear local secure storage first (removes auth token and username)
    await storage.delete(key: 'auth_token');
    await storage.delete(key: 'token');
    await storage.delete(key: 'access');
    await storage.delete(key: 'refresh');
    await storage.delete(key: 'username');

    try {
      // 2. Call the server logout API to invalidate the session
      await dio.post('https://maxplug.xyz/app/auth/logout');
      print("Server logged out successfully.");
    } on DioException catch (e) {
      // Log error but proceed with navigation since local token is cleared
      print(
        'Logout API call failed, proceeding with local logout: ${e.response?.data['message'] ?? e.message}',
      );
    } catch (e) {
      print('Unexpected error during logout: $e');
    }

    // 3. Navigate to login screen and clear all previous routes
    if (mounted) {
      await storage.delete(key: 'auth_token');
      ref.read(routerProvider).pushNamed(loginScreen);
    }

    // Reset loading state (only if we failed to navigate or need to ensure state consistency)
    if (mounted) {
      setState(() {
        _isLoggingOut = false;
      });
    }
  }

  // --- CONFIRMATION DIALOG ---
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
                Navigator.of(dialogContext).pop(); // Dismiss dialog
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
                Navigator.of(dialogContext).pop(); // Dismiss dialog
                _handleLogout(); // Execute the actual logout
              },
              child: AppText.body(
                'Logout',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red, // Use red for destructive action
              ),
            ),
          ],
        );
      },
    );
  }

  // --- WIDGET BUILDING ---
  @override
  Widget build(BuildContext context) {
    final asyncUsername = ref.watch(usernameProvider);
    // ref.read(kycReloadSignalProvider.notifier).state++;
    final asyncVerificationStatus = ref.watch(
      verificationStatusNotifierProvider,
    );

    // Determine the status and color based on the verification provider
    final isVerified = asyncVerificationStatus.value ?? false;
    final statusText = isVerified ? 'Verified' : 'Unverified';
    final statusColor = isVerified ? Colors.green : Colors.red.shade600;
    // Check if verification status is still being fetched
    final isVerificationLoading = asyncVerificationStatus.isLoading;

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section (unchanged)
              Row(
                children: [
                  GestureDetector(
                    onTap:
                        () => ref
                            .read(routerProvider)
                            .pushNamed(updatePersonalInfo),
                    child: Stack(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          padding: EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: primaryLight, width: 3),
                          ),
                          child: Image.asset(userImg),
                        ),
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
                            child: Icon(Icons.edit, color: black, size: 12),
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
                                  // width: 150,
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
                            // CONDITIONAL CHECK MARK ICON: Only show if verified AND not loading
                            if (isVerified && !isVerificationLoading)
                              Icon(Icons.verified, color: secondary, size: 15),

                            // SHOW LOADING SPINNER WHILE FETCHING STATUS
                            if (isVerificationLoading)
                              SizedBox(
                                height: 15,
                                width: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: secondary,
                                ),
                              ),
                            // Icon(Icons.verified, color: secondary, size: 15),
                          ],
                        ),
                        SizedBox(height: 4),
                        // CONDITIONAL KYC STATUS TEXT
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
                                // Dynamically set text and color based on verification status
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
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                    _buildSettingsItem(
                      'KYC Verification',
                      Icons.chevron_right,
                      onTap:
                          () => ref.read(routerProvider).pushNamed(kycScreen),
                    ),
                    _buildSettingsItem(
                      onTap:
                          () => ref
                              .read(routerProvider)
                              .pushNamed(updatebankdetails),
                      //
                      'Add Bank Accounts',
                      Icons.chevron_right,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Security Section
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
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                    _buildSettingsItem('2FA Security', Icons.chevron_right),
                  ],
                ),
              ),

              SizedBox(height: 20),
              _buildSectionTitle('Preferences'),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                      setState(() {
                        biometricLogin = value;
                      });

                      const storage = FlutterSecureStorage();

                      if (value) {
                        // Enable biometrics – ask user to authenticate first
                        bool didAuthenticate = await authenticate();
                        if (didAuthenticate) {
                          await storage.write(
                            key: 'use_biometrics',
                            value: 'true',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Biometric login enabled")),
                          );
                        } else {
                          // If authentication fails, turn switch OFF again
                          setState(() {
                            biometricLogin = false;
                          });
                        }
                      } else {
                        // Disable biometrics
                        await storage.delete(key: 'use_biometrics');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Biometric login disabled")),
                        );
                      }
                    }),
                    // _buildToggleItem('Dark Mode', darkMode, (value) {
                    //   setState(() {
                    //     darkMode = value;
                    //   });
                    // }),
                    _buildSettingsItem(
                      'Notification Settings',
                      Icons.chevron_right,
                    ),
                  ],
                ),
              ),

              // More Section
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
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                        ref.read(routerProvider).pushNamed(accountdeletion);
                      },
                    ),
                    // Pass the dialog function to the logout item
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

  // Updated _buildLogoutItem: onTap now triggers the confirmation dialog
  Widget _buildLogoutItem(
    String title,
    VoidCallback onTapAction, // This now expects the dialog function
    bool isLoading,
  ) {
    return InkWell(
      onTap:
          isLoading
              ? null
              : onTapAction, // Disable tap when loading, otherwise show dialog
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
