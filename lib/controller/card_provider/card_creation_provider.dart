import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:path_provider/path_provider.dart';

// --- Models ---

class KycDocuments {
  final String? idCard;
  final String? utilityBill;
  final String? passportPhotograph;
  final String? homeAddress;
  final String? nin;
  final String? bvn;
  final String? birthDate;

  KycDocuments({
    this.idCard,
    this.utilityBill,
    this.passportPhotograph,
    this.homeAddress,
    this.nin,
    this.bvn,
    this.birthDate,
  });

  bool get hasRequiredDocuments =>
      idCard != null &&
      idCard!.isNotEmpty &&
      utilityBill != null &&
      utilityBill!.isNotEmpty;

  factory KycDocuments.fromJson(Map<String, dynamic> json) {
    return KycDocuments(
      idCard: json['idcard'],
      utilityBill: json['utilitybillimage'],
      passportPhotograph: json['passportphotograph'],
      homeAddress: json['homeaddress'],
      nin: json['NIN'],
      bvn: json['BVN'],
      birthDate: json['birth_date'],
    );
  }
}

class CardCreationResponse {
  final String status;
  final String message;
  final Map<String, dynamic>? data;

  CardCreationResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory CardCreationResponse.fromJson(Map<String, dynamic> json) {
    return CardCreationResponse(
      status: json['status']?.toString() ?? 'error',
      message: json['message'] ?? 'Unknown response',
      data: json['data'],
    );
  }

  bool get isSuccess => status == 'success' || status == '200';
}

// --- State ---

class CardCreationState {
  final KycDocuments? kycDocuments;
  final bool isLoadingDocuments;
  final String? documentError;
  final bool isCreatingCard;

  CardCreationState({
    this.kycDocuments,
    this.isLoadingDocuments = false,
    this.documentError,
    this.isCreatingCard = false,
  });

  CardCreationState copyWith({
    KycDocuments? kycDocuments,
    bool? isLoadingDocuments,
    String? documentError,
    bool? isCreatingCard,
  }) {
    return CardCreationState(
      kycDocuments: kycDocuments ?? this.kycDocuments,
      isLoadingDocuments: isLoadingDocuments ?? this.isLoadingDocuments,
      documentError: documentError,
      isCreatingCard: isCreatingCard ?? this.isCreatingCard,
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

  // Helper: convert image URL to File
  Future<File> _urlToFile(String imageUrl) async {
    Dio dio = Dio();
    final dir = await getTemporaryDirectory();
    // Use part of the URL as the filename for the temporary file
    final fileName = imageUrl.split('/').last;
    final filePath = '${dir.path}/$fileName';

    // Ensure the URL is not empty before downloading
    if (imageUrl.isEmpty) {
      throw Exception("Image URL is empty, cannot download.");
    }

    try {
      await dio.download(imageUrl, filePath);
      return File(filePath);
    } catch (e) {
      print('Error downloading file from URL $imageUrl: $e');
      // Return a dummy file path or throw, depending on error tolerance
      throw Exception("Failed to download file: $e");
    }
  }

  // Fetch KYC documents from the backend
  Future<void> fetchKycDocuments() async {
    final dio = ref.watch(authenticatedDioProvider);
    print('fetchKycDocuments CALLED');

    state = state.copyWith(isLoadingDocuments: true, documentError: null);

    try {
      const url = 'https://maxplug.sharpshopper.ng/checkdocs';

      final response = await dio.get(url);
      print('KYC Documents Response:');
      print(response.data);

      final jsonResponse = response.data as Map<String, dynamic>?;

      if (response.statusCode == 200 && jsonResponse != null) {
        final userData = jsonResponse['userData'] as Map<String, dynamic>?;

        if (userData != null) {
          final kycDocs = KycDocuments.fromJson(userData);

          state = state.copyWith(
            isLoadingDocuments: false,
            kycDocuments: kycDocs,
            documentError: null,
          );
        } else {
          state = state.copyWith(
            isLoadingDocuments: false,
            documentError: 'No KYC data found',
          );
        }
      } else {
        state = state.copyWith(
          isLoadingDocuments: false,
          documentError:
              jsonResponse?['message'] ?? 'Failed to fetch KYC documents',
        );
      }
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to fetch documents';
      print('KYC Fetch Error: $errorMsg');

      state = state.copyWith(
        isLoadingDocuments: false,
        documentError: errorMsg,
      );
    } catch (e) {
      print('Unexpected KYC Fetch Error: $e');

      state = state.copyWith(
        isLoadingDocuments: false,
        documentError: 'An unexpected error occurred',
      );
    }
  }

  // Create virtual card with documents
  Future<CardCreationResponse> createVirtualCard({
    required String cardType,
    required double amount,
    String? localIdCardPath,
    String? localUtilityBillPath,
  }) async {
    print('createVirtualCard CALLED');
    print('Card Type: $cardType, Amount: $amount');

    state = state.copyWith(isCreatingCard: true);

    try {
      const url = 'https://maxplug.xyz/app/service/virtual-cards';

      // Use a map to build data, allowing us to use FormData.fromMap for consistency
      final Map<String, dynamic> dataMap = {};
      dataMap['card_type'] = cardType;
      dataMap['amount'] = amount.toString(); // Still sending as string

      // Use KYC documents if available, otherwise use local files
      if (state.kycDocuments?.hasRequiredDocuments == true) {
        // 1. Convert URLs to files
        print(
          'Using existing KYC documents from server (converting URLs to Files)',
        );

        final idCardFile = await _urlToFile(state.kycDocuments!.idCard!);
        final utilityBillFile = await _urlToFile(
          state.kycDocuments!.utilityBill!,
        );

        // 2. Add files to the map using MultipartFile.fromFile
        dataMap['id_card'] = await MultipartFile.fromFile(
          idCardFile.path,
          filename: 'id_card_${idCardFile.path.split('/').last}',
        );
        dataMap['utility_bill'] = await MultipartFile.fromFile(
          utilityBillFile.path,
          filename: 'utility_bill_${utilityBillFile.path.split('/').last}',
        );
      } else if (localIdCardPath != null && localUtilityBillPath != null) {
        // If uploading new documents
        print('Uploading new documents from local paths');

        dataMap['id_card'] = await MultipartFile.fromFile(localIdCardPath);
        dataMap['utility_bill'] = await MultipartFile.fromFile(
          localUtilityBillPath,
        );
      } else {
        state = state.copyWith(isCreatingCard: false);
        return CardCreationResponse(
          status: 'error',
          message: 'Missing required documents',
        );
      }

      // Final step: create FormData from the map
      final formData = FormData.fromMap(dataMap);

      final maxplugdio = ref.read(apiServiceProvider);

      // --- LOGGING START ---
      print('\n======================================');
      print('  Virtual Card Request Body (FormData) ');
      print('======================================');

      // Log Field entries (regular text data)
      print('>> Fields:');
      for (var field in formData.fields) {
        print('    - ${field.key}: ${field.value}');
      }

      // Log File entries (Multipart files)
      print('>> Files:');
      for (var file in formData.files) {
        print(
          '    - ${file.key}: ${file.value.filename ?? 'File upload (No filename specified)'}, Length: ${file.value.length}',
        );
      }
      print('======================================\n');
      // --- LOGGING END ---

      // ✅ FIX: Explicitly set Content-Type for the POST request
      final response = await maxplugdio.post(
        url,
        data: formData, // Data is FormData (multipart)
        options: Options(
          headers: {
            // This header is crucial for the Laravel backend to correctly parse the request as file upload
            "Content-Type": "multipart/form-data",
          },
        ),
      );

      print('Card Creation Response:');
      print(response);
      print(response.data);

      state = state.copyWith(isCreatingCard: false);

      final cardResponse = CardCreationResponse.fromJson(response.data);
      return cardResponse;
    } on DioException catch (e) {
      state = state.copyWith(isCreatingCard: false);

      final errorMsg =
          e.response?.data?['message'] ?? e.message ?? 'Card creation failed';
      print('Card Creation Error: $errorMsg');

      return CardCreationResponse(status: 'error', message: errorMsg);
    } catch (e) {
      state = state.copyWith(isCreatingCard: false);

      print('Unexpected Card Creation Error: $e');

      return CardCreationResponse(
        status: 'error',
        message: 'An unexpected error occurred during card creation',
      );
    }
  }

  void resetState() {
    state = CardCreationState();
  }
}
