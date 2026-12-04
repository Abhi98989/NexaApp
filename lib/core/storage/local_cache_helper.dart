import 'dart:convert';
import 'local_storage_service.dart';

/// Lightweight persistent JSON cache with TTL support built on [LocalStorage].
/// Automatically wiped on logout via [SessionCleanupService.wipeAll].
/// Never use this for secrets, tokens, or sensitive financial data (payroll/fees).
class LocalCacheHelper {
  LocalCacheHelper._();

  static final LocalStorage _storage = LocalStorage();

  /// Reads a cached JSON list and reports whether it is still within [ttl].
  static Future<({List<Map<String, dynamic>>? items, bool isFresh})> readList(
    String key, {
    Duration ttl = const Duration(minutes: 10),
  }) async {
    try {
      final raw = _storage.getDataSync(key) ?? await _storage.getData(key);
      if (raw == null) return (items: null, isFresh: false);

      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! List) return (items: null, isFresh: false);

      final items = decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      final tsRaw =
          _storage.getDataSync('${key}_ts') ??
          await _storage.getData('${key}_ts');
      bool fresh = false;
      if (tsRaw != null) {
        final ms = int.tryParse(tsRaw.toString());
        if (ms != null) {
          fresh =
              DateTime.now().difference(
                DateTime.fromMillisecondsSinceEpoch(ms),
              ) <
              ttl;
        }
      }
      return (items: items, isFresh: fresh);
    } catch (_) {
      return (items: null, isFresh: false);
    }
  }

  /// Writes a JSON list to persistent cache with the current timestamp.
  static Future<void> writeList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      await _storage.saveData(key, jsonEncode(items));
      await _storage.saveData(
        '${key}_ts',
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (_) {}
  }

  /// Reads a cached JSON object map and reports whether it is still within [ttl].
  static Future<({Map<String, dynamic>? data, bool isFresh})> readMap(
    String key, {
    Duration ttl = const Duration(minutes: 15),
  }) async {
    try {
      final raw = _storage.getDataSync(key) ?? await _storage.getData(key);
      if (raw == null) return (data: null, isFresh: false);

      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return (data: null, isFresh: false);

      final tsRaw =
          _storage.getDataSync('${key}_ts') ??
          await _storage.getData('${key}_ts');
      bool fresh = false;
      if (tsRaw != null) {
        final ms = int.tryParse(tsRaw.toString());
        if (ms != null) {
          fresh =
              DateTime.now().difference(
                DateTime.fromMillisecondsSinceEpoch(ms),
              ) <
              ttl;
        }
      }
      return (data: Map<String, dynamic>.from(decoded), isFresh: fresh);
    } catch (_) {
      return (data: null, isFresh: false);
    }
  }

  /// Writes a JSON object map to persistent cache with the current timestamp.
  static Future<void> writeMap(String key, Map<String, dynamic> data) async {
    try {
      await _storage.saveData(key, jsonEncode(data));
      await _storage.saveData(
        '${key}_ts',
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (_) {}
  }
}
