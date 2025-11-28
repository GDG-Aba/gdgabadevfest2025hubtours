import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cable_provider.g.dart';

// Models
class CableProvider {
  final String id;
  final String provider;
  final String pid;
  final String name;
  final String status;
  final String? discount;

  CableProvider({
    required this.id,
    required this.provider,
    required this.pid,
    required this.name,
    required this.status,
    this.discount,
  });

  factory CableProvider.fromJson(Map<String, dynamic> json) {
    return CableProvider(
      id: json['id'].toString(),
      provider: json['provider'] ?? '',
      pid: json['pid'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? '',
      discount: json['discount'],
    );
  }
}

class CablePlan {
  final String id;
  final String provider;
  final String status;
  final String planId;
  final String cable;
  final String name;
  final String price;

  CablePlan({
    required this.id,
    required this.provider,
    required this.status,
    required this.planId,
    required this.cable,
    required this.name,
    required this.price,
  });

  factory CablePlan.fromJson(Map<String, dynamic> json) {
    return CablePlan(
      id: json['id'].toString(),
      provider: json['provider'] ?? '',
      status: json['status'] ?? '',
      planId: json['planId'] ?? '',
      cable: json['cable'] ?? '',
      name: json['name'] ?? '',
      price: json['price'].toString(),
    );
  }

  String get priceText => "₦${price}";
}

class CustomerVerification {
  final String customer;
  final String cardNumber;

  CustomerVerification({required this.customer, required this.cardNumber});

  factory CustomerVerification.fromJson(Map<String, dynamic> json) {
    return CustomerVerification(
      customer: json['customer'] ?? '',
      cardNumber: json['card-number'] ?? json['card_number'] ?? '',
    );
  }
}

@Riverpod(keepAlive: true)
class CableTvNotifier extends _$CableTvNotifier {
  @override
  Future build() async {
    return;
  }

  // Fetch all available cable providers
  Future<List<CableProvider>> fetchCableProviders() async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.get(
        'https://maxplug.xyz/app/service/get-cable',
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => CableProvider.fromJson(json))
            .where((provider) => provider.status == 'On')
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to fetch cable providers.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred while fetching providers.');
    }
  }

  // Fetch plans for a specific cable provider
  Future<List<CablePlan>> fetchCablePlans(String providerName) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.get(
        'https://maxplug.xyz/app/service/cable/plans/$providerName',
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => CablePlan.fromJson(json))
            .where((plan) => plan.status == 'On')
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to fetch cable plans.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred while fetching plans.');
    }
  }

  // Verify the IUC/Card number
  Future<CustomerVerification> verifyIucNumber(
    String providerName,
    String cardNumber,
  ) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/verify-cable',
        data: {"provider": providerName, "card_number": cardNumber},
      );
      return CustomerVerification.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to verify card number.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred during verification.');
    }
  }

  // Process the cable subscription
  Future<Map<String, dynamic>> processSubscription({
    required String provider,
    required String plan,
    required String cardNumber,
    required String service,
  }) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: {
          "provider": provider,
          "plan": plan,
          "card_number": cardNumber,
          "service": service,
        },
      );

      // Print response for debugging
      print('=== CABLE SUBSCRIPTION RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Data: ${response.data}');
      print('===================================');

      return response.data;
    } on DioException catch (e) {
      print('=== CABLE SUBSCRIPTION ERROR ===');
      print('Status Code: ${e.response?.statusCode}');
      print('Error Data: ${e.response?.data}');
      print('================================');

      throw Exception(
        e.response?.data['message'] ?? 'Failed to process subscription.',
      );
    } catch (e) {
      print('=== UNKNOWN ERROR ===');
      print('Error: $e');
      print('=====================');

      throw Exception('An unknown error occurred during subscription.');
    }
  }
}
