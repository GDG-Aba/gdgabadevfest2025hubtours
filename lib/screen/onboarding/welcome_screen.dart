import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/utils/text.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int index = 0;

  @override
  void initState() {
    super.initState();

    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Consumer(
          builder: (_, ref, __) {
            return Stack(
              alignment: AlignmentDirectional.center,
              children: [
                PageView(
                  onPageChanged: (int index) {
                    setState(() {
                      _currentPage = index;
                    });
                    print("currrent index is $index");
                  },
                  controller: _pageController,
                  children: [
                    OnboardingPage(
                      title: 'Welcome to MaxPlug',
                      description: 'Nigeria’ s top Bills payment App',
                      imageAsset: onboardingImage1,
                    ),
                    OnboardingPage(
                      title: 'Enjoy seamless Transactions',
                      description: 'Nigeria’ s top Bills payment App',
                      imageAsset: onboardingImage2,
                    ),
                    OnboardingPage(
                      title: 'Secured Transactions',
                      description: 'Nigeria’ s top Bills payment App',
                      imageAsset: onboardingImage3,
                    ),
                  ],
                ),

                Positioned(
                  top: _currentPage != 1 ? 330.h : 350.h,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SmoothPageIndicator(
                      controller: _pageController,
                      count: 3,
                      effect: ExpandingDotsEffect(
                        dotColor: secondaryLight.withOpacity(.3),
                        activeDotColor: secondary,
                        dotHeight: 8,
                        dotWidth: 8,
                        expansionFactor: 1.2,
                        spacing: 6,
                      ),
                    ),
                  ),
                ),

                _currentPage == 2
                    ? Positioned(
                      bottom: 180.h,

                      child: Container(
                        height: 70.h,
                        width: 70.w,
                        decoration: BoxDecoration(
                          color: _currentPage == 2 ? secondary : white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            width: 2,
                            color: _currentPage == 2 ? secondary : primary,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            ref.read(routerProvider).pushNamed(registerScreen);
                          },
                          child: Icon(Icons.arrow_forward_ios),
                        ),
                      ),
                    )
                    : SizedBox(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final String imageAsset;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.description,
    required this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 5,
          child: Center(
            child: Image.asset(imageAsset, width: 300.w, height: 300.h),
          ),
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Hero(
                  tag: 'title',
                  child: Material(
                    color: Colors.transparent,
                    child: AppText.body(
                      title,
                      fontSize: 40.sp,
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      color: darkPurple,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                AppText.body(
                  description,
                  fontWeight: FontWeight.w500,
                  fontSize: 13.sp,
                  color: Color(0xff565656),
                ),
              ],
            ),
          ),
        ),
        const Expanded(flex: 2, child: SizedBox()),
      ],
    );
  }
}
