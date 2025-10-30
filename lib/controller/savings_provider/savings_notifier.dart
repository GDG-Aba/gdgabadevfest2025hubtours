import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'savings_notifier.g.dart';

@Riverpod(keepAlive: true)
class SavingsNotifier extends _$SavingsNotifier {
  @override
  Future build() async {
    // Notifier dedicated to savings plan creation and management.
    return;
  }

  Future<Map<String, dynamic>> createSavingsPlan({
    required String savingName,
    required String interestCategory,
    required int amount,
    required String withdrawalDate,
    required String pin,
  }) async {
    print(
      'savingName: $savingName interestCategory: $interestCategory amount: $amount withdrawalDate: $withdrawalDate pin: $pin',
    );
    final dio = ref.read(apiServiceProvider);

    // Define the endpoint URL
    const url = 'https://maxplug.xyz/app/service/save-money';
    final response = await dio.post(
      url,
      data: {
        "saving_name": savingName,
        "interest_category": interestCategory,
        "amount": amount,
        "withdrawal_date": withdrawalDate,
        "pin": pin,
      },
    );
    print('response');
    print(response);

    try {
      final response = await dio.post(
        url,
        data: {
          "saving_name": savingName,
          "interest_category": interestCategory,
          "amount": amount,
          "withdrawal_date": withdrawalDate,
          "pin": pin,
        },
      );

      return response.data;
    } on DioException catch (e) {
      // Extract specific error message from the response if available
      final errorMessage =
          e.response?.data['message'] ?? 'Failed to create savings plan.';
      throw Exception(errorMessage);
    } catch (e) {
      // Catch other potential errors
      throw Exception('An unexpected error occurred: ${e.toString()}');
    }
  }
}
