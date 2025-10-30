import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/transaction_provider/transaction_history.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
part 'transaction_history_provider.g.dart';

@riverpod
Future<TransactionHistory> transactionHistoryNotifier(Ref ref) async {
  print('TransactionHistory CALLED');
  final dio = ref.read(apiServiceProvider);

  try {
    // Consolidated the API call into a single one inside the try block
    final response = await dio.get(
      'https://maxplug.xyz/app/account/transactions',
    );

    // print('Transaction API Response Data (before parsing):');
    // print(response.data); // This log now shows the exact data used for parsing

    return TransactionHistory.fromJson(response.data);
  } on DioException catch (e) {
    print('DioException caught in transactionHistoryNotifier:');
    // print(e.response);

    // Check if the error response data is a String (like 'not found')
    if (e.response?.data is String && e.response!.data.contains('not found')) {
      // Return an empty model on "not found"
      return TransactionHistory.fromJson({'data': []});
    }

    // Try to extract a meaningful error message from the response data,
    // otherwise use a generic message based on the status code.
    final errorMessage =
        (e.response?.data is Map)
            ? e.response?.data['message'] ??
                'Failed to load transaction history.'
            : 'API call failed with status ${e.response?.statusCode ?? 'Unknown'}.';

    throw Exception(errorMessage);
  } catch (e) {
    print('Unknown Error caught in transactionHistoryNotifier:');
    print(e);

    /// Returning an empty model here will prevent the UI from crashing
    /// due to the JSON parsing error (like the "Null is not a subtype of String" error).
    return TransactionHistory.fromJson({'data': []});
  }
}
