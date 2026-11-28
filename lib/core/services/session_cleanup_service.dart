import 'dart:async';

import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';
import 'app_bootstrapper_service.dart';
import 'fcm_topic_manager.dart';

class SessionCleanupService {
  SessionCleanupService._();

  static VoidCallback? onSessionExpired;
  static Completer<void>? _unauthLock;

  static const List<String> _preservedQueueKeysOnExpiry = [
    'last_user_id',
    'cached_teacher_offline_creations_queue',
    'cached_student_offline_submissions_queue',
  ];

  static Future<void> wipeAll({
    bool clearOfflineQueue = true,
    AppDatabase? db,
  }) async {
    AppBootstrapperService.reset();

    // Preserve user ID and offline queues when expiry happens so unsynced work is not lost
    final local = LocalStorage();
    final preserved = <String, dynamic>{};
    if (!clearOfflineQueue) {
      for (final key in _preservedQueueKeysOnExpiry) {
        final val = local.getDataSync(key) ?? await local.getData(key);
        if (val != null) {
          preserved[key] = val;
        }
      }
    }

    // Read & clear saved FCM topics BEFORE LocalStorage.clearAll() wipes SharedPreferences,
    // while keeping the actual Firebase network unsubscriptions non-blocking.
    try {
      await FCMTopicManager.unsubscribeAllTopics(waitForNetwork: false);
    } catch (e) {
      debugPrint('[SessionCleanupService] FCM cleanup error: $e');
    }

    await Future.wait([SecureStorageService().clearAll(), local.clearAll()]);

    for (final entry in preserved.entries) {
      await local.saveData(entry.key, entry.value);
    }

    try {
      final targetDb = db ?? AppDatabase.instance;
      await Future.wait([
        targetDb.clearAssignments(),
        targetDb.clearStudents(),
        if (clearOfflineQueue) targetDb.clearAllPendingAttendanceSubmissions(),
      ]);
    } catch (e) {
      debugPrint('[SessionCleanupService] DB cleanup error: $e');
    }
  }

  static Future<void> handleUnauthorizedOnce() async {
    if (_unauthLock != null) {
      return _unauthLock!.future;
    }

    final lock = Completer<void>();
    _unauthLock = lock;
    try {
      await wipeAll(clearOfflineQueue: false);
      onSessionExpired?.call();
      lock.complete();
    } catch (e, st) {
      lock.completeError(e, st);
      rethrow;
    } finally {
      _unauthLock = null;
    }
  }
}
