import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:maxplug/controller/airtime_data_provider/network_model.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_provider.g.dart';

@Riverpod(keepAlive: true)
Future<List<NetworkModel>> getNetworks(Ref ref) async {
  print('getNetworks function CALLED');
  final dio = ref.read(apiServiceProvider);
  final url = 'https://maxplug.xyz/app/service/get-networks';
  final response = await dio.get(url);
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_token');

  print('-----------------------');
  print('url');
  print(url);
  print('token');
  print(token);
  print('response');
  print(response);
  print('-----------------------');

  try {
    final response = await dio.get(
      'https://maxplug.xyz/app/service/get-networks',
    );

    final List<dynamic> networkJsonList = response.data;
    final List<NetworkModel> networks =
        networkJsonList.map((json) => NetworkModel.fromJson(json)).toList();

    return networks;
  } on DioException catch (e) {
    throw Exception('Failed to fetch networks: ${e.message}');
  } catch (e) {
    throw Exception('An unknown error occurred while fetching networks.');
  }
}
