// signup_notifier.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import 'signup_state.dart';

part 'signup_notifier.g.dart';

Future<void> saveUserToFirestore({
  required String uid,
  required String email,
  required String name,
}) async {
  print('=== SAVING USER TO FIRESTORE ===');
  print('UID: $uid');
  print('Email: $email');
  print('Name: $name');

  try {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    print('✅ User saved to Firestore successfully');
  } catch (e) {
    print('❌ FIRESTORE SAVE ERROR: $e');
    rethrow;
  }
}

@Riverpod(keepAlive: true)
class SignupNotifier extends _$SignupNotifier {
  @override
  SignupState build() {
    return SignupInitial();
  }

  final storage = const FlutterSecureStorage();

  // Temporary storage for data from the first registration page
  String _firstName = '';
  String _lastName = '';
  String _phoneNumber = '';
  String _email = '';

  // Set data from first page
  void setFirstPageData({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String email,
  }) {
    _firstName = firstName;
    _lastName = lastName;
    _phoneNumber = phoneNumber;
    _email = email;
  }

  // Final submission method
  Future<void> submitSignup({
    required String selectedState,
    required String pin,
    required String password,
    required String confirmPassword,
    String? referralCode,
  }) async {
    state = SignupLoading();

    // Validate passwords match
    if (password != confirmPassword) {
      state = SignupError('Passwords do not match.');
      return;
    }

    // Validate pin length
    if (pin.length != 4) {
      state = SignupError(
        'Invalid PIN',
        validationErrors: {
          'accesspin': ['The access pin must be 4 digits.'],
        },
      );
      return;
    }

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      ),
    );

    User? firebaseUser;
    bool localDbSuccess = false;
    bool maxplugApiSuccess = false;

    try {
      final fullName = '$_firstName $_lastName';

      print('\n=== STARTING SIGNUP PROCESS ===');
      print('Name: $fullName');
      print('Email: $_email');
      print('Phone: $_phoneNumber');
      print('State: $selectedState');
      print('================================\n');

      // STEP 1: Register on Local Database (Sharp Shopper)
      print('📡 STEP 1: Registering on local database...');

      final localDbResponse = await dio.post(
        'https://maxplug.sharpshopper.ng/userlogincheck',
        data: {
          'email': _email,
          'password': password,
          'fullname': fullName,
          'phone': _phoneNumber,
        },
      );

      print('Local DB Response Status: ${localDbResponse.statusCode}');
      print('Local DB Response Response: ${localDbResponse.data}');
      print('Local DB Response Data: ${localDbResponse.data['data']}');

      // Check if local DB registration was successful
      if (localDbResponse.statusCode == 200 ||
          (localDbResponse.data['status'] == 200 ||
              localDbResponse.data['status'] == '200')) {
        print('✅ Local DB registration successful');
        localDbSuccess = true;

        // Extract tokens from response - FIXED: Token is at top level
        final responseData = localDbResponse.data;

        // Token is at the ROOT level of the response
        final userData = responseData;
        final tokenData = userData?['token'];

        print('📦 Token Data: $tokenData');
        print('📦 User Data: $userData');

        if (tokenData == null) {
          throw Exception('Missing token in local DB response');
        }

        // Save tokens to secure storage
        await storage.write(
          key: 'access_token',
          value: tokenData['access']?.toString() ?? '',
        );
        await storage.write(
          key: 'refresh_token',
          value: tokenData['refresh']?.toString() ?? '',
        );
        await storage.write(
          key: 'useremail',
          value: userData['email']?.toString() ?? _email,
        );
        await storage.write(
          key: 'username',
          value: userData['name']?.toString() ?? fullName,
        );
        await storage.write(
          key: 'maxplugbankaccountname',
          value: userData['name']?.toString() ?? fullName,
        );

        // Save firebase custom token if available
        if (userData['firebase_custom_token'] != null) {
          await storage.write(
            key: 'firebase_custom_token',
            value: userData['firebase_custom_token'].toString(),
          );
          print('✅ Firebase custom token saved');
        }

        print('✅ Tokens saved to secure storage');

        // STEP 2: Register on MaxPlug API
        print('\n📡 STEP 2: Registering on MaxPlug API...');

        final maxplugData = {
          'name': fullName,
          'phone': _phoneNumber,
          'email': _email,
          'accesspin': pin,
          'password': password,
          'password_confirmation': confirmPassword,
          'refer_by': referralCode ?? '',
        };

        print('MaxPlug Request Data: $maxplugData');

        final maxplugResponse = await dio.post(
          'https://maxplug.xyz/app/auth/register',
          data: maxplugData,
        );

        print('MaxPlug Response Status: ${maxplugResponse.statusCode}');
        print('MaxPlug Response Data: ${maxplugResponse.data}');

        // Extract and save auth token
        final authToken = maxplugResponse.data['token'];

        if (authToken == null || authToken.toString().isEmpty) {
          throw Exception('MaxPlug API did not return a valid token');
        }

        await storage.write(key: 'auth_token', value: authToken.toString());
        print('✅ MaxPlug registration successful, token saved');
        maxplugApiSuccess = true;

        // STEP 3: Register on Firebase
        print('\n📡 STEP 3: Creating Firebase account...');

        try {
          UserCredential userCredential = await FirebaseAuth.instance
              .createUserWithEmailAndPassword(
                email: _email,
                password: password,
              );

          firebaseUser = userCredential.user;

          if (firebaseUser == null) {
            throw Exception('Firebase user creation failed');
          }

          print('✅ Firebase account created: ${firebaseUser.uid}');

          // STEP 4: Save user to Firestore
          print('\n📡 STEP 4: Saving user to Firestore...');

          await saveUserToFirestore(
            uid: firebaseUser.uid,
            email: _email,
            name: fullName,
          );

          print('✅ User saved to Firestore');
        } on FirebaseAuthException catch (e) {
          print('❌ Firebase Auth Error: ${e.code} - ${e.message}');

          // If Firebase account already exists, try to sign in
          if (e.code == 'email-already-in-use') {
            print('🔄 Email already exists, attempting sign in...');

            try {
              UserCredential signInCredential = await FirebaseAuth.instance
                  .signInWithEmailAndPassword(
                    email: _email,
                    password: password,
                  );

              firebaseUser = signInCredential.user;
              print('✅ Signed in to existing Firebase account');

              if (firebaseUser != null) {
                await saveUserToFirestore(
                  uid: firebaseUser.uid,
                  email: _email,
                  name: fullName,
                );
              }
            } catch (signInError) {
              print('❌ Firebase sign in failed: $signInError');
              throw Exception(
                'Firebase: Email already in use with different password',
              );
            }
          } else {
            throw Exception('Firebase error: ${e.message}');
          }
        }

        // ALL STEPS SUCCESSFUL
        print('\n✅✅✅ ALL REGISTRATION STEPS COMPLETED SUCCESSFULLY ✅✅✅\n');

        // Small delay for better UX
        await Future.delayed(const Duration(milliseconds: 500));

        state = SignupSuccess();

        // Invalidate all providers to refresh data
        ref.invalidate(usernameProvider);
        ref.invalidate(personalInfoNotifierProvider);
        ref.invalidate(verificationStatusNotifierProvider);
        ref.invalidate(dashboardNotifierProvider);
        ref.invalidate(kycStatusNotifierProvider);

        // Navigate to home
        ref.read(routerProvider).pushReplacementNamed(homeNav);
      } else {
        // Local DB registration failed
        final errorMsg =
            localDbResponse.data['message'] ??
            'Local database registration failed';
        throw Exception(errorMsg);
      }
    } on DioException catch (e) {
      print('\n❌ DIO EXCEPTION OCCURRED ❌');
      print('Response Status: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
      print('Error Message: ${e.message}');

      await _handleRollback(
        firebaseUser: firebaseUser,
        localDbSuccess: localDbSuccess,
        maxplugApiSuccess: maxplugApiSuccess,
      );

      String errorMessage = 'Registration failed';
      Map<String, dynamic>? validationErrors;

      if (e.response?.data != null && e.response!.data is Map) {
        final responseData = e.response!.data as Map<String, dynamic>;

        if (responseData.containsKey('errors')) {
          validationErrors = responseData['errors'] as Map<String, dynamic>?;
          errorMessage = responseData['message'] as String? ?? errorMessage;
        } else if (responseData.containsKey('message')) {
          errorMessage = responseData['message'] as String;
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      state = SignupError(errorMessage, validationErrors: validationErrors);
    } on FirebaseAuthException catch (e) {
      print('\n❌ FIREBASE AUTH EXCEPTION ❌');
      print('Error Code: ${e.code}');
      print('Error Message: ${e.message}');

      await _handleRollback(
        firebaseUser: firebaseUser,
        localDbSuccess: localDbSuccess,
        maxplugApiSuccess: maxplugApiSuccess,
      );

      String errorMessage = 'Firebase authentication failed';

      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'This email is already registered';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        default:
          errorMessage = e.message ?? errorMessage;
      }

      state = SignupError(errorMessage);
    } catch (e) {
      print('\n❌ GENERAL EXCEPTION ❌');
      print('Error: $e');

      await _handleRollback(
        firebaseUser: firebaseUser,
        localDbSuccess: localDbSuccess,
        maxplugApiSuccess: maxplugApiSuccess,
      );

      state = SignupError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // Rollback handler for failed registrations
  Future<void> _handleRollback({
    User? firebaseUser,
    required bool localDbSuccess,
    required bool maxplugApiSuccess,
  }) async {
    print('\n🔄 STARTING ROLLBACK PROCESS...');

    try {
      // Delete Firebase user if created
      if (firebaseUser != null) {
        print('Rolling back Firebase account...');
        await firebaseUser.delete();
        print('✅ Firebase account deleted');
      }

      // Clear stored tokens
      if (localDbSuccess || maxplugApiSuccess) {
        print('Clearing stored tokens...');
        await storage.delete(key: 'access_token');
        await storage.delete(key: 'refresh_token');
        await storage.delete(key: 'auth_token');
        await storage.delete(key: 'useremail');
        await storage.delete(key: 'username');
        await storage.delete(key: 'maxplugbankaccountname');
        await storage.delete(key: 'firebase_custom_token');
        print('✅ Tokens cleared');
      }

      print('✅ Rollback completed\n');
    } catch (e) {
      print('⚠️  Rollback warning: $e');
      // Don't throw here, just log the issue
    }
  }
}
