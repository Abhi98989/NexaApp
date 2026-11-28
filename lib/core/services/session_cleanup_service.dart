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

  static Future<void> wipeAll({bool clearOfflineQueue = true}) async {
    AppBootstrapperService.reset();

    // Preserve last_user_id when expiry happens so offline queue is only cleared
    // if a different user signs in afterwards.
    final preservedUserId = !clearOfflineQueue
        ? LocalStorage().getDataSync('last_user_id')?.toString()
        : null;

    // Read & clear saved FCM topics BEFORE LocalStorage.clearAll() wipes SharedPreferences,
    // while keeping the actual Firebase network unsubscriptions non-blocking.
    try {
      await FCMTopicManager.unsubscribeAllTopics(waitForNetwork: false);
    } catch (e) {
      debugPrint('[SessionCleanupService] FCM cleanup error: $e');
    }

    await Future.wait([
      SecureStorageService().clearAll(),
      LocalStorage().clearAll(),
    ]);

    if (preservedUserId != null && preservedUserId.isNotEmpty) {
      await LocalStorage().saveData('last_user_id', preservedUserId);
    }

    try {
      final db = AppDatabase.instance;
      await Future.wait([
        db.clearAssignments(),
        db.clearStudents(),
        if (clearOfflineQueue) db.clearAllPendingAttendanceSubmissions(),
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
