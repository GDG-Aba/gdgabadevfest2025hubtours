import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              Row(
                children: [
                  Stack(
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
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppText.body(
                              'Hussain Zubir',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.verified, color: secondary, size: 15),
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
                                text: 'Verified',
                                style: TextStyle(
                                  color: Colors.green,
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
                    ),
                    _buildSettingsItem(
                      'KYC Verification',
                      Icons.chevron_right,
                      onTap:
                          () => ref.read(routerProvider).pushNamed(kycScreen),
                    ),
                    _buildSettingsItem(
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
                    ) {
                      setState(() {
                        biometricLogin = value;
                      });
                    }),
                    _buildToggleItem('Dark Mode', darkMode, (value) {
                      setState(() {
                        darkMode = value;
                      });
                    }),
                    _buildSettingsItem(
                      'Notification Settings',
                      Icons.chevron_right,
                    ),
                  ],
                ),
              ),

              // Preferences Section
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
                    ),
                    _buildLogoutItem("Logout", () {}),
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
      onTap:
          onTap ??
          () {
            print('Tapped on $title');
          },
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

  Widget _buildLogoutItem(String title, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(top: 10, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText.body(title, fontSize: 14.sp, color: black),
          Icon(Icons.logout, color: grey, size: 18),
        ],
      ),
    );
  }
}
