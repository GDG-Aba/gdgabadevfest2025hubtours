import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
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

    debugPrint('🔍 Verifying meter...');
    debugPrint(
      'Data: ${{"provider": providerId, "type": type, "meter": meterNumber}}',
    );

    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/verify-electricity',
        data: {"provider": providerId, "type": type, "meter": meterNumber},
      );

      debugPrint('✅ Verify Response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      print('e.message');
      print(e);
      debugPrint('❌ Verify Error: ${e.response?.statusCode}');
      debugPrint('❌ Error Data: ${e.response?.data}');

      // Don't throw - let the UI handle DioException properly
      // This prevents the interceptor from catching it
      rethrow;
    } catch (e) {
      debugPrint('❌ Unknown Verify Error: $e');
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

    final requestData = {
      "provider": providerId,
      "type": type,
      "meter": meterNumber,
      "amount": amount,
      "service": service,
    };

    debugPrint('💳 Processing purchase...');
    debugPrint('Data: $requestData');

    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: requestData,
      );

      debugPrint('✅ Purchase Response: ${response.data}');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      debugPrint('❌ Purchase Error: ${e.response?.statusCode}');
      debugPrint('❌ Error Data: ${e.response?.data}');

      // Don't throw - let the UI handle DioException properly
      rethrow;
    } catch (e) {
      debugPrint('❌ Unknown Purchase Error: $e');
      throw Exception('An unknown error occurred during purchase.');
    }
  }
}
