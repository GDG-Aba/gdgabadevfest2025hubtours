// ignore_for_file: non_constant_identifier_names

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
// Assuming these imports exist in your project structure
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/controller/auth_provider/user_provider.dart';
import 'package:maxplug/controller/verification_provider/verification_status_provider.dart';
import 'package:maxplug/utils/text.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kyc_status_provider.g.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const CustomAppbar({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: AppText.body(title, fontWeight: FontWeight.w500, fontSize: 14),
      backgroundColor: Colors.white,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

const Color primary = Color(0xFF007BFF);
const Color white = Colors.white;
const Color black = Colors.black;
const Color scaffoldBackgroundColor = Color(0xFFF7F7F7);

// --- Model ---
class KycStatusModel {
  final String? addressState;
  final String? city;
  final String? streetAddress;
  final String? birthDate;
  final String? homeaddress;

  final String? NIN;
  final String? BVN;
  final String? idcard_url;
  final String? utilitybillimage_url;
  final String? passportPhotoVerified_url;

  KycStatusModel({
    this.addressState,
    this.homeaddress,
    this.city,
    this.streetAddress,
    this.birthDate,
    this.NIN,
    this.BVN,
    this.idcard_url,
    this.utilitybillimage_url,
    this.passportPhotoVerified_url,
  });

  factory KycStatusModel.fromJson(Map<String, dynamic> json) {
    final userData = json['userData'] ?? json;
    return KycStatusModel(
      homeaddress: userData['homeaddress'] as String? ?? '',
      addressState: userData['state'] as String? ?? '',
      city: userData['city'] as String? ?? '',
      streetAddress: userData['address'] as String? ?? '',
      birthDate: userData['birth_date'] as String? ?? '',
      NIN: userData['NIN'] as String? ?? '',
      BVN: userData['BVN'] as String? ?? '',
      idcard_url: userData['idcard'] as String?,
      utilitybillimage_url: userData['utilitybillimage'] as String?,
      passportPhotoVerified_url: userData['passportphotograph'] as String?,
    );
  }

  // Update getters to handle null values
  bool get isAddressVerified => homeaddress?.isNotEmpty == true;
  // bool get isAddressVerified =>
  //     (addressState?.isNotEmpty == true) &&
  //     (city?.isNotEmpty == true) &&
  //     (streetAddress?.isNotEmpty == true);
  // homeaddress

  // bool get isAddressVerified => homeaddress?.isNotEmpty == true;
  bool get isBirthDateVerified => birthDate?.isNotEmpty == true;
  bool get isNINVerified => NIN?.isNotEmpty == true;
  bool get isBVNVerified => BVN?.isNotEmpty == true;
  bool get isIdCardVerified => idcard_url != null;
  bool get isUtilityBillVerified => utilitybillimage_url != null;
  bool get passportPhotoVerified => passportPhotoVerified_url != null;

  bool get isKycComplete =>
      isAddressVerified &&
      isBirthDateVerified &&
      isNINVerified &&
      isBVNVerified &&
      isIdCardVerified &&
      passportPhotoVerified &&
      isUtilityBillVerified;

  // Add getters that return empty string for null values (for UI compatibility)
  String get addressStateOrEmpty => addressState ?? '';
  String get cityOrEmpty => city ?? '';
  String get streetAddressOrEmpty => streetAddress ?? '';
  String get birthDateOrEmpty => birthDate ?? '';
  String get NINOrEmpty => NIN ?? '';
  String get BVNOrEmpty => BVN ?? '';

  @override
  String toString() {
    return 'KYC(Address:$isAddressVerified, BirthDate:$isBirthDateVerified, NIN:$isNINVerified, BVN:$isBVNVerified, ID:$isIdCardVerified, Bill:$isUtilityBillVerified)';
  }
}

// --- AsyncNotifier State ---
@Riverpod(keepAlive: true)
class KycStatusNotifier extends _$KycStatusNotifier {
  // Constants for API endpoints
  static const String fetchKycPath = 'checkdocs';
  static const String updateKycPath = 'updatekycdocs';

  // 1. Initial fetch logic goes into the build method
  @override
  Future<KycStatusModel> build() async {
    // Watch the authenticated Dio client
    final dio = ref.watch(authenticatedDioProvider);

    try {
      final response = await dio.get(fetchKycPath);
      print('KYC response');
      print(response);

      return KycStatusModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // If unauthenticated, return a default state
        return KycStatusModel(
          homeaddress: '',
          addressState: '',
          NIN: '',
          BVN: '',
          birthDate: '',
          city: '',
          streetAddress: '',
          // Note: idcard_url and utilitybillimage_url are nullable, setting them to null or empty string is fine.
        );
      }

      throw Exception(
        e.response?.data['message'] ??
            'Failed to fetch KYC data: Network Error',
      );
    } catch (e) {
      throw Exception('An unexpected error occurred during initial load: $e');
    }
  }

  // 2. Update a single KYC field or combined address fields
  Future<String> updateKycField({
    required String
    fieldKey, // e.g., 'NIN', 'idcard' (Only used for single fields/images)
    String? textValue, // For NIN, BVN, or birth_date
    File? imageFile, // For image fields
    Map<String, String>?
    combinedData, // For combined fields (state, city, address)
  }) async {
    // Set loading state without losing the current data
    state = const AsyncValue<KycStatusModel>.loading().copyWithPrevious(state);

    final dio = ref.read(authenticatedDioProvider);

    try {
      dynamic requestData;

      if (combinedData != null) {
        // Handle combined address data (state, city, address)
        requestData = combinedData;
      } else if (textValue != null) {
        // Handle simple text fields (NIN, BVN, or birth_date)
        requestData = {fieldKey: textValue};
      } else if (imageFile != null) {
        // Handle image uploads
        final fileName = imageFile.path.split('/').last;

        requestData = FormData.fromMap({
          fieldKey: await MultipartFile.fromFile(
            imageFile.path,
            filename: fileName,
          ),
        });
      } else {
        // Safety check
        throw Exception("No data or file provided for update.");
      }

      // 2. Send the PATCH request for partial update
      final response = await dio.patch(updateKycPath, data: requestData);

      // 3. Update local state with the new data from the response
      final updatedData = KycStatusModel.fromJson(response.data);
      state = AsyncValue.data(updatedData);

      // Invalidate related providers to ensure UI updates across the app
      ref.invalidate(verificationStatusNotifierProvider);
      ref.invalidate(usernameProvider);
      // Assuming kycReloadSignalProvider is defined elsewhere and needed
      // ref.read(kycReloadSignalProvider.notifier).state++;

      return response.data['message'] ?? 'KYC field updated successfully!';
    } on DioException catch (e, st) {
      final errorMessage =
          e.response?.data?['message'] ??
          e.response?.data?['detail'] ??
          'Update failed. Please check your input.';

      // Revert state to the previous successful data on error
      state = AsyncValue<KycStatusModel>.error(
        errorMessage,
        st,
      ).copyWithPrevious(state);

      return errorMessage;
    } catch (e, st) {
      state = AsyncValue<KycStatusModel>.error(
        e.toString(),
        st,
      ).copyWithPrevious(state);
      return 'An unexpected error occurred during update: ${e.toString()}';
    }
  }
}
