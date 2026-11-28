import 'dart:async';

import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';
import 'fcm_topic_manager.dart';

class SessionCleanupService {
  SessionCleanupService._();

  static VoidCallback? onSessionExpired;
  static Completer<void>? _unauthLock;

  static Future<void> wipeAll() async {
    await SecureStorageService().clearAll();
    await LocalStorage().clearAll();

    try {
      final db = AppDatabase.instance;
      await db.clearAssignments();
      await db.clearStudents();
      await db.clearAllPendingAttendanceSubmissions();
    } catch (e) {
      debugPrint('[SessionCleanupService] DB cleanup error: $e');
    }

    try {
      await FCMTopicManager.unsubscribeAllTopics();
    } catch (e) {
      debugPrint('[SessionCleanupService] FCM cleanup error: $e');
    }
  }

  static Future<void> handleUnauthorizedOnce() async {
    if (_unauthLock != null) {
      return _unauthLock!.future;
    }

    final lock = Completer<void>();
    _unauthLock = lock;
    try {
      await wipeAll();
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
