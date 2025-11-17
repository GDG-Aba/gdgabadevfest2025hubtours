import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/dashboard_provider/referral_provider.dart';
import 'package:maxplug/controller/profile_update_provider/personal_info_provider.dart';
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
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // List of banner images - Add your image paths here
  final List<String> _bannerImages = [
    bannerImg,
    bannerImg1,
    bannerImg2,
    bannerImg3,
    bannerImg4,
    bannerImg5,
  ];

  @override
  void initState() {
    super.initState();
    // Auto-slide functionality
    Future.delayed(Duration(seconds: 3), _autoSlide);
  }

  void _autoSlide() {
    if (!mounted) return;
    Future.delayed(Duration(seconds: 3), () {
      if (_pageController.hasClients && mounted) {
        int nextPage = (_currentPage + 1) % _bannerImages.length;
        _pageController.animateToPage(
          nextPage,
          duration: Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
        _autoSlide();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ref.invalidate(referralNotifierProvider);
    ref.invalidate(dashboardNotifierProvider);
  }

  // Helper function to build the profile image widget
  Widget _buildProfileImage(AsyncValue<PersonalData> asyncData, double size) {
    final String? imageUrl = asyncData.maybeWhen(
      data: (data) => data.profileImageUrl,
      orElse: () => null,
    );

    Widget defaultAssetImage = Image.asset(userImg, height: size, width: size);

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          imageUrl,
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('Failed to load profile image: $error');
            return defaultAssetImage;
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                color: black.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            );
          },
        ),
      );
    }

    return defaultAssetImage;
  }

  // Banner Carousel Widget
  Widget _buildBannerCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 100.h,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _bannerImages.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.asset(_bannerImages[index], fit: BoxFit.cover),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 10.h),
        // Page Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _bannerImages.length,
            (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              width: _currentPage == index ? 24.w : 8.w,
              height: 8.h,
              decoration: BoxDecoration(
                color:
                    _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncUsername = ref.watch(usernameProvider);
    final asyncPersonalInfo = ref.watch(personalInfoNotifierProvider);
    final imageSize = 35.h;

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
                    _buildProfileImage(asyncPersonalInfo, imageSize),
                    SizedBox(width: 10.w),
                    asyncUsername.when(
                      data: (username) {
                        return SizedBox(
                          child: AppText.body(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
              // --- REPLACED: Banner Carousel ---
              _buildBannerCarousel(),
              // ---------------------------------
              SizedBox(height: 10.h),
              ServicesCard(fromMorePage: false),
              SizedBox(height: 100.h),
            ],
          ),
        ),
      ),
    );
  }
}
