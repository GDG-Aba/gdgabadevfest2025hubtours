// lib/widgets/notification_tab.dart

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maxplug/controller/notification_provider/notification_notifier.dart';

class NotificationTab extends ConsumerWidget {
  const NotificationTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationData = ref.watch(notificationNotifierProvider);
    final isShowing = notificationData != null;
    final notifier = ref.read(notificationNotifierProvider.notifier);

    // Use AnimatedPositioned for the smooth drop-down and slide-up animation
    return AnimatedPositioned(
      top: isShowing ? 0 : -100.h,
      left: 0,
      right: 0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child:
          isShowing
              ? GestureDetector(
                onTapDown: (_) => notifier.keepVisible(),
                onTapUp: (_) => notifier.resumeAutoHide(),
                child: MouseRegion(
                  onEnter: (_) => notifier.keepVisible(),
                  onExit: (_) => notifier.resumeAutoHide(),
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: notificationData.color,
                      borderRadius: BorderRadius.circular(15.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          notificationData.icon,
                          color: Colors.white,
                          size: 24.sp,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notificationData.title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                notificationData.message,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: notifier.hide,
                          icon: Icon(
                            Icons.close,
                            color: Colors.white.withOpacity(0.8),
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              : const SizedBox.shrink(), // Don't build anything when not showing
    );
  }
}
