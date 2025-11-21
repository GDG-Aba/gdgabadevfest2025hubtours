import 'package:dio/dio.dart';
import 'package:maxplug/controller/dashboard_provider/dashboard_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bulk_sms_provider.g.dart';

@Riverpod(keepAlive: true)
class BulkSmsNotifier extends _$BulkSmsNotifier {
  @override
  Future build() async {
    // This build method can remain empty as we are not fetching data
    // when the provider is first created.
    return;
  }

  // Method to send bulk SMS
  Future<Map<String, dynamic>> sendBulkSms({
    required String service,
    required String pin,
    required String senderName,
    required String subject,
    required String message,
    required String bulkNumbers,
  }) async {
    final dio = ref.read(apiServiceProvider);
    try {
      final response = await dio.post(
        'https://maxplug.xyz/app/service/process',
        data: {
          "service": service,
          "pin": pin,
          "sendername": senderName,
          "subject": subject,
          "message": message,
          "bulk_numbers": bulkNumbers,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? 'Failed to send bulk SMS.',
      );
    } catch (e) {
      throw Exception('An unknown error occurred while sending SMS.');
    }
  }
}
