import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
part 'purchase_notifier.g.dart';
part 'purchase_notifier.freezed.dart';

// Represents the state of a transaction
@freezed
class PurchaseState with _$PurchaseState {
  const factory PurchaseState.initial() = _Initial;
  const factory PurchaseState.loading() = _Loading;
  const factory PurchaseState.success(String message) = _Success;
  const factory PurchaseState.error(String message) = _Error;
}

@Riverpod(keepAlive: true)
class PurchaseNotifier extends _$PurchaseNotifier {
  @override
  PurchaseState build() {
    return const PurchaseState.initial();
  }

  Future<void> processTransaction(Map<String, dynamic> requestBody) async {
    print('processTransaction CALLED');
    state = const PurchaseState.loading();
    final dio = ref.read(apiServiceProvider);
    // print('requestBody');
    // print(requestBody);
    // final response = await dio.post(
    //   'https://maxplug.xyz/app/service/process',
    //   data: requestBody,
    // );
    // print('response');
    // print(response);

    try {
      print('requestBody');
      print(requestBody);
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: requestBody,
      );

      // Assuming a successful response has a 'message' field
      final responseMessage =
          response.data['message'] ?? 'Transaction successful!';
      print('responseMessage');
      print(response.data);
      if (response.data['status'] == 'fail') {
        final errorMessage =
            response.data['message'] ??
            'Transaction failed. Please check your network and try again.';
        state = PurchaseState.error(errorMessage);
      } else {
        state = PurchaseState.success(responseMessage);
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data['message'] ??
          'Transaction failed. Please try again.';
      state = PurchaseState.error(errorMessage);
    } catch (e) {
      state = const PurchaseState.error('An unexpected error occurred.');
    }
  }
}
