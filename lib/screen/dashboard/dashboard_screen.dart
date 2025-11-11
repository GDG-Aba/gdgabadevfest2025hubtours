import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/referral_provider.dart';
import 'package:maxplug/controller/profile_update_provider/personal_info_provider.dart';
// NOTE: Ensure you have imported the personal_info_provider file here
import 'package:maxplug/screen/dashboard/widget/dashboard_card.dart';
import 'package:maxplug/screen/dashboard/widget/quick_action_card.dart';
import 'package:maxplug/screen/dashboard/widget/services_card.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/utils/text.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // This is the correct place to invalidate the provider
    ref.invalidate(referralNotifierProvider);
  }

  // Helper function to build the profile image widget
  Widget _buildProfileImage(AsyncValue<PersonalData> asyncData, double size) {
    final String? imageUrl = asyncData.maybeWhen(
      data: (data) => data.profileImageUrl,
      orElse: () => null,
    );

    // Default asset image
    Widget defaultAssetImage = Image.asset(userImg, height: size, width: size);

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          imageUrl,
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to asset image on network error
            print('Failed to load profile image: $error');
            return defaultAssetImage;
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            // Show a colored circular placeholder while loading
            return Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                color: black.withOpacity(0.1), // Use a light placeholder color
                shape: BoxShape.circle,
              ),
            );
          },
        ),
      );
    }

    // Fallback to the default asset image if URL is null or empty
    return defaultAssetImage;
  }

  @override
  Widget build(BuildContext context) {
    final asyncUsername = ref.watch(usernameProvider);
    final asyncPersonalInfo = ref.watch(
      personalInfoNotifierProvider,
    ); // Watch the new provider
    final imageSize = 35.h; // Slightly larger image for better visibility

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                splashColor: scaffoldBackgroundColor,
                highlightColor: scaffoldBackgroundColor,
                onTap:
                    () => ref.read(currentTabIndexProvider.notifier).state = 4,
                child: Row(
                  children: [
                    // --- REPLACED IMAGE LOGIC HERE ---
                    _buildProfileImage(asyncPersonalInfo, imageSize),
                    // ---------------------------------
                    SizedBox(width: 10.w),
                    asyncUsername.when(
                      data: (username) {
                        return SizedBox(
                          // width: 300,
                          child: AppText.body(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // Display the username from storage
                            "Welcome ${username ?? 'User'}!",
                            fontSize: 16.sp,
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
                  ],
                ),
              ),
              SizedBox(height: 15.h),
              DashBoardCard(),
              SizedBox(height: 12.h),
              AppText.body(
                "Quick Actions",
                fontSize: 16.sp,
                color: black,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 10.h),
              QuickActionCard(),
              SizedBox(height: 10.h),
              Image.asset(bannerImg),
              SizedBox(height: 10.h),
              ServicesCard(fromMorePage: false),
            ],
          ),
        ),
      ),
    );
  }
}
