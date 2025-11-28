import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/controller/auth_provider/loginauthsetup/login_notifier.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/router/app_router.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'personal_info_provider.g.dart';

// --- Model ---
class PersonalData {
  final String fullname;
  final String email; // NEW: Added email field
  final String phoneNumber;
  final String? profileImageUrl;

  PersonalData({
    required this.fullname,
    required this.email, // NEW: Required in constructor
    required this.phoneNumber,
    this.profileImageUrl,
  });

  // Factory to create model from API response
  factory PersonalData.fromJson(Map<String, dynamic> json) {
    // Extract the userData map, which is nested under 'userData'
    final userData = json['userData'] ?? json;

    // Safely extract the phone number, converting it to a string
    final dynamic rawPhone = userData['phone'] ?? userData['phoneNumber'];
    final String phoneNumberString =
        rawPhone != null ? rawPhone.toString() : '';

    return PersonalData(
      fullname: userData['name'] ?? userData['fullname'] ?? '',
      email: userData['email'] ?? '',
      phoneNumber: phoneNumberString,
      profileImageUrl: userData['profileImageUrl'],
    );
  }

  // Method to check if the data is valid (i.e., not initial placeholder)
  bool get isValid => fullname.isNotEmpty;
}

// --- AsyncNotifier State ---
@Riverpod(keepAlive: true)
class PersonalInfoNotifier extends _$PersonalInfoNotifier {
  // Constants - Now using only the relative path
  static const String updateProfilePath = 'updateuserprofile';

  // 1. Initial fetch logic goes into the build method
  @override
  Future<PersonalData> build() async {
    // Use ref.watch to get the authenticated Dio instance.
    final dio = ref.watch(authenticatedDioProvider);

    try {
      final response = await dio.get(updateProfilePath);

      return PersonalData.fromJson(response.data);
    } on DioException catch (e) {
      // Handle the case where the access token is missing or refresh fails
      if (e.response?.statusCode == 401) {
        // If unauthenticated, return a default state using empty strings
        // NEW: Added email to the default constructor call
        return PersonalData(fullname: '', email: '', phoneNumber: '');
      }

      // Re-throw exception if the network call failed critically
      ref.read(routerProvider).pushReplacementNamed(loginScreen);
      throw Exception(
        e.response?.data['message'] ??
            'Failed to fetch user data: Network Error',
      );
    } catch (e) {
      // Return a default state on unexpected errors during initial load
      throw Exception('An unexpected error occurred during initial load: $e');
    }
  }

  // 2. Update user data
  Future<String> updatePersonalInfo({
    required String fullname,
    required String phoneNumber,
    String? profileImageFilePath,
  }) async {
    state = const AsyncValue<PersonalData>.loading().copyWithPrevious(state);

    final dio = ref.read(authenticatedDioProvider);

    try {
      // 1. Prepare data for submission, including potential file upload
      final Map<String, dynamic> data = {
        'fullname': fullname,
        'phoneNumber': phoneNumber,
      };

      // 2. If a file path is provided, convert data to FormData for multipart request
      dynamic requestData = data;
      if (profileImageFilePath != null) {
        final fileName = profileImageFilePath.split('/').last;

        // Use FormData for file uploads
        final formData = FormData.fromMap({
          ...data,
          // 'profile_image' must match the expected field name on your Django server
          'profile_image': await MultipartFile.fromFile(
            profileImageFilePath,
            filename: fileName,
          ),
        });
        requestData = formData;
      }

      // 3. Send the request
      final response = await dio.post(updateProfilePath, data: requestData);

      final updatedData = PersonalData.fromJson(response.data);

      // 4. Update Riverpod state with the new data
      state = AsyncValue.data(updatedData);

      // 5. CRITICAL: Update local secure storage
      final loginNotifier = ref.read(loginNotifierProvider.notifier);

      await loginNotifier.updateLocalProfileData(
        name: updatedData.fullname,
        profileImageUrl: updatedData.profileImageUrl,
      );
      // ------------------------------------------

      final storage = const FlutterSecureStorage();
      final localName = response.data['userData']['name'];
      // update username display in app
      ref.invalidate(usernameProvider);
      await storage.write(key: 'username', value: localName);

      return response.data['message'] ?? 'Profile updated successfully!';
    } on DioException catch (e, st) {
      final errorMessage =
          e.response?.data['message'] ?? 'Update failed. Please try again.';

      state = AsyncValue<PersonalData>.error(
        errorMessage,
        st,
      ).copyWithPrevious(state);

      return errorMessage;
    } catch (e, st) {
      state = AsyncValue<PersonalData>.error(
        e.toString(),
        st,
      ).copyWithPrevious(state);
      return 'An unexpected error occurred during update.';
    }
  }
}
