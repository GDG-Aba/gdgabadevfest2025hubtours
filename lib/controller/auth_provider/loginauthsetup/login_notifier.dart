import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ✅ Add this
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/kyc_provider/kyc_status_provider.dart';
import 'package:maxplug/controller/profile_update_provider/personal_info_provider.dart';
import 'package:maxplug/controller/verification_provider/verification_status_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import 'login_state.dart';
part 'login_notifier.g.dart';

@Riverpod(keepAlive: true)
class LoginNotifier extends _$LoginNotifier {
  @override
  LoginState build() => LoginInitial();

  Future<void> biometricLogin() async {
    final storage = const FlutterSecureStorage();
    final dio = Dio();

    try {
      // Retrieve saved credentials
      final email = await storage.read(key: 'useremail');
      final password = await storage.read(key: 'userpassword');

      if (email == null || password == null) {
        throw Exception('No saved credentials found for biometric login.');
      }

      state = LoginLoading();

      // 🔹 Perform same login flow as normal login
      final response = await dio.post(
        'https://maxplug.xyz/app/auth/login',
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'];
      final name = response.data['name'];

      if (token == null || token is! String || token.isEmpty) {
        throw Exception('Authentication token missing or invalid.');
      }

      // Check Django backend
      final checklocaldb = await dio.post(
        'https://maxplug.sharpshopper.ng/userlogincheck',
        data: {'email': email, 'password': password, 'fullname': name},
      );

      if (checklocaldb.statusCode == 200 ||
          checklocaldb.data['status'] == 200) {
        final localData = checklocaldb.data['data'];

        await storage.write(key: 'userpassword', value: password);
        await storage.write(key: 'useremail', value: email);
        await storage.write(
          key: 'access_token',
          value: localData['token']['access'],
        );
        await storage.write(
          key: 'access_token',
          value: localData['token']['access'],
        );
        await storage.write(
          key: 'refresh_token',
          value: localData['token']['refresh'],
        );

        state = LoginSuccess();
      } else {
        throw Exception('User not verified in local database.');
      }
    } catch (e) {
      state = LoginError('Biometric login failed. Please try again.');
      print('Biometric login error: $e');
    }
  }

  // --- NEW METHOD FOR UPDATING LOCAL PROFILE DATA ---
  /// Updates the stored name and profile image URL in FlutterSecureStorage.
  Future<void> updateLocalProfileData({
    required String name,
    required String? profileImageUrl,
  }) async {
    final storage = const FlutterSecureStorage();

    // Update the profile image URL (Write or delete the key)
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      await storage.write(key: 'profile_image_url', value: profileImageUrl);
    } else {
      // Clear the key if the image is removed or not present
      await storage.delete(key: 'profile_image_url');
    }

    print(
      'Local Storage updated: username=$name, profile_image_url=$profileImageUrl',
    );
  }

  Future<void> saveUserToFirestore({
    required String uid,
    required String email,
    required String name,
    // required String fcmToken,
  }) async {
    print('saveUserToFirestore called');
    print(uid);
    print(email);
    print(name);
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'name': name,
        // 'fcmToken': fcmToken,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('saveUserToFirestore RAN SUCCESSFULLY');
    } catch (e) {
      print('!!! FIRESTORE SAVE ERROR: $e');
      // Re-throw the error so it can be caught in the login function
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    print('login CALLED');
    print({'email': email, 'password': password});
    state = LoginLoading();
    final storage = const FlutterSecureStorage();
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );

      // Call external API
      final response = await dio.post(
        'https://maxplug.xyz/app/auth/login',
        data: {'email': email, 'password': password},
      );

      print('USER LOGIN DETAILS');
      print('Email: $email');
      print('response: $response');

      final token = response.data['token'];
      final name = response.data['name'];
      final phone = response.data['phone'];
      final kyc = response.data['kyc'];
      await storage.write(key: 'kycstatus', value: kyc);

      if (token == null || token is! String || token.isEmpty) {
        throw Exception('Authentication token missing or invalid.');
      }

      // Save main auth token
      await storage.write(key: 'auth_token', value: token);

      // Check local backend (Django)
      final checklocaldb = await dio.post(
        'https://maxplug.sharpshopper.ng/userlogincheck',
        data: {
          'email': email,
          'password': password,
          'fullname': name,
          'phone': phone,
        },
      );

      if (checklocaldb.statusCode == 200 ||
          checklocaldb.data['status'] == 200) {
        // Firebase authentication
        UserCredential userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        print(
          'SUCCESS: userCredential received! User UID: ${userCredential.user?.uid}',
        );

        User firebaseUser = userCredential.user!;

        // Save user to Firestore
        await saveUserToFirestore(
          uid: firebaseUser.uid,
          email: email,
          name: name,
        );

        // Save locally
        final localData = checklocaldb.data['data'];

        await storage.write(
          key: 'access_token',
          value: localData['token']['access'],
        );
        await storage.write(
          key: 'refresh_token',
          value: localData['token']['refresh'],
        );
        await storage.write(key: 'useremail', value: localData['email']);
        await storage.write(key: 'username', value: localData['name']);

        // ✅ INVALIDATE ALL PROVIDERS TO REFRESH DATA
        ref.invalidate(usernameProvider);
        ref.invalidate(personalInfoNotifierProvider);
        ref.invalidate(verificationStatusNotifierProvider);
        ref.invalidate(dashboardNotifierProvider);
        ref.invalidate(kycStatusNotifierProvider);

        state = LoginSuccess();
        ref.read(routerProvider).pushReplacementNamed(homeNav);
      } else {
        throw Exception('User not verified in local database.');
      }
    } on DioException catch (e) {
      if (e.response?.data['message'] != null) {
        print('DioException: ${e.response?.data['message']} ');
        state = LoginError('${e.response?.data['message']}');
      } else {
        state = LoginError(
          'An error occured while trying to log you in, kindly check your connectivity and try again.',
        );
      }

      return;
    } catch (e) {
      print('Error: $e');
      state = LoginError(
        e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Login failed. Please try again.',
      );
    }
  }
}
