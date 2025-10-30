// lib/controller/user_provider.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_provider.g.dart';

final _storage = const FlutterSecureStorage();

@Riverpod(keepAlive: true)
Future<String?> username(UsernameRef ref) async {
  print("_storage.read(key: 'username')");
  print(_storage.read(key: 'username'));
  return await _storage.read(key: 'username');
}
