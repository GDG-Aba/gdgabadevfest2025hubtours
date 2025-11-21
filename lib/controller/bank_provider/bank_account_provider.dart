import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:maxplug/controller/bank_provider/bankmodel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
// Note: Assuming your BankAccountData model is located here:
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart'; // Import the provider for the Dio client

part 'bank_account_provider.g.dart';

/// Manages the state and logic for the user's bank account details by
/// interacting with the Django backend API.
@Riverpod(keepAlive: true)
class BankAccountNotifier extends _$BankAccountNotifier {
  // Base URL for the bank account details endpoint
  static const String _apiUrl =
      'https://maxplug.sharpshopper.ng/updatebankaccount';

  @override
  Future<BankAccountData> build() async {
    // 1. Get the authenticated Dio client
    final dio = ref.watch(authenticatedDioProvider);

    try {
      // 2. Make the GET request to fetch existing bank details
      final response = await dio.get(_apiUrl);
      final data = response.data;

      // 3. Handle the Django response structure
      if (data['status'] == 200) {
        final accountData = data['userAccountData'];

        // A. Check for explicit "not saved" message or missing data
        if (data['error'] == 'No bank account details saved.' ||
            accountData == null) {
          // If no details are saved, return an empty model instance
          return BankAccountData.empty();
        }

        // B. If data is present, parse it using logical keys (assuming backend consistency)
        return BankAccountData(
          accountName:
              accountData['accountName'] ??
              accountData['name'], // Fallback for name key
          bankName:
              accountData['bankName'] ??
              accountData['bank'], // Use logical keys
          accountNumber:
              accountData['accountNumber'] ?? accountData['account_number'],
          // Note: Add any other fields from the response here, e.g., 'balance'
        );
      } else {
        // Handle unexpected success status codes with an error message
        throw Exception(
          'Failed to fetch bank details with status: ${data['status']}',
        );
      }
    } on DioException catch (e) {
      // Dio network or API errors
      final errorMessage = e.response?.data?['error'] ?? e.message;
      throw Exception(
        'Could not connect or authenticate to fetch bank details. Error: $errorMessage',
      );
    } catch (e) {
      // General parsing or unexpected errors
      throw Exception('An unexpected error occurred during bank fetch: $e');
    }
  }

  //
  // Add this method to your BankAccountNotifier class

  Future<Map<String, dynamic>?> getExistingAccountDetails() async {
    try {
      final dio = ref.watch(authenticatedDioProvider);

      final response = await dio.get(_apiUrl);

      if (response.statusCode == 200) {
        final data = response.data['userAccountData'];
        // Adjust these keys based on your actual API response structure
        return {
          'accountName': data['accountName'] ?? data['name'],
          'bankName': data['bankName'] ?? data['email'],
          'accountNumber': data['accountNumber'] ?? data['phone'],
        };
      } else if (response.statusCode == 404) {
        // No existing account details found
        return null;
      } else {
        throw Exception('Failed to load account details');
      }
    } catch (e) {
      print('Error fetching existing account details: $e');
      return null;
    }
  }

  /// Updates the bank account details via a POST request to the API.
  Future<String> updateDetails({
    required String accountName,
    required String bankName,
    required String accountNumber,
  }) async {
    print('updateDetails CALLED');
    print(accountName);
    print(bankName);
    print(accountNumber);
    final dio = ref.read(authenticatedDioProvider);

    final payload = {
      'accountName': accountName,
      'bankName': bankName,
      'accountNumber': accountNumber,
    };
    final response = await dio.post(_apiUrl, data: payload);
    print('response');
    print(response);

    try {
      // 1. Make the POST request
      final response = await dio.post(_apiUrl, data: payload);
      print('response');
      print(response);
      final data = response.data;

      // 2. Check the response status
      if (data['status'] == 200) {
        final userData = data['userData'];

        // 3. Update the Riverpod state immutably with the confirmed data from the server
        state = AsyncValue.data(
          BankAccountData(
            accountName: userData['accountName'],
            bankName: userData['bankName'],
            accountNumber: userData['accountNumber'],
            // Preserve the existing balance if the API didn't return a new one
            balance: state.value?.balance ?? 0.0,
          ),
        );

        return data['message'] ??
            'Bank details updated successfully and synchronized.';
      } else {
        // Handle API-side validation errors or general failure messages
        final errorMsg =
            data['message'] ?? data['error'] ?? 'Unknown API error.';
        throw Exception(errorMsg);
      }
    } on DioException catch (e) {
      final errors = e.response?.data?['errors'];
      String errorMessage = 'Failed to update bank details.';

      if (errors is Map) {
        // Extract the first validation error message from the serializer errors
        errorMessage = errors.values.expand((list) => list).first.toString();
      } else {
        errorMessage = e.response?.data?['error'] ?? e.message;
      }

      throw Exception(errorMessage);
    }
  }
}
