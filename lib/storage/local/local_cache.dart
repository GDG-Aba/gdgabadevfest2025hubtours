// import 'package:raven_livestream/models/user_model.dart';


abstract class LocalCache {


  bool? hasAuthenticated();

  Future<void> saveAuthStatus(bool hasAuthenticated);

  bool? isBiometricsEnabled();

  Future<void> enableBiometrics(bool enable);

  ///Saves `value` to cache using `key`
  Future<void> saveToLocalCache({required String key, required dynamic value});

  ///Retrieves a cached value stored with `key`
  Object? getFromLocalCache(String key);

  ///Removes cached value stored with `key` from cache
  Future<void> removeFromLocalCache(String key);

  ///Clears cache
  Future<void> clearCache();
}
