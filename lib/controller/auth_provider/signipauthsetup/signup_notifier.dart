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

  // New method to set the data from the first page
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

  // Final submission method that takes data from the second page
  Future<void> submitSignup({
    required String selectedState,
    required String pin,
    required String password,
    required String confirmPassword,
    String? referralCode, // Optional parameter
  }) async {
    state = SignupLoading();

    // Input validation can be done here as a sanity check
    if (password != confirmPassword) {
      state = SignupError('Passwords do not match.');
      return;
    }

    try {
      // Create the full data object to send to the API
      final Map<String, dynamic> signupData = {
        'name': '$_firstName $_lastName',
        'phone': _phoneNumber,
        'email': _email,
        // 'state': selectedState,
        'accesspin': pin,
        'password': password,
        "password_confirmation": confirmPassword,
        'refer_by': referralCode,
      };

      print(signupData);

      if (pin.length != 4) {
        throw DioException(
          requestOptions: RequestOptions(),
          response: Response(
            requestOptions: RequestOptions(),
            data: {
              'message': 'Validation error',
              'errors': {
                'accesspin': ['The accesspin must be 4 digits.'],
                // You can add other fields here
              },
            },
            statusCode: 422,
          ),
        );
      }

      // Simulate API call with Dio
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );

      // Check local backend
      final checklocaldb = await dio.post(
        'https://maxplug.sharpshopper.ng/userlogincheck',
        data: {
          'email': _email,
          'password': password,
          'fullname': '$_firstName $_lastName',
          'phone': _phoneNumber,
        },
      );

      if (checklocaldb.statusCode == 200 ||
          checklocaldb.data['status'] == 200) {
        // // save fcm token to backend
        print('checklocaldb');
        print(checklocaldb);
        print('checklocaldb.data');
        print(checklocaldb.data);
        print("checklocaldb.data['data']['token']['access']");
        print(checklocaldb.data['data']['token']['access']);

        // ✅ Save locally
        final localData = checklocaldb.data['data'];
        // print('localData');
        // print(localData);
        try {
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
          await storage.write(
            key: 'maxplugbankaccountname',
            value: localData['name'],
          );
        } catch (e) {
          print('Error occured: $e');
          return;
        }

        // FIRST BACKEND
        final response = await dio.post(
          'https://maxplug.xyz/app/auth/register',
          data: signupData,
        );
        print('response');
        print(response);
        final token = response.data['token'];
        await storage.write(key: 'auth_token', value: token);

        if (token == null || token is! String || token.isEmpty) {
          throw Exception('Authentication token missing or invalid.');
        }

        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: _email, password: password);
        print('userCredential');

        User firebaseUser = userCredential.user!;
        print('firebaseUser');
        print(firebaseUser);

        // ✅ Save user to Firestore
        await saveUserToFirestore(
          uid: firebaseUser.uid,
          email: _email,
          name: '$_firstName $_lastName',
          // fcmToken: fcmToken ?? "",
        );

        //  success response
        await Future.delayed(const Duration(seconds: 2));

        state = SignupSuccess();
        print('SignupSuccess CALLED');

        // ✅ INVALIDATE ALL PROVIDERS TO REFRESH DATA
        ref.invalidate(usernameProvider);
        ref.invalidate(personalInfoNotifierProvider);
        ref.invalidate(verificationStatusNotifierProvider);
        ref.invalidate(dashboardNotifierProvider);
        ref.invalidate(kycStatusNotifierProvider);
        ref.read(routerProvider).pushReplacementNamed(homeNav);
      } else {
        throw Exception('User not verified in local database.');
      }

      // save user name in storage
    } on DioException catch (e) {
      String errorMessage = 'An unknown error occurred';
      Map<String, dynamic>? validationErrors;
      print(e.response?.data);

      // Check if the response has the 'errors' key for field-specific errors
      if (e.response?.data != null && e.response!.data is Map) {
        final responseData = e.response!.data as Map;
        if (responseData.containsKey('errors')) {
          validationErrors = responseData['errors'] as Map<String, dynamic>;
          errorMessage = responseData['message'] as String? ?? errorMessage;
        } else {
          errorMessage = responseData['message'] as String? ?? errorMessage;
        }
      }

      state = SignupError(errorMessage, validationErrors: validationErrors);
    } catch (e) {
      // Handle any other errors
      state = SignupError('Sign-up failed. Please try again.');
    }
  }
}
