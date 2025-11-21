import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'airtime_swap_provider.g.dart';

// Model for Network
class Network {
  final String networkId;
  final String network;
  final String charges;

  Network({
    required this.networkId,
    required this.network,
    required this.charges,
  });

  factory Network.fromJson(Map<String, dynamic> json) {
    return Network(
      networkId: json['network_id'],
      network: json['network'],
      charges: json['charges'],
    );
  }
}

// Model for OTP Response
class OtpResponse {
  final bool status;
  final int code;
  final String message;
  final String identifier;

  OtpResponse({
    required this.status,
    required this.code,
    required this.message,
    required this.identifier,
  });

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(
      status: json['status'],
      code: json['code'],
      message: json['data']['message'],
      identifier: json['data']['identifier'],
    );
  }
}

// Model for OTP Verify Response
class OtpVerifyResponse {
  final bool status;
  final int code;
  final String message;
  final String airtimeBalance;
  final String sessionId;
  final String? tariffPlan;
  final String? tariffType;

  OtpVerifyResponse({
    required this.status,
    required this.code,
    required this.message,
    required this.airtimeBalance,
    required this.sessionId,
    this.tariffPlan,
    this.tariffType,
  });

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerifyResponse(
      status: json['status'],
      code: json['code'],
      message: json['data']['message'],
      airtimeBalance: json['data']['airtimeBalance'],
      sessionId: json['data']['sessionId'],
      tariffPlan: json['data']['tariffPlan'],
      tariffType: json['data']['tariffType'],
    );
  }
}

@Riverpod(keepAlive: true)
class AirtimeSwapNotifier extends _$AirtimeSwapNotifier {
  @override
  Future build() async {
    return;
  }

  // Fetch available networks
  Future<List<Network>> fetchNetworks() async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.get(
        'https://maxplug.xyz/app/service/airtime2cash',
      );

      print('Fetch Networks Response: ${response.data}');

      final List<dynamic> data = response.data;
      return data.map((json) => Network.fromJson(json)).toList();
    } on DioException catch (e) {
      print('Fetch Networks Error: ${e.response?.data}');
      throw Exception(
        e.response?.data['message'] ?? 'Failed to fetch networks.',
      );
    } catch (e) {
      print('Fetch Networks Unknown Error: $e');
      throw Exception('An unknown error occurred while fetching networks.');
    }
  }

  // Request OTP
  Future<OtpResponse> requestOtp({
    required String networkId,
    required String senderNumber,
  }) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/airtime2cash/otp',
        data: {"network": networkId, "senderNumber": senderNumber},
      );

      print('Request OTP Response: ${response.data}');

      return OtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      print('Request OTP Error: ${e.response?.data}');
      throw Exception(e.response?.data['message'] ?? 'Failed to request OTP.');
    } catch (e) {
      print('Request OTP Unknown Error: $e');
      throw Exception('An unknown error occurred while requesting OTP.');
    }
  }

  // Verify OTP
  Future<OtpVerifyResponse> verifyOtp({
    required String identifier,
    required String otp,
  }) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/airtime2cash/otp-verify',
        data: {"identifier": identifier, "otp": otp},
      );

      print('Verify OTP Response: ${response.data}');

      return OtpVerifyResponse.fromJson(response.data);
    } on DioException catch (e) {
      print('Verify OTP Error: ${e.response?.data}');
      throw Exception(e.response?.data['message'] ?? 'Failed to verify OTP.');
    } catch (e) {
      print('Verify OTP Unknown Error: $e');
      throw Exception('An unknown error occurred while verifying OTP.');
    }
  }

  // Send airtime swap request
  Future<Map<String, dynamic>> sendAirtimeSwap({
    required String networkId,
    required String amount,
    required String quantity,
    required String pin,
    required String sessionId,
  }) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/airtime2cash/send',
        data: {
          "network": networkId,
          "amount": amount,
          "quantity": quantity,
          "pin": pin,
          "sessionId": sessionId,
        },
      );

      print('Send Airtime Swap Response: ${response.data}');

      return response.data;
    } on DioException catch (e) {
      print('Send Airtime Swap Error: ${e.response?.data}');
      throw Exception(
        e.response?.data['message'] ?? 'Failed to send airtime swap request.',
      );
    } catch (e) {
      print('Send Airtime Swap Unknown Error: $e');
      throw Exception('An unknown error occurred while sending airtime swap.');
    }
  }
}
