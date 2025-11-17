import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Provider to track if user is authenticated
final isAuthenticatedProvider = StateProvider<bool>((ref) => false);

// Provider to check if biometric should be shown
final shouldShowBiometricProvider = FutureProvider<bool>((ref) async {
  const storage = FlutterSecureStorage();

  // Check if user is logged in
  final token = await storage.read(key: 'auth_token');
  if (token == null || token.isEmpty) {
    return false; // User not logged in, don't show biometric
  }

  // Check if biometric is enabled
  final useBiometrics = await storage.read(key: 'use_biometrics');
  if (useBiometrics != 'true') {
    return false; // Biometric not enabled
  }

  // Check if credentials are stored
  final storedEmail = await storage.read(key: 'useremail');
  final storedPassword = await storage.read(key: 'userpassword');

  return storedEmail != null && storedPassword != null;
});

// App lifecycle notifier
class AppLifecycleNotifier extends StateNotifier<AppLifecycleState>
    with WidgetsBindingObserver {
  AppLifecycleNotifier() : super(AppLifecycleState.resumed) {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    this.state = state;
  }
}

final appLifecycleProvider =
    StateNotifierProvider<AppLifecycleNotifier, AppLifecycleState>((ref) {
      return AppLifecycleNotifier();
    });
