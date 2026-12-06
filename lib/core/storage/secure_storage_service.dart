import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  static const String sessionKey = 'nexa_session';
  static const String userKey = 'nexa_user';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );
  final Map<String, String> _memory = {};

  Future<void> init() async {
    try {
      final all = await _secureStorage.readAll().timeout(
        const Duration(seconds: 2),
        onTimeout: () => <String, String>{},
      );
      _memory
        ..clear()
        ..addAll(all);
    } catch (_) {}
  }

  String? read(String key) => _memory[key];

  Future<String?> readAsync(String key) async {
    try {
      final val = await _secureStorage.read(key: key);
      if (val != null) _memory[key] = val;
      return val ?? _memory[key];
    } catch (_) {
      return _memory[key];
    }
  }

  Future<void> write(String key, String value) async {
    _memory[key] = value;
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (_) {}
  }

  Future<void> remove(String key) async {
    _memory.remove(key);
    try {
      await _secureStorage.delete(key: key);
    } catch (_) {}
  }

  Future<void> clearAll() async {
    _memory.clear();
    try {
      await _secureStorage.deleteAll();
    } catch (_) {
      // Fallback: attempt individual deletion of sensitive keys
      for (final k in const [
        'token',
        'nexa_access_token',
        'nexa_refresh_token',
        'nexa_session',
        'saved_cookies',
        'cached_auth_user',
      ]) {
        try {
          await _secureStorage.delete(key: k);
        } catch (_) {}
      }
    }
  }
}
