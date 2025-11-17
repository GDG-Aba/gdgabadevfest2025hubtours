import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/colors.dart';
import 'package:maxplug/constants/image_url.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/onboarding/OnboardingPage.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  // int index = 0; // This variable is redundant and can be removed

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
                      index: 0, // Pass index
                      currentPage:
                          _currentPage, // Pass current page for animation control
                      title: 'Welcome to MaxPlug',
                      description: 'Nigeria’ s top Bills payment App',
                      imageAsset: onboardingImage1,
                    ),
                    OnboardingPage(
                      index: 1, // Pass index
                      currentPage:
                          _currentPage, // Pass current page for animation control
                      title: 'Enjoy seamless Transactions',
                      description: 'Nigeria’ s top Bills payment App',
                      imageAsset: onboardingImage2,
                    ),
                    OnboardingPage(
                      index: 2, // Pass index
                      currentPage:
                          _currentPage, // Pass current page for animation control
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
                          child: const Icon(Icons.arrow_forward_ios),
                        ),
                      ),
                    )
                    : const SizedBox(),
              ],
            );
          },
        ),
      ),
    );
  }
}
