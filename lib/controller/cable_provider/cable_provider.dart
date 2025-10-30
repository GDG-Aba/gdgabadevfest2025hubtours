import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart'; // assuming this is where your apiServiceProvider is
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cable_provider.g.dart';

@Riverpod(keepAlive: true)
class CableTvNotifier extends _$CableTvNotifier {
  @override
  Future build() async {
    // This build method can remain empty as we are not fetching data
    // when the provider is first created. The methods below will handle
    // the specific API calls.
    return;
  }

  // Method to verify the IUC number
  Future<Map<String, dynamic>> verifyIucNumber(
    String providerName,
    String cardNumber,
  ) async {
    // print('verifyIucNumber CALLED');
    // print('providerName: $providerName, cardNumber: $cardNumber');
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/verify-cable',
        data: {"provider": providerName, "card_number": cardNumber},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to verify IUC number.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during verification.');
    }
  }

  // Method to process the cable subscription
  Future<Map<String, dynamic>> processSubscription({
    required String provider,
    required String plan,
    required String cardNumber,
    required String service,
  }) async {
    // print('processSubscription CALLED');
    // print(
    //   'provider: $provider, plan: $plan, service: $service, cardNumber: $cardNumber',
    // );
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process', // Use the full URL
        data: {
          "provider": provider,
          "plan": plan,
          "card_number": cardNumber,
          "service": service,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to process subscription.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during subscription.');
    }
  }
}
