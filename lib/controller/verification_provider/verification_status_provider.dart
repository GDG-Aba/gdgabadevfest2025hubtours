import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
part 'verification_status_provider.g.dart';

@riverpod
Future<bool> verificationStatusNotifier(Ref ref) async {
  print('verificationStatusNotifier CALLED');

  const storage = FlutterSecureStorage();

  // 1. Check storage first for kycstatus (updated on login)
  final kycStatus = await storage.read(key: 'kycstatus');
  print('KYC Status from storage: $kycStatus');

  // If kycstatus is 'true', return immediately without API call
  if (kycStatus == 'verified') {
    print('KYC already verified from login response - skipping API call');
    ref.keepAlive();
    return true;
  }

  // 2. If kycstatus is not true, proceed with API verification
  print('KYC status not verified, checking with backend...');

  // Get user identifier (username/email) from secure storage.
  final useremail = await storage.read(key: 'useremail');

  if (useremail == null) {
    print('useremail is null');
    // Cannot check status without an identifier
  }

  // Add a simple delay to prevent hammering the API during rapid reloads
  await Future.delayed(const Duration(milliseconds: 100));
  final dio = ref.watch(authenticatedDioProvider);

  try {
    final response = await dio.get(
      'https://maxplug.sharpshopper.ng/checkverificationstatus',
    );

    // Check API verification status
    final apiVerified = response.data['verificationStatus'] == true;

    // Check storage approval flags
    final level1Approved =
        await storage.read(key: 'levelonekycapproval') == 'true';
    final level2Approved =
        await storage.read(key: 'leveltwokycapproval') == 'true';

    print('API Verified: $apiVerified');
    print('Level 1 Approved: $level1Approved');
    print('Level 2 Approved: $level2Approved');

    // Final verification status - must pass all checks
    final isVerified = apiVerified && level1Approved && level2Approved;

    print('Final Verification Status: $isVerified');

    // If verification is successful, update kycstatus in storage
    if (isVerified) {
      print('Verification successful - updating kycstatus in storage');
      await storage.write(key: 'kycstatus', value: 'verified');
    } else {
      // Log why verification failed
      if (!apiVerified) {
        print('Verification failed: API returned false');
      }
      if (!level1Approved) {
        print('Verification failed: Level 1 not approved');
      }
      if (!level2Approved) {
        print('Verification failed: Level 2 not approved');
      }
      // Update kycstatus to false in storage
    }

    ref.keepAlive();
    return isVerified;
  } on DioException catch (e) {
    print('DioException caught in verificationStatusNotifier:');

    // Check if the error response data is a String
    if (e.response?.data is String && e.response!.data.contains('not found')) {
      return false;
    }

    // Try to extract a meaningful error message from the response data,
    // otherwise use a generic message based on the status code.
    final errorMessage =
        (e.response?.data is Map)
            ? e.response?.data['message'] ??
                'Failed to fetch verification status.'
            : 'API call failed with status ${e.response?.statusCode ?? 'Unknown'}.';

    // For verification status, we return false instead of throwing
    // to prevent UI crashes, but we log the error
    print('Verification status error: $errorMessage');
    return false;
  } catch (e) {
    print('Unknown Error caught in verificationStatusNotifier:');
    print(e);
    return false;
  }
}

// Verification controller provider
@riverpod
class VerificationController extends _$VerificationController {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Map<String, dynamic>? build() {
    return null; // Initially no result
  }

  Future<Map<String, dynamic>> submitLevelOneVerification() async {
    print('submitLevelOneVerification CALLED');

    try {
      final dio = ref.watch(authenticatedDioProvider);
      final response = await dio.get(
        'https://maxplug.sharpshopper.ng/checkverificationstatus',
      );

      final kycdetails = response.data['kycDetails'];
      print('kycdetails');
      print(kycdetails);
      final upgradeBody = {
        "level": 1,
        "dob": kycdetails['dob']?.toString() ?? '',
        "state": kycdetails['state']?.toString() ?? '',
        "city": kycdetails['city']?.toString() ?? '',
        "address": kycdetails['address']?.toString() ?? '',
        "bvn": kycdetails['bvn']?.toString() ?? '',
        "nin": kycdetails['nin']?.toString() ?? '',
      };

      final kycvalidationdio = ref.read(apiServiceProvider);

      final upgradeResponse = await kycvalidationdio.post(
        'https://maxplug.xyz/app/account/upgrade',
        data: upgradeBody,
      );
      print('Upgrade API Response: $upgradeResponse');

      // Check if response indicates success
      if (upgradeResponse.statusCode == 200 &&
          upgradeResponse.statusCode != 300) {
        await _storage.write(key: 'levelonekycapproval', value: 'true');
        await _storage.write(key: 'levelonekycerror', value: '');

        // Check if both levels are now approved
        final level2Approved =
            await _storage.read(key: 'leveltwokycapproval') == 'true';
        if (level2Approved) {
          // Both levels approved, update kycstatus
          await _storage.write(key: 'kycstatus', value: 'verified');
          print('Both levels approved - kycstatus updated to verified');
        }

        final result = {
          'success': true,
          'message': 'Level 1 verification successful',
        };

        // Update state with result
        state = result;

        // Invalidate verification status to refresh
        ref.invalidate(verificationStatusNotifierProvider);

        return result;
      } else {
        // Handle non-200 responses
        await _storage.write(key: 'levelonekycapproval', value: 'false');
        final errorMessage =
            upgradeResponse.data?['message'] ?? 'NIN or BVN is invalid';
        await _storage.write(key: 'levelonekycerror', value: errorMessage);

        final result = {'success': false, 'message': errorMessage};

        state = result;

        // Invalidate verification status to refresh
        ref.invalidate(verificationStatusNotifierProvider);

        return result;
      }
    } on DioException catch (e) {
      await _storage.write(key: 'levelonekycapproval', value: 'false');

      String errorMessage;
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          errorMessage =
              e.response!.data['message'] ??
              e.response!.data['error'] ??
              'An error occurred. Invalid NIN or BVN, please check and try again';
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        } else {
          errorMessage =
              'An error occurred. Invalid NIN or BVN, please check and try again';
        }
      } else {
        errorMessage =
            'An error occurred. Invalid NIN or BVN, please check and try again';
      }

      await _storage.write(key: 'levelonekycerror', value: errorMessage);
      print('Level 1 Verification Error: $errorMessage');

      final result = {'success': false, 'message': errorMessage};

      state = result;

      // Invalidate verification status to refresh
      ref.invalidate(verificationStatusNotifierProvider);

      return result;
    } catch (e) {
      await _storage.write(key: 'levelonekycapproval', value: 'false');
      final errorMessage =
          'An error occurred. Invalid NIN or BVN, please check and try again';
      await _storage.write(key: 'levelonekycerror', value: errorMessage);

      print('Unknown error in Level 1 verification: $e');
      final result = {'success': false, 'message': errorMessage};

      state = result;

      // Invalidate verification status to refresh
      ref.invalidate(verificationStatusNotifierProvider);

      return result;
    }
  }

  // Helper: convert image URL to File
  Future<File> _urlToFile(String imageUrl) async {
    Dio dio = Dio();
    final dir = await getTemporaryDirectory();
    final fileName = imageUrl.split('/').last;
    final filePath = '${dir.path}/$fileName';
    await dio.download(imageUrl, filePath);
    return File(filePath);
  }

  Future<Map<String, dynamic>> submitLevelTwoVerification() async {
    try {
      final dio = ref.watch(authenticatedDioProvider);
      final kycvalidationdio = ref.read(apiServiceProvider);

      final response = await dio.get(
        'https://maxplug.sharpshopper.ng/checkverificationstatus',
      );

      print('submitLevelTwoVerification CALLED');
      final kycdetails = response.data['kycDetails'];
      print('kycdetails: $kycdetails');

      // ✅ Convert URLs to files
      final proofOfAddressFile = await _urlToFile(
        kycdetails['utilitybillimage']?.toString() ?? '',
      );
      final ninSlipFile = await _urlToFile(
        kycdetails['idcard']?.toString() ?? '',
      );
      final userImageFile = await _urlToFile(
        kycdetails['passportphotograph']?.toString() ?? '',
      );

      // ✅ Prepare multipart form data
      final formData = FormData.fromMap({
        "level": 2,
        "proof_of_address": await MultipartFile.fromFile(
          proofOfAddressFile.path,
          filename: "proof_of_address.jpg",
        ),
        "nin_slip": await MultipartFile.fromFile(
          ninSlipFile.path,
          filename: "nin_slip.jpg",
        ),
        "user_image": await MultipartFile.fromFile(
          userImageFile.path,
          filename: "user_image.jpg",
        ),
      });

      print('Submitting Level 2 upgrade with actual files...');
      print(formData);

      final upgradeResponse = await kycvalidationdio.post(
        'https://maxplug.xyz/app/account/upgrade',
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      print('Upgrade API Response: $upgradeResponse');

      // ✅ Handle success
      if (upgradeResponse.statusCode == 200 &&
          upgradeResponse.statusCode != 300) {
        await _storage.write(key: 'leveltwokycapproval', value: 'true');
        await _storage.write(key: 'leveltwokycerror', value: '');

        // Check if level 1 is also approved
        final level1Approved =
            await _storage.read(key: 'levelonekycapproval') == 'true';
        if (level1Approved) {
          // Both levels approved, update kycstatus
          await _storage.write(key: 'kycstatus', value: 'verified');
          print('Both levels approved - kycstatus updated to verified');
        }

        final result = {
          'success': true,
          'message': 'Level 2 verification successful',
        };

        state = result;
        ref.invalidate(verificationStatusNotifierProvider);
        return result;
      } else {
        await _storage.write(key: 'leveltwokycapproval', value: 'false');
        final errorMessage =
            upgradeResponse.data?['message'] ?? 'Upload failed. Please retry.';
        await _storage.write(key: 'leveltwokycerror', value: errorMessage);

        final result = {'success': false, 'message': errorMessage};
        state = result;
        ref.invalidate(verificationStatusNotifierProvider);
        return result;
      }
    } on DioException catch (e) {
      await _storage.write(key: 'leveltwokycapproval', value: 'false');
      final errorMessage =
          e.response?.data.toString() ??
          'An error occurred while uploading your files.';
      await _storage.write(key: 'leveltwokycerror', value: errorMessage);
      print('Level 2 Verification Error: $errorMessage');
      final result = {'success': false, 'message': errorMessage};
      state = result;
      ref.invalidate(verificationStatusNotifierProvider);
      return result;
    } catch (e) {
      await _storage.write(key: 'leveltwokycapproval', value: 'false');
      final errorMessage =
          'Unexpected error while submitting level 2 verification.';
      await _storage.write(key: 'leveltwokycerror', value: errorMessage);
      print('Unknown error in Level 2 verification: $e');
      final result = {'success': false, 'message': errorMessage};
      state = result;
      ref.invalidate(verificationStatusNotifierProvider);
      return result;
    }
  }

  // Helper method to check current approval status
  Future<Map<String, bool>> getCurrentApprovalStatus() async {
    final level1Approved =
        await _storage.read(key: 'levelonekycapproval') == 'true';
    final level2Approved =
        await _storage.read(key: 'leveltwokycapproval') == 'true';

    return {'level1Approved': level1Approved, 'level2Approved': level2Approved};
  }

  // Method to manually set approval status (for testing/debugging)
  Future<void> setApprovalStatus({bool? level1, bool? level2}) async {
    if (level1 != null) {
      await _storage.write(
        key: 'levelonekycapproval',
        value: level1.toString(),
      );
    }
    if (level2 != null) {
      await _storage.write(
        key: 'leveltwokycapproval',
        value: level2.toString(),
      );
    }

    // Check if both levels are now approved and update kycstatus
    final level1Approved =
        await _storage.read(key: 'levelonekycapproval') == 'true';
    final level2Approved =
        await _storage.read(key: 'leveltwokycapproval') == 'true';

    if (level1Approved && level2Approved) {
      await _storage.write(key: 'kycstatus', value: 'verified');
    } else {}

    // Invalidate verification status to refresh with new approval status
    ref.invalidate(verificationStatusNotifierProvider);
  }

  void clearResult() {
    state = null;
  }
}
