import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/constants/constants.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:maxplug/widgets/app_animations.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final storage = const FlutterSecureStorage();
  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();
    super.initState();
    _navigateNext();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    // Keep the delay to ensure the animation plays out
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Check if user is authenticated
    final token = await storage.read(key: 'access_token');
    final token2 = await storage.read(key: 'auth_token');
    final isAuthenticated = token != null && token2 != null && token.isNotEmpty;

    if (!isAuthenticated) {
      // User not logged in, go to welcome screen
      ref.read(routerProvider).goNamed(welcomeScreen);
      return;
    }

    // User is authenticated, check if biometric is enabled
    final useBiometrics = await storage.read(key: 'use_biometrics');
    final hasBiometricEnabled = useBiometrics == 'true';

    if (!hasBiometricEnabled) {
      // Biometric not enabled, go directly to home
      ref.read(routerProvider).goNamed(homeNav);
      return;
    }

    // Check if device supports biometrics
    final isBiometricAvailable = await _checkBiometricAvailability();

    if (!isBiometricAvailable) {
      // Biometric not available on device, go to home
      ref.read(routerProvider).goNamed(homeNav);
      return;
    }

    // Biometric is enabled and available, navigate to auth scanner
    // ref.read(routerProvider).goNamed(authScannerScreen);
  }

  Future<bool> _checkBiometricAvailability() async {
    try {
      final isDeviceSupported = await auth.isDeviceSupported();
      final canCheckBiometrics = await auth.canCheckBiometrics;
      return isDeviceSupported && canCheckBiometrics;
    } catch (e) {
      print("Error checking biometric availability: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Logo: Bounce In From Top
            AnimationSet.bounceInFromTop(
              controller: _controller,
              delayInSeconds: 0.0,
              child: Image.asset("assets/images/splash-logo.png", height: 100),
            ),
            SizedBox(height: 20.h),
            // 2. Text: Bounce In From Bottom (Staggered)
            AnimationSet.bounceInFromBottom(
              controller: _controller,
              delayInSeconds: 0.5,
              child: Text(
                "MaxPlug",
                style: GoogleFonts.fraunces(
                  color: lightGrey,
                  fontSize: 40.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
