import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_ios/local_auth_ios.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Check if biometrics are available on device
  Future<bool> isBiometricsAvailable() async {
    try {
      final isDeviceSupported = await _auth.isDeviceSupported();
      final canCheckBiometrics = await _auth.canCheckBiometrics;
      return isDeviceSupported && canCheckBiometrics;
    } catch (e) {
      debugPrint("Error checking biometric availability: $e");
      return false;
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      debugPrint("Error getting available biometrics: $e");
      return [];
    }
  }

  // Check if user has enabled biometric login
  Future<bool> isBiometricLoginEnabled() async {
    final useBiometrics = await _storage.read(key: 'use_biometrics');
    return useBiometrics == 'true';
  }

  // Authenticate with biometrics
  Future<bool> authenticate({
    String reason = 'Please authenticate to continue',
    bool biometricOnly = true,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'Biometric Authentication',
            cancelButton: 'Cancel',
            biometricHint: 'Verify identity',
            biometricNotRecognized: 'Not recognized. Try again.',
            biometricSuccess: 'Authentication successful',
            deviceCredentialsRequiredTitle: 'Device credentials required',
            deviceCredentialsSetupDescription: 'Device credentials required',
          ),
          IOSAuthMessages(
            cancelButton: 'Cancel',
            goToSettingsButton: 'Go to Settings',
            goToSettingsDescription: 'Please set up biometric authentication.',
            lockOut:
                'Biometric authentication is disabled. Please lock and unlock your screen to enable it.',
          ),
        ],
        options: AuthenticationOptions(
          biometricOnly: biometricOnly,
          stickyAuth: true,
          sensitiveTransaction: true,
        ),
      );
    } catch (e) {
      debugPrint("Authentication error: $e");
      return false;
    }
  }

  // Enable biometric login
  Future<void> enableBiometricLogin() async {
    await _storage.write(key: 'use_biometrics', value: 'true');
  }

  // Disable biometric login
  Future<void> disableBiometricLogin() async {
    await _storage.delete(key: 'use_biometrics');
    await _storage.delete(key: 'useremail');
    await _storage.delete(key: 'userpassword');
  }

  // Store credentials for biometric login
  Future<void> storeCredentials(String email, String password) async {
    await _storage.write(key: 'useremail', value: email);
    await _storage.write(key: 'userpassword', value: password);
  }

  // Get stored credentials
  Future<Map<String, String?>> getStoredCredentials() async {
    final email = await _storage.read(key: 'useremail');
    final password = await _storage.read(key: 'userpassword');
    return {'email': email, 'password': password};
  }

  // Check if credentials are stored
  Future<bool> hasStoredCredentials() async {
    final credentials = await getStoredCredentials();
    return credentials['email'] != null && credentials['password'] != null;
  }
}
