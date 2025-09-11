import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:maxplug/storage/local/local_cache.dart';
import 'package:maxplug/storage/local/local_cache_impl.dart';
import 'package:maxplug/storage/remote/secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';


GetIt locator = GetIt.instance;

Future<void> setUpLocator() async {
  // Get SharedPreferences instance
  final prefs = await SharedPreferences.getInstance();
  locator.registerSingleton<SharedPreferences>(prefs);

  // Register LocalCache with the SharedPreferences instance
  locator.registerSingleton<LocalCache>(
    LocalCacheImpl(sharedPreferences: prefs),
  );

  // Register other services
  final secureStorage = const FlutterSecureStorage();
  locator.registerSingleton<FlutterSecureStorage>(secureStorage);
  locator.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(secureStorage: locator<FlutterSecureStorage>()),
  );
}

// Service accessors
final secureStorageService = locator.get<SecureStorageService>();
final localCache = locator.get<LocalCache>();
