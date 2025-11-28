import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';

// --- Models ---

class CardCreationResponse {
  final String status;
  final String message;
  final Map<String, dynamic>? data;
  final VirtualCardModel? card;

  CardCreationResponse({
    required this.status,
    required this.message,
    this.data,
    this.card,
  });

  factory CardCreationResponse.fromJson(Map<String, dynamic> json) {
    VirtualCardModel? cardModel;

    // Try to parse card data if it exists
    if (json['data'] != null) {
      try {
        cardModel = VirtualCardModel.fromJson(json['data']);
      } catch (e) {
        print('Error parsing card data: $e');
      }
    }

    return CardCreationResponse(
      status: json['status']?.toString() ?? 'error',
      message: json['message'] ?? 'Unknown response',
      data: json['data'],
      card: cardModel,
    );
  }

  bool get isSuccess => status == 'success' || status == '200';
}

class VirtualCardModel {
  final String? id;
  final String? cardNumber;
  final String? cardID;
  final String? lastFour;
  final String? brand;
  final String? expiry;
  final String? ccv;
  final String? currency;
  final String? balance;
  final String? holderName;
  final String? transId;

  VirtualCardModel({
    this.id,
    this.cardNumber,
    this.cardID,
    this.lastFour,
    this.brand,
    this.expiry,
    this.ccv,
    this.currency,
    this.balance,
    this.holderName,
    this.transId,
  });

  factory VirtualCardModel.fromJson(Map<String, dynamic> json) {
    return VirtualCardModel(
      id: json['id']?.toString(),
      cardNumber: json['card_number']?.toString(),
      cardID: json['card_id']?.toString(),
      lastFour: json['last_four']?.toString(),
      brand: json['brand']?.toString(),
      expiry: json['expiry']?.toString(),
      ccv: json['ccv']?.toString(),
      currency: json['currency']?.toString(),
      balance: json['balance']?.toString(),
      transId: json['trans_id']?.toString(),
      holderName: json['holder_name']?.toString() ?? "Card Holder",
    );
  }
}

// --- State ---

class CardCreationState {
  final bool isCreatingCard;
  final String? error;

  CardCreationState({this.isCreatingCard = false, this.error});

  CardCreationState copyWith({bool? isCreatingCard, String? error}) {
    return CardCreationState(
      isCreatingCard: isCreatingCard ?? this.isCreatingCard,
      error: error,
    );
  }
}

// --- Provider ---

final cardCreationProvider =
    StateNotifierProvider<CardCreationNotifier, CardCreationState>((ref) {
      return CardCreationNotifier(ref);
    });

// --- Notifier ---

class CardCreationNotifier extends StateNotifier<CardCreationState> {
  final Ref ref;

  CardCreationNotifier(this.ref) : super(CardCreationState());

  // Validate file types
  bool isValidIdCard(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png'].contains(extension);
  }

  bool isValidUtilityBill(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    return extension == 'pdf';
  }

  // Create virtual card with manual document uploads
  Future<CardCreationResponse> createVirtualCard({
    required String cardType,
    required double amount,
    required String idCardPath,
    required String utilityBillPath,
  }) async {
    print('\n=== CREATE VIRTUAL CARD ===');
    print('Card Type: $cardType');
    print('Amount: $amount');
    print('ID Card Path: $idCardPath');
    print('Utility Bill Path: $utilityBillPath');

    // Validate file types
    if (!isValidIdCard(idCardPath)) {
      state = state.copyWith(isCreatingCard: false);
      return CardCreationResponse(
        status: 'error',
        message: 'ID Card must be an image file (JPG, JPEG, or PNG)',
      );
    }

    if (!isValidUtilityBill(utilityBillPath)) {
      state = state.copyWith(isCreatingCard: false);
      return CardCreationResponse(
        status: 'error',
        message: 'Utility Bill must be a PDF file',
      );
    }

    // Verify files exist
    final idCardFile = File(idCardPath);
    final utilityBillFile = File(utilityBillPath);

    if (!await idCardFile.exists()) {
      return CardCreationResponse(
        status: 'error',
        message: 'ID Card file not found',
      );
    }

    if (!await utilityBillFile.exists()) {
      return CardCreationResponse(
        status: 'error',
        message: 'Utility Bill file not found',
      );
    }

    state = state.copyWith(isCreatingCard: true, error: null);

    try {
      const url = 'https://maxplug.xyz/app/service/virtual-cards';

      // Create form data with files
      final formData = FormData.fromMap({
        'card_type': cardType,
        'amount': amount,
        'id_card': await MultipartFile.fromFile(
          idCardPath,
          filename: idCardPath.split('/').last,
        ),
        'utility_bill': await MultipartFile.fromFile(
          utilityBillPath,
          filename: utilityBillPath.split('/').last,
        ),
      });

      final dio = ref.read(apiServiceProvider);

      print('\n=== REQUEST DETAILS ===');
      print('URL: $url');
      print('Fields:');
      for (var field in formData.fields) {
        print('  - ${field.key}: ${field.value}');
      }
      print('Files:');
      for (var file in formData.files) {
        print('  - ${file.key}: ${file.value.filename}');
      }
      print('=======================\n');

      final response = await dio.post(
        url,
        data: formData,
        options: Options(headers: {"Content-Type": "multipart/form-data"}),
      );

      print('\n=== RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Data:');
      print(response.data);
      print('================\n');

      state = state.copyWith(isCreatingCard: false);

      final cardResponse = CardCreationResponse.fromJson(response.data);
      return cardResponse;
    } on DioException catch (e) {
      state = state.copyWith(isCreatingCard: false);

      print('\n=== ERROR ===');
      print('Status Code: ${e.response?.statusCode}');
      print('Error Response: ${e.response?.data}');
      print('Error Message: ${e.message}');
      print('=============\n');

      final errorMsg =
          e.response?.data?['message'] ?? e.message ?? 'Card creation failed';

      return CardCreationResponse(status: 'error', message: errorMsg);
    } catch (e) {
      state = state.copyWith(isCreatingCard: false);

      print('\n=== UNEXPECTED ERROR ===');
      print('Error: $e');
      print('========================\n');

      return CardCreationResponse(
        status: 'error',
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  void resetState() {
    state = CardCreationState();
  }
}
