import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'electricity_notifier.g.dart';

@Riverpod(keepAlive: true)
class ElectricityNotifier extends _$ElectricityNotifier {
  @override
  Future build() async {
    // This is a placeholder for the notifier.
    return;
  }

  /// Verifies an electricity meter number.
  Future<Map<String, dynamic>> verifyMeter({
    required String providerId,
    required String type,
    required String meterNumber,
  }) async {
    final dio = ref.read(apiServiceProvider);
    print('verifyMeter CALLED');
    print({"provider": providerId, "type": type, "meter": meterNumber});

    final response = await dio.post(
      'https://maxplug.xyz/app/service/verify-electricity',
      data: {"provider": providerId, "type": type, "meter": meterNumber},
    );
    print('response');
    print(response);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/verify-electricity',
        data: {"provider": providerId, "type": type, "meter": meterNumber},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to verify meter number.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during meter verification.');
    }
  }

  /// Processes an electricity purchase.
  Future<Map<String, dynamic>> processPurchase({
    required String providerId,
    required String type,
    required String meterNumber,
    required int amount,
    required String service,
  }) async {
    final dio = ref.read(apiServiceProvider);
    print('processPurchase CALLED');
    final response = await dio.post(
      'https://maxplug.xyz/app/service/process',
      data: {
        "provider": providerId,
        "type": type,
        "amount": amount,
        "service": 'electricity',
        "meter": meterNumber,
      },
    );
    print('response');
    print({
      "provider": providerId,
      "type": type,
      "amount": amount,
      "service": 'electricity',
      "meter": meterNumber,
    });
    print(response);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: {
          "provider": providerId,
          "type": type,
          "meter": meterNumber,
          "amount": amount,
          "service": service,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ??
            'Failed to process electricity purchase.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during purchase.');
    }
  }
}
