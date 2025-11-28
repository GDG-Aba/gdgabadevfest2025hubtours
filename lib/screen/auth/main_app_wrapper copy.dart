import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';

/// Provider to track if the app should show biometric lock
final shouldShowBiometricLockProvider = StateProvider<bool>((ref) => false);

/// Provider to track the last time app went to background
final lastBackgroundTimeProvider = StateProvider<DateTime?>((ref) => null);

/// Provider to store the last route before app went to background
final lastRouteProvider = StateProvider<String?>((ref) => null);

/// App Lifecycle Manager Widget
/// Wraps your entire app and manages biometric authentication on app resume
class AppLifecycleManager extends ConsumerStatefulWidget {
  final Widget child;

  /// Duration after which biometric authentication is required
  /// Default is 2 seconds
  final Duration lockDuration;

  const AppLifecycleManager({
    super.key,
    required this.child,
    this.lockDuration = const Duration(seconds: 2),
  });

  @override
  ConsumerState<AppLifecycleManager> createState() =>
      _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends ConsumerState<AppLifecycleManager>
    with WidgetsBindingObserver, RouteAware {
  final storage = const FlutterSecureStorage();
  final auth = LocalAuthentication();
  DateTime? _lastPausedTime;
  DateTime? _lastSuccessfulAuthTime;
  bool _isCheckingBiometric = false;
  bool _hasCheckedOnLaunch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Check on app launch (cold start)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOnLaunch();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Get current route name and path
  Map<String, String?> _getCurrentRoute() {
    try {
      final router = ref.read(routerProvider);
      final location = router.routerDelegate.currentConfiguration;

      // Get the current path
      final path = location.uri.toString();

      // Try to get the route name from the current configuration
      String? routeName;
      if (location.matches.isNotEmpty) {
        final match = location.matches.last;
        // Cast to GoRoute to access the name property
        if (match.route is GoRoute) {
          routeName = (match.route as GoRoute).name;
        }
      }

      debugPrint('📍 Current path: $path, route name: $routeName');
      return {'path': path, 'name': routeName};
    } catch (e) {
      debugPrint('⚠️ Error getting current route: $e');
      return {};
    }
  }

  /// Save current route to storage
  Future<void> _saveCurrentRoute() async {
    final routeInfo = _getCurrentRoute();
    final routeName = routeInfo['name'];
    final routePath = routeInfo['path'];

    if (routeName != null && routeName.isNotEmpty) {
      await storage.write(key: 'last_route_name', value: routeName);
      ref.read(lastRouteProvider.notifier).state = routeName;
      debugPrint('💾 Saved current route name: $routeName');
    } else if (routePath != null && routePath.isNotEmpty) {
      // Fallback to path if name is not available
      await storage.write(key: 'last_route_path', value: routePath);
      debugPrint('💾 Saved current route path: $routePath');
    }
  }

  /// Check biometric on initial app launch
  Future<void> _checkOnLaunch() async {
    if (_hasCheckedOnLaunch) return;
    _hasCheckedOnLaunch = true;

    debugPrint('🚀 App launched - checking if biometric needed');

    // Read the last time app was closed
    final lastCloseTimeStr = await storage.read(key: 'last_app_close_time');

    if (lastCloseTimeStr != null) {
      try {
        final lastCloseTime = DateTime.parse(lastCloseTimeStr);
        final timeSinceClosed = DateTime.now().difference(lastCloseTime);

        debugPrint(
          '⏱️ Time since last close: ${timeSinceClosed.inSeconds} seconds',
        );

        if (timeSinceClosed >= widget.lockDuration) {
          // Enough time has passed, check biometric
          await _checkAndShowBiometric();
        } else {
          debugPrint('✅ Time threshold not met on launch, no biometric needed');
        }
      } catch (e) {
        debugPrint('⚠️ Error parsing last close time: $e');
        // If error, show biometric to be safe
        await _checkAndShowBiometric();
      }
    } else {
      // No last close time recorded, this might be first launch or data cleared
      debugPrint('ℹ️ No last close time found, checking biometric');
      await _checkAndShowBiometric();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    debugPrint('🔄 App Lifecycle State Changed: $state');

    switch (state) {
      case AppLifecycleState.paused:
        // NEW: Don't update pause time if we're currently showing biometric
        if (_isCheckingBiometric) {
          debugPrint('⚠️ Biometric check in progress, ignoring pause event');
          return;
        }

        // App going to background - save current route and time
        final now = DateTime.now();
        _lastPausedTime = now;
        ref.read(lastBackgroundTimeProvider.notifier).state = _lastPausedTime;

        // Save the current route
        await _saveCurrentRoute();

        // Save the time when app goes to background
        await storage.write(
          key: 'last_app_close_time',
          value: now.toIso8601String(),
        );

        debugPrint('⏸️ App Paused at: $_lastPausedTime');
        break;

      case AppLifecycleState.inactive:
        // App becoming inactive - DON'T update _lastPausedTime here
        // Just save to storage as backup
        if (_lastPausedTime == null && !_isCheckingBiometric) {
          final now = DateTime.now();
          await _saveCurrentRoute();
          await storage.write(
            key: 'last_app_close_time',
            value: now.toIso8601String(),
          );
          debugPrint('⚠️ App inactive at: $now');
        }
        break;

      case AppLifecycleState.resumed:
        // NEW: Don't handle resume if we're showing biometric
        if (_isCheckingBiometric) {
          debugPrint('⚠️ Biometric check in progress, ignoring resume event');
          return;
        }

        // App coming back to foreground
        debugPrint('▶️ App Resumed');
        await _handleAppResume();
        break;

      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App is detached or hidden
        if (!_isCheckingBiometric) {
          final now = DateTime.now();
          await _saveCurrentRoute();
          await storage.write(
            key: 'last_app_close_time',
            value: now.toIso8601String(),
          );
          debugPrint('🔚 App detached/hidden at: $now');
        }
        break;
    }
  }

  Future<void> _handleAppResume() async {
    if (_isCheckingBiometric) {
      debugPrint('⏭️ Already checking biometric, skipping...');
      return;
    }

    // NEW: Check if we just authenticated recently (within 5 seconds)
    if (_lastSuccessfulAuthTime != null) {
      final timeSinceAuth = DateTime.now().difference(_lastSuccessfulAuthTime!);
      if (timeSinceAuth.inSeconds < 5) {
        debugPrint(
          '✨ Recently authenticated (${timeSinceAuth.inSeconds}s ago), skipping biometric',
        );
        return;
      }
    }

    // Check if enough time has passed since app went to background
    if (_lastPausedTime != null) {
      final timeSinceBackground = DateTime.now().difference(_lastPausedTime!);
      debugPrint(
        '⏱️ Time since background: ${timeSinceBackground.inSeconds} seconds',
      );

      if (timeSinceBackground < widget.lockDuration) {
        debugPrint('✅ Time threshold not met, no biometric needed');
        return;
      }
    }

    await _checkAndShowBiometric();
  }

  Future<void> _checkAndShowBiometric() async {
    // Check if user is authenticated
    final token = await storage.read(key: 'access_token');
    final token2 = await storage.read(key: 'auth_token');
    final isAuthenticated = token != null && token2 != null && token.isNotEmpty;

    if (!isAuthenticated) {
      debugPrint('❌ User not authenticated, no biometric needed');
      return;
    }

    // Check if biometric is enabled
    final useBiometrics = await storage.read(key: 'use_biometrics');
    final isBiometricEnabled = useBiometrics == 'true';

    if (!isBiometricEnabled) {
      debugPrint('🔓 Biometric not enabled, skipping...');
      return;
    }

    // Check if device supports biometrics
    final isBiometricAvailable = await _checkBiometricAvailability();

    if (!isBiometricAvailable) {
      debugPrint('📱 Biometric not available on device');
      return;
    }

    // All conditions met, show biometric lock
    debugPrint('🔐 Showing biometric lock overlay');
    _isCheckingBiometric = true;

    if (mounted) {
      ref.read(shouldShowBiometricLockProvider.notifier).state = true;
    }
  }

  Future<bool> _checkBiometricAvailability() async {
    try {
      final isDeviceSupported = await auth.isDeviceSupported();
      final canCheckBiometrics = await auth.canCheckBiometrics;
      return isDeviceSupported && canCheckBiometrics;
    } catch (e) {
      debugPrint("❌ Error checking biometric availability: $e");
      return false;
    }
  }

  /// Callback when biometric authentication succeeds
  void _onBiometricSuccess() async {
    debugPrint('✅ Biometric authentication successful');
    _isCheckingBiometric = false;
    _lastSuccessfulAuthTime = DateTime.now();

    // Reset the last paused time to prevent immediate re-trigger
    _lastPausedTime = null;

    if (mounted) {
      ref.read(shouldShowBiometricLockProvider.notifier).state = false;

      // Try to restore the last route using route name first
      final lastRouteName = await storage.read(key: 'last_route_name');
      final lastRoutePath = await storage.read(key: 'last_route_path');

      if (lastRouteName != null && lastRouteName.isNotEmpty) {
        debugPrint('🔄 Restoring last route by name: $lastRouteName');
        try {
          // Use goNamed() with the route name
          ref.read(routerProvider).goNamed(lastRouteName);
          return;
        } catch (e) {
          debugPrint('⚠️ Error restoring route by name: $e');
        }
      }

      // Fallback to path if name navigation failed
      if (lastRoutePath != null &&
          lastRoutePath.isNotEmpty &&
          lastRoutePath != '/') {
        debugPrint('🔄 Restoring last route by path: $lastRoutePath');
        try {
          ref.read(routerProvider).go(lastRoutePath);
          return;
        } catch (e) {
          debugPrint('⚠️ Error restoring route by path: $e');
        }
      }

      // Final fallback to home
      debugPrint('ℹ️ No saved route or restoration failed, going to home');
      ref.read(routerProvider).goNamed(homeNav);
    }
  }

  /// Callback when biometric authentication fails
  void _onBiometricFailure() {
    debugPrint('❌ Biometric authentication failed');
    _isCheckingBiometric = false;
    // Keep the lock screen visible until successful authentication
  }

  @override
  Widget build(BuildContext context) {
    final shouldShowLock = ref.watch(shouldShowBiometricLockProvider);

    return Stack(
      children: [
        // Your main app
        widget.child,

        // Biometric lock overlay
        if (shouldShowLock)
          BiometricLockOverlay(
            onSuccess: _onBiometricSuccess,
            onFailure: _onBiometricFailure,
          ),
      ],
    );
  }
}

/// Biometric Lock Overlay Widget
/// Shows a full-screen overlay requiring biometric authentication
class BiometricLockOverlay extends ConsumerStatefulWidget {
  final VoidCallback onSuccess;
  final VoidCallback onFailure;

  const BiometricLockOverlay({
    super.key,
    required this.onSuccess,
    required this.onFailure,
  });

  @override
  ConsumerState<BiometricLockOverlay> createState() =>
      _BiometricLockOverlayState();
}

class _BiometricLockOverlayState extends ConsumerState<BiometricLockOverlay> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticating = false;
  String _statusMessage = 'Touch the fingerprint sensor or look at your device';
  int _failedAttempts = 0;
  final int _maxAttempts = 3;

  @override
  void initState() {
    super.initState();
    // Auto-trigger authentication when overlay appears
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate();
    });
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _statusMessage = 'Authenticating...';
    });

    try {
      final didAuthenticate = await auth.authenticate(
        localizedReason: 'Verify your identity to continue',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          sensitiveTransaction: true,
        ),
      );

      if (mounted) {
        if (didAuthenticate) {
          setState(() {
            _statusMessage = 'Authentication successful!';
          });
          await Future.delayed(const Duration(milliseconds: 300));
          // Don't navigate here - let the callback handle navigation
          widget.onSuccess();
        } else {
          _handleFailedAuthentication();
        }
      }
    } catch (e) {
      debugPrint("Authentication error: $e");
      if (mounted) {
        _handleFailedAuthentication();
      }
    }
  }

  void _handleFailedAuthentication() {
    _failedAttempts++;

    if (_failedAttempts >= _maxAttempts) {
      setState(() {
        _statusMessage =
            'Too many failed attempts, we might have to ban this account if error continues, kindly contact support if you need any assistance.';
        _isAuthenticating = false;
      });
      widget.onFailure();
      // Optionally navigate to login screen after a delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          // Navigate to login
          // ref.read(routerProvider).goNamed(loginScreen);
        }
      });
    } else {
      setState(() {
        _statusMessage =
            'Authentication failed. Try again. (${_maxAttempts - _failedAttempts} attempts left)';
        _isAuthenticating = false;
      });
      widget.onFailure();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.95),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated fingerprint icon
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 1500),
                  tween: Tween<double>(begin: 0.8, end: 1.0),
                  curve: Curves.easeInOut,
                  builder: (context, double scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.fingerprint,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 40),

                // Title
                const Text(
                  'Authentication Required',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Status message
                Text(
                  _statusMessage,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                // Retry button (if not authenticating and failed)
                if (!_isAuthenticating && _statusMessage.contains('failed'))
                  ElevatedButton(
                    onPressed: _authenticate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Try Again',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                // Loading indicator
                if (_isAuthenticating)
                  const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
