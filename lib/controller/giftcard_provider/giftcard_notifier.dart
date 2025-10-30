// lib/controller/giftcard_notifier.dart

import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'giftcard_notifier.g.dart';

@Riverpod(keepAlive: true)
class GiftcardNotifier extends _$GiftcardNotifier {
  @override
  Future build() async {
    // Notifier to handle gift card API calls.
    return;
  }

  Future<Map<String, dynamic>> processGiftcardPurchase({
    required String giftcardName,
    required String countryCode,
    required int amount,
    required String pin,
  }) async {
    print(
      'giftcardName: $giftcardName, countryCode: $countryCode, amount: $amount, pin: $pin',
    );
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: {
          "type": "buy",
          "giftcard": giftcardName,
          "country": countryCode,
          "amount": amount,
          "service": "giftcard",
          "pin": pin,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to process gift card purchase.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during purchase.');
    }
  }
}
