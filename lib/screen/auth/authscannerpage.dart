// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:local_auth/local_auth.dart';
// import 'package:maxplug/constants/colors.dart';
// import 'package:maxplug/router/app_router.dart';
// import 'package:maxplug/router/route_constants.dart';
// import 'package:maxplug/utils/text.dart';
// import 'package:maxplug/widgets/app_button.dart';

// class AuthScannerAccess extends ConsumerStatefulWidget {
//   const AuthScannerAccess({super.key});

//   @override
//   ConsumerState<AuthScannerAccess> createState() => _AuthScannerAccessState();
// }

// class _AuthScannerAccessState extends ConsumerState<AuthScannerAccess>
//     with WidgetsBindingObserver {
//   final LocalAuthentication auth = LocalAuthentication();
//   bool _isAuthenticating = false;
//   String _authStatus = 'Touch the fingerprint sensor or look at your device';
//   int _failedAttempts = 0;
//   final int _maxFailedAttempts = 3;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     // Auto-trigger authentication when screen opens
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _authenticate();
//     });
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed && !_isAuthenticating) {
//       // Re-authenticate when app comes back to foreground
//       _authenticate();
//     }
//   }

//   Future<void> _authenticate() async {
//     if (_isAuthenticating) return;

//     setState(() {
//       _isAuthenticating = true;
//       _authStatus = 'Authenticating...';
//     });

//     try {
//       // Check if biometrics are available
//       final isDeviceSupported = await auth.isDeviceSupported();
//       final canCheckBiometrics = await auth.canCheckBiometrics;

//       if (!isDeviceSupported || !canCheckBiometrics) {
//         setState(() {
//           _authStatus = 'Biometric authentication not available';
//           _isAuthenticating = false;
//         });
//         // Navigate to home if biometrics not available
//         _navigateToHome();
//         return;
//       }

//       // Attempt authentication
//       final didAuthenticate = await auth.authenticate(
//         localizedReason: 'Scan your fingerprint or face to access the app',
//         options: const AuthenticationOptions(
//           biometricOnly: true,
//           stickyAuth: true,
//           sensitiveTransaction: true,
//         ),
//       );

//       if (didAuthenticate && mounted) {
//         setState(() {
//           _authStatus = 'Authentication successful!';
//         });
//         await Future.delayed(const Duration(milliseconds: 500));
//         _navigateToHome();
//       } else {
//         // Authentication failed
//         _failedAttempts++;

//         if (_failedAttempts >= _maxFailedAttempts) {
//           setState(() {
//             _authStatus = 'Too many failed attempts. Using password instead.';
//             _isAuthenticating = false;
//           });
//           // After too many failed attempts, redirect to login
//           await Future.delayed(const Duration(seconds: 2));
//           _usePassword();
//         } else {
//           setState(() {
//             _authStatus =
//                 'Authentication failed. Please try again. (${_maxFailedAttempts - _failedAttempts} attempts remaining)';
//             _isAuthenticating = false;
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint("Authentication error: $e");
//       setState(() {
//         _authStatus = 'Authentication error. Please try again.';
//         _isAuthenticating = false;
//       });
//     }
//   }

//   void _navigateToHome() {
//     if (mounted) {
//       ref.read(routerProvider).goNamed(homeNav);
//     }
//   }

//   void _usePassword() {
//     // Navigate to login screen for password authentication
//     if (mounted) {
//       ref.read(routerProvider).goNamed(loginScreen);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: scaffoldBackgroundColor,
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.all(24.w),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Spacer(),

//               // Biometric Icon with Animation
//               TweenAnimationBuilder(
//                 duration: const Duration(milliseconds: 1000),
//                 tween: Tween<double>(begin: 0.8, end: 1.0),
//                 curve: Curves.easeInOut,
//                 builder: (context, double scale, child) {
//                   return Transform.scale(
//                     scale: scale,
//                     child: Container(
//                       padding: EdgeInsets.all(40.w),
//                       decoration: BoxDecoration(
//                         color: primaryLight.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(
//                         Icons.fingerprint,
//                         size: 120.sp,
//                         color: primaryLight,
//                       ),
//                     ),
//                   );
//                 },
//               ),

//               SizedBox(height: 40.h),

//               // Title
//               AppText.body(
//                 'Biometric Authentication',
//                 fontSize: 24.sp,
//                 fontWeight: FontWeight.bold,
//                 color: black,
//                 textAlign: TextAlign.center,
//               ),

//               SizedBox(height: 16.h),

//               // Status message
//               AppText.body(
//                 _authStatus,
//                 fontSize: 14.sp,
//                 color: grey,
//                 textAlign: TextAlign.center,
//               ),

//               SizedBox(height: 40.h),

//               // Retry button (shown only if authentication failed)
//               if (!_isAuthenticating &&
//                   (_authStatus.contains('failed') ||
//                       _authStatus.contains('error')) &&
//                   _failedAttempts < _maxFailedAttempts)
//                 SizedBox(
//                   width: double.infinity,
//                   child: AppButton.primary(
//                     title: 'Try Again',
//                     onTap: _authenticate,
//                   ),
//                 ),

//               if (!_isAuthenticating &&
//                   (_authStatus.contains('failed') ||
//                       _authStatus.contains('error')) &&
//                   _failedAttempts < _maxFailedAttempts)
//                 SizedBox(height: 16.h),

//               // Use password button
//               if (!_isAuthenticating)
//                 TextButton(
//                   onPressed: _usePassword,
//                   child: AppText.body(
//                     'Use Password Instead',
//                     fontSize: 14.sp,
//                     color: primary,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),

//               const Spacer(),

//               // Loading indicator
//               if (_isAuthenticating)
//                 CircularProgressIndicator(color: primaryLight, strokeWidth: 3),

//               SizedBox(height: 20.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
