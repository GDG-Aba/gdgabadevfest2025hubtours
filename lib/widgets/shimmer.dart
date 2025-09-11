import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:math' as math;

enum ShimmerType { text, paragraph, image, card, list, grid, profile }

class CustomShimmer extends StatelessWidget {
  final ShimmerType type;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final int? itemCount;
  final int? lineCount;
  final double? aspectRatio;
  final int? gridCrossAxisCount;
  final Color baseColor;
  final Color highlightColor;
  final ScrollPhysics? physics;

  const CustomShimmer({
    super.key,
    required this.type,
    this.width,
    this.height,
    this.padding,
    this.margin = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    this.borderRadius,
    this.itemCount = 10,
    this.lineCount = 3,
    this.aspectRatio = 1.5,
    this.gridCrossAxisCount = 2,
    this.baseColor = const Color(0xFFE0E0E0),
    this.highlightColor = const Color(0xFFF5F5F5),
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      enabled: true,
      child: _buildByType(),
    );
  }

  Widget _buildByType() {
    switch (type) {
      case ShimmerType.text:
        return _buildTextShimmer();
      case ShimmerType.paragraph:
        return _buildParagraphShimmer();
      case ShimmerType.image:
        return _buildImageShimmer();
      case ShimmerType.card:
        return _buildCardShimmer();
      case ShimmerType.list:
        return _buildListShimmer();
      case ShimmerType.grid:
        return _buildGridShimmer();
      case ShimmerType.profile:
        return _buildProfileShimmer();
    }
  }

  Widget _buildTextShimmer() {
    return Container(
      margin: margin,
      width: width ?? 200.w,
      height: height ?? 12.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(3.r),
      ),
    );
  }

  Widget _buildParagraphShimmer() {
    return Container(
      margin: margin,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          lineCount!,
          (index) => Container(
            width: width ?? (index == lineCount! - 1 ? 150.w : double.infinity),
            height: height ?? 12.h,
            margin: EdgeInsets.only(bottom: index == lineCount! - 1 ? 0 : 8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: borderRadius ?? BorderRadius.circular(3.r),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageShimmer() {
    return Container(
      margin: margin,
      width: width ?? 120.w,
      height: height ?? 120.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(8.r),
      ),
    );
  }

  Widget _buildCardShimmer() {
    return Container(
      margin: margin,
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: 60.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Content
          Container(
            width: double.infinity,
            height: 150.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          SizedBox(height: 12.h),
          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 80.w,
                height: 10.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
              Container(
                width: 60.w,
                height: 10.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListShimmer() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double itemHeight = 70.h;
        final double availableHeight = constraints.maxHeight;

        final int visibleItems = math.max(
          3,
          (availableHeight / itemHeight).floor(),
        );
        final int actualItemCount =
            itemCount != null
                ? math.min(itemCount!, visibleItems)
                : visibleItems;

        return ListView.builder(
          shrinkWrap: true,
          physics: physics ?? NeverScrollableScrollPhysics(),
          itemCount: actualItemCount,
          padding: padding ?? EdgeInsets.symmetric(vertical: 8.h),
          itemBuilder: (context, index) {
            return Container(
              margin: margin,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 50.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: borderRadius ?? BorderRadius.circular(8.r),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 12.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          width: 150.w,
                          height: 10.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGridShimmer() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate item dimensions based on grid layout
        final double itemWidth =
            (constraints.maxWidth - ((gridCrossAxisCount! - 1) * 8.w + 16.w)) /
            gridCrossAxisCount!;
        final double itemHeight = itemWidth / (aspectRatio ?? 1.5);

        // Calculate how many rows can fit
        final double availableHeight = constraints.maxHeight;
        final int rowsPerScreen =
            (availableHeight / (itemHeight + 8.w)).floor();

        // Calculate total visible items
        final int visibleItems = math.max(
          gridCrossAxisCount! * 2,
          rowsPerScreen * gridCrossAxisCount!,
        );
        final int actualItemCount =
            itemCount != null
                ? math.min(itemCount!, visibleItems)
                : visibleItems;

        return GridView.builder(
          shrinkWrap: true,
          physics: physics ?? NeverScrollableScrollPhysics(),
          padding: padding ?? EdgeInsets.all(8.w),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gridCrossAxisCount!,
            childAspectRatio: aspectRatio!,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.w,
          ),
          itemCount: actualItemCount,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: borderRadius ?? BorderRadius.circular(8.r),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileShimmer() {
    return Column(
      children: [
        // Avatar
        Container(
          margin: margin,
          width: 80.w,
          height: 80.w,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(height: 16.h),
        // Name
        Container(
          width: 150.w,
          height: 16.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(height: 8.h),
        // Bio
        Container(
          width: 200.w,
          height: 12.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(height: 24.h),
        // Stats
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 12.w),
              child: Column(
                children: [
                  Container(
                    width: 60.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: 40.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ShimmerLoading extends StatelessWidget {
  final ShimmerType type;
  final int itemCount;
  final Color baseColor;
  final Color highlightColor;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;
  final int? gridCrossAxisCount;
  final double? aspectRatio;

  const ShimmerLoading({
    super.key,
    this.type = ShimmerType.list,
    this.itemCount = 10,
    this.baseColor = const Color(0xFFE0E0E0),
    this.highlightColor = const Color(0xFFF5F5F5),
    this.padding,
    this.scrollable = true,
    this.gridCrossAxisCount = 2,
    this.aspectRatio = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    // Using MediaQuery to get available height (adjusts when keyboard is visible)
    final double availableHeight =
        MediaQuery.of(context).size.height -
        MediaQuery.of(context).viewInsets.bottom -
        MediaQuery.of(context).padding.top -
        kToolbarHeight;

    return Container(
      width: double.infinity,
      height: scrollable ? null : availableHeight,
      constraints: BoxConstraints(maxHeight: availableHeight),
      child:
          scrollable
              ? SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: _buildContent(),
              )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return CustomShimmer(
      type: type,
      itemCount: itemCount,
      baseColor: baseColor,
      highlightColor: highlightColor,
      padding: padding,
      physics:
          scrollable
              ? const AlwaysScrollableScrollPhysics()
              : const NeverScrollableScrollPhysics(),
      gridCrossAxisCount: gridCrossAxisCount,
      aspectRatio: aspectRatio,
    );
  }
}
