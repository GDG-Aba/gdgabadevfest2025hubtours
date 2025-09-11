import 'dart:convert';
import 'package:maxplug/storage/local/local_cache.dart';
import 'package:maxplug/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalCacheImpl implements LocalCache {
  static const _biometricsKey = "biometricsKey";
  static const _hasAuthenticatedKey = "hasAuthenticated";

  late final _log = appLogger(LocalCacheImpl);

  late SharedPreferences _sharedPreferences;

  LocalCacheImpl({required SharedPreferences sharedPreferences}) {
    _sharedPreferences = sharedPreferences;
  }

  @override
  Object? getFromLocalCache(String key) {
    try {
      return _sharedPreferences.get(key);
    } catch (e) {
      _log.i(e);
      return null;
    }
  }

  @override
  Future<void> removeFromLocalCache(String key) async {
    await _sharedPreferences.remove(key);
  }

  @override
  Future<void> saveToLocalCache({required String key, required value}) async {
    _log.i('Data being saved: key: $key, value: $value');

    if (value is String) {
      await _sharedPreferences.setString(key, value);
    }
    if (value is bool) {
      await _sharedPreferences.setBool(key, value);
    }
    if (value is int) {
      await _sharedPreferences.setInt(key, value);
    }
    if (value is double) {
      await _sharedPreferences.setDouble(key, value);
    }
    if (value is List<String>) {
      await _sharedPreferences.setStringList(key, value);
    }
    if (value is Map) {
      await _sharedPreferences.setString(key, json.encode(value));
    }
  }

  @override
  Future<void> saveAuthStatus(bool hasAuthenticated) async {
    saveToLocalCache(key: _hasAuthenticatedKey, value: hasAuthenticated);
  }

  @override
  bool? isBiometricsEnabled() {
    return getFromLocalCache(_biometricsKey) as bool?;
  }

  @override
  bool? hasAuthenticated() {
    return getFromLocalCache(_hasAuthenticatedKey) as bool?;
  }

  @override
  Future<void> enableBiometrics(bool enable) async {
    saveToLocalCache(key: _biometricsKey, value: enable);
  }

  @override
  Future<void> clearCache() async {
    await _sharedPreferences.clear();
  }
}
