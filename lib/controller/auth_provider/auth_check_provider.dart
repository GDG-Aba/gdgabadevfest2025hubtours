import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_check_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthCheckNotifier extends _$AuthCheckNotifier {
  @override
  Future<bool> build() async {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: 'access_token');
    // return true if token exists
    return token != null && token.isNotEmpty;
  }
}
