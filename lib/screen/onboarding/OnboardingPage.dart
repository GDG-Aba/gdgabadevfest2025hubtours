import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/app_animations.dart';

class OnboardingPage extends StatefulWidget {
  final String title;
  final String description;
  final String imageAsset;
  final int index;
  final int currentPage;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.index,
    required this.currentPage,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000), // Total animation duration
    );

    // Initial check in case the widget is the first page
    if (widget.currentPage == widget.index) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPage != oldWidget.currentPage) {
      if (widget.currentPage == widget.index) {
        // Start animation when this page becomes current
        _controller.forward(from: 0.0);
      } else {
        // Reverse/reset animation when navigating away
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // --- Diverse Animations Applied Here ---
    Widget imageWidget = AnimationSet.slideIn(
      controller: _controller,
      delayInSeconds: 0.0,
      child: Image.asset(widget.imageAsset, width: 300.w, height: 300.h),
    );

    Widget titleWidget = AnimationSet.slideIn(
      controller: _controller,
      delayInSeconds: 0.4,
      begin: const Offset(-0.2, 0.0),
      curve: Curves.elasticOut,
      child: Hero(
        tag: 'title',
        child: Material(
          color: Colors.transparent,
          child: AppText.body(
            widget.title,
            fontSize: 40.sp,
            fontWeight: FontWeight.w400,
            textAlign: TextAlign.center,
            // color: darkPurple,
          ),
        ),
      ),
    );

    Widget descriptionWidget = AnimationSet.zoomIn(
      controller: _controller,
      delayInSeconds: 0.7, // Staggered delay
      begin: 0.0,
      end: 1.0,
      child: AppText.body(
        widget.description,
        fontWeight: FontWeight.w500,
        fontSize: 13.sp,
        color: const Color(0xff565656),
      ),
    );

    // If it's the third page, apply a rotation/scale to the title for diversity
    if (widget.index == 2) {
      titleWidget = AnimationSet.slideIn(
        controller: _controller,
        delayInSeconds: 0.4,
        // begin: 0.5,
        // end: 1.0,
        curve: Curves.easeInOutBack,
        child: Hero(
          tag: 'title',
          child: Material(
            color: Colors.transparent,
            child: AppText.body(
              widget.title,
              fontSize: 40.sp,
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.center,
              // color: darkPurple,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 5, child: Center(child: imageWidget)),
        Expanded(
          flex: 4,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                titleWidget,
                SizedBox(height: 16.h),
                descriptionWidget,
              ],
            ),
          ),
        ),
        const Expanded(flex: 2, child: SizedBox()),
      ],
    );
  }
}
