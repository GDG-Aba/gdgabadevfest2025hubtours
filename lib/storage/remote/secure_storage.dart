import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SecureStorageService {
  final FlutterSecureStorage secureStorage;

  SecureStorageService({required this.secureStorage});

  Future<void> write({required String key, required String value}) async {
    await secureStorage.write(key: key, value: value);
  }

  Future<String?> read({required String key}) async {
    return await secureStorage.read(key: key);
  }

  Future<void> delete({required String key}) async {
    await secureStorage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await secureStorage.deleteAll();
  }
}

// Register SecureStorageService as a Provider
final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(secureStorage: const FlutterSecureStorage()),
);
