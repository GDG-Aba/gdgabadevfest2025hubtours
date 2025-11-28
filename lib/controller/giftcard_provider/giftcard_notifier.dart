// lib/controller/giftcard_notifier.dart

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:maxplug/controller/giftcard_provider/giftcard_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'giftcard_notifier.g.dart';

@Riverpod(keepAlive: true)
class GiftcardNotifier extends _$GiftcardNotifier {
  @override
  Future build() async {
    // Notifier to handle gift card API calls.
    return;
  }

  /// Fetch available gift cards from the API
  Future<List<GiftCardModel>> fetchAvailableGiftCards() async {
    final dio = ref.read(apiServiceProvider);

    try {
      final response = await dio.get(
        'https://maxplug.xyz/app/service/giftcards',
        data: {"id": 90},
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => GiftCardModel.fromJson(json))
            .toList();
      }

      throw Exception('Invalid response format');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to fetch gift cards.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred while fetching gift cards.');
    }
  }

  /// Process gift card purchase
  Future<Map<String, dynamic>> processGiftcardPurchase({
    required String giftcardName,
    required String countryCode,
    required int amount,
    required int quantity,
    required String pin,
  }) async {
    print(
      'giftcardName: $giftcardName, countryCode: $countryCode, amount: $amount, quantity: $quantity, pin: $pin',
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
          "quantity": quantity,
          "service": "giftcard",
          "pin": pin,
        },
      );

      print('response');
      print(response);

      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to process gift card purchase.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during purchase.');
    }
  }

  /// Sell gift card
  Future<Map<String, dynamic>> sellGiftcard({
    required String giftcardName,
    required String countryCode,
    required int amount,
    required int quantity,
    required String cards,
    required List<XFile> cardImages,
    required String pin,
  }) async {
    print(
      'Selling giftcard - name: $giftcardName, country: $countryCode, amount: $amount, quantity: $quantity',
    );

    final dio = ref.read(apiServiceProvider);

    try {
      // Create FormData for multipart request
      FormData formData = FormData.fromMap({
        'type': 'sell',
        'giftcard': giftcardName,
        'country': countryCode,
        'amount': amount.toString(),
        'quantity': quantity.toString(),
        'cards': cards,
        'pin': pin,
        'service': 'giftcard',
      });

      // Add card images to form data
      for (int i = 0; i < cardImages.length; i++) {
        formData.files.add(
          MapEntry(
            'card_image',
            await MultipartFile.fromFile(
              cardImages[i].path,
              filename: 'card_image_$i.jpg',
            ),
          ),
        );
      }

      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: formData,
      );

      print('response.data');
      print(response);
      print(response.data);

      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to process gift card sale.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during sale: ${e.toString()}');
    }
  }
}
