import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../database/app_database.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';
import 'app_bootstrapper_service.dart';
import 'fcm_service.dart';
import 'fcm_topic_manager.dart';

class SessionCleanupService {
  SessionCleanupService._();

  static VoidCallback? onSessionExpired;
  static Completer<void>? _unauthLock;
  static final ValueNotifier<int> sessionEpoch = ValueNotifier<int>(0);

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

    // Unregister device token from backend & unsubscribe topics BEFORE clearing tokens
    try {
      await FCMService.unregisterTokenFromBackend();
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

    // Security: clear disk & RAM image caches on logout so shared devices never leak
    // previous user's private avatars, chat attachments, or documents.
    try {
      if (!Platform.environment.containsKey('FLUTTER_TEST')) {
        await CachedNetworkImageProvider.defaultCacheManager.emptyCache();
      }
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (e) {
      debugPrint('[SessionCleanupService] Image cache cleanup error: $e');
    }

    // Increment session epoch so MultiProvider disposes & recreates all providers cleanly
    sessionEpoch.value++;
  }

  static bool _hasActiveSession() {
    final secure = SecureStorageService();
    for (final key in const [
      'nexa_refresh_token',
      'token',
      'nexa_session',
      'saved_cookies',
    ]) {
      final val = secure.read(key);
      if (val != null && val.trim().isNotEmpty) return true;
    }
    return false;
  }

  static Future<void> handleUnauthorizedOnce() async {
    if (_unauthLock != null) {
      return _unauthLock!.future;
    }

    final lock = Completer<void>();
    _unauthLock = lock;
    try {
      // Never show "session expired" if the user was never logged in (e.g. Onboarding / fresh install)
      if (!_hasActiveSession()) {
        lock.complete();
        return;
      }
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
