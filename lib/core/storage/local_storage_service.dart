import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static final LocalStorage _instance = LocalStorage._internal();
  factory LocalStorage() => _instance;
  LocalStorage._internal();

  static SharedPreferences? _prefs;
  static final Map<String, dynamic> _memoryCache = {};

  /// Initialize during app startup (e.g. in main()) for zero-latency storage access
  static Future<void> init() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final keys = _prefs!.getKeys();
      for (final key in keys) {
        _memoryCache[key] = _prefs!.get(key);
      }
    } catch (_) {}
  }

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Synchronous retrieval for instant reads with zero async delay
  dynamic getDataSync(String key) {
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key];
    }
    if (_prefs != null) {
      final val = _prefs!.get(key);
      if (val != null) _memoryCache[key] = val;
      return val;
    }
    return null;
  }

  Future<dynamic> getData(String key) async {
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key];
    }
    try {
      final p = await prefs;
      final val = p.get(key);
      if (val != null) _memoryCache[key] = val;
      return val;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveData(String key, dynamic value) async {
    _memoryCache[key] = value;
    try {
      final p = await prefs;
      if (value is String) {
        await p.setString(key, value);
      } else if (value is bool) {
        await p.setBool(key, value);
      } else if (value is int) {
        await p.setInt(key, value);
      } else if (value is double) {
        await p.setDouble(key, value);
      } else if (value is List<String>) {
        await p.setStringList(key, value);
      } else if (value == null) {
        _memoryCache.remove(key);
        await p.remove(key);
      } else {
        await p.setString(key, value.toString());
      }
    } catch (_) {}
  }

  Future<void> removeData(String key) async {
    _memoryCache.remove(key);
    try {
      final p = await prefs;
      await p.remove(key);
    } catch (_) {}
  }

  Future<void> clearAll() async {
    final preservedKeys = _memoryCache.entries
        .where((e) =>
            e.key == 'has_seen_onboarding' ||
            e.key.startsWith('study_planner_'))
        .toList();
    _memoryCache.clear();
    for (final entry in preservedKeys) {
      _memoryCache[entry.key] = entry.value;
    }
    try {
      final p = await prefs;
      final keysToRemove = p.getKeys().where((k) =>
          k != 'has_seen_onboarding' && !k.startsWith('study_planner_'));
      for (final key in keysToRemove) {
        await p.remove(key);
      }
    } catch (_) {}
  }
}

typedef LocalStorageService = LocalStorage;
