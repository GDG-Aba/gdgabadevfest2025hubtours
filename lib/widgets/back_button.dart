import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/router/route_constants.dart';

class CustomBackButton extends ConsumerWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
      onPressed: () {
        _handleBackNavigation(context);
      },
    );
  }

  void _handleBackNavigation(BuildContext context) {
    final router = GoRouter.of(context);

    try {
      // Try to pop first
      if (router.canPop()) {
        router.pop();
      } else {
        // If can't pop, check current location
        final currentLocation =
            router.routerDelegate.currentConfiguration.uri.toString();

        // If already on home, do nothing (or exit app)
        if (currentLocation == '/$homeNav' || currentLocation == '/') {
          debugPrint('Already on home screen');
          // Optionally: SystemNavigator.pop() to exit app
        } else {
          // Otherwise, go to home
          debugPrint('No previous route, navigating to home');
          router.goNamed(homeNav);
        }
      }
    } catch (e) {
      // Fallback: if anything goes wrong, go to home
      debugPrint('Error in back navigation: $e, going to home');
      router.goNamed(homeNav);
    }
  }
}
