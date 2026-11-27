import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/homework_model.dart';

class OfflineTeacherHomeworkCreationModel {
  final String tempId;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final String syncStatus; // 'PENDING', 'SYNCING', 'FAILED'
  final String? lastError;

  const OfflineTeacherHomeworkCreationModel({
    required this.tempId,
    required this.payload,
    required this.createdAt,
    this.syncStatus = 'PENDING',
    this.lastError,
  });

  Map<String, dynamic> toJson() => {
    'tempId': tempId,
    'payload': payload,
    'createdAt': createdAt.toIso8601String(),
    'syncStatus': syncStatus,
    'lastError': lastError,
  };

  factory OfflineTeacherHomeworkCreationModel.fromJson(Map<String, dynamic> json) {
    return OfflineTeacherHomeworkCreationModel(
      tempId: (json['tempId'] ?? '').toString(),
      payload: json['payload'] is Map
          ? Map<String, dynamic>.from(json['payload'] as Map)
          : {},
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      syncStatus: (json['syncStatus'] ?? 'PENDING').toString(),
      lastError: json['lastError']?.toString(),
    );
  }
}

class TeacherHomeworkStorageService {
  static const String _cachedTeacherDataKey = 'cached_teacher_homework_data';
  static const String _offlineCreationsQueueKey =
      'cached_teacher_offline_creations_queue';

  final LocalStorage _storage;

  TeacherHomeworkStorageService({LocalStorage? storage})
      : _storage = storage ?? LocalStorage();

  /// Cache teacher assignments and options for offline viewing
  Future<void> cacheTeacherData(TeacherAssignmentsResponseModel data) async {
    try {
      final str = jsonEncode(data.toJson());
      await _storage.saveData(_cachedTeacherDataKey, str);
    } catch (e) {
      debugPrint('⚠️ [TeacherHomeworkStorage] Failed to cache teacher data: $e');
    }
  }

  /// Retrieve cached teacher assignments and creation options
  Future<TeacherAssignmentsResponseModel?> getCachedTeacherData() async {
    try {
      final str = await _storage.getData(_cachedTeacherDataKey);
      if (str is String && str.isNotEmpty) {
        final decoded = jsonDecode(str) as Map<String, dynamic>;
        return TeacherAssignmentsResponseModel.fromJson(decoded);
      }
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to read cached teacher data: $e',
      );
    }
    return null;
  }

  /// Enqueue a homework creation for background sync
  Future<void> enqueueCreation(
    OfflineTeacherHomeworkCreationModel creation,
  ) async {
    try {
      final creations = await getPendingCreations();
      creations.removeWhere((c) => c.tempId == creation.tempId);
      creations.add(creation);

      final str = jsonEncode(creations.map((c) => c.toJson()).toList());
      await _storage.saveData(_offlineCreationsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to enqueue homework creation: $e',
      );
    }
  }

  /// Get ALL offline homework creations (regardless of status)
  Future<List<OfflineTeacherHomeworkCreationModel>> _getAllCreations() async {
    try {
      final str = await _storage.getData(_offlineCreationsQueueKey);
      if (str is String && str.isNotEmpty) {
        final decoded = jsonDecode(str);
        if (decoded is List) {
          return decoded
              .map((item) => OfflineTeacherHomeworkCreationModel.fromJson(
                    item as Map<String, dynamic>,
                  ))
              .toList();
        }
      }
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to read creations: $e',
      );
    }
    return [];
  }

  /// Get only PENDING or FAILED creations (excludes SYNCING to prevent duplicates)
  Future<List<OfflineTeacherHomeworkCreationModel>> getPendingCreations() async {
    final all = await _getAllCreations();
    return all
        .where((c) => c.syncStatus == 'PENDING' || c.syncStatus == 'FAILED')
        .toList();
  }

  /// Atomically mark a creation as SYNCING so concurrent sync attempts skip it
  Future<void> markAsSyncing(String tempId) async {
    try {
      final all = await _getAllCreations();
      final updated = all.map((c) {
        if (c.tempId == tempId) {
          return OfflineTeacherHomeworkCreationModel(
            tempId: c.tempId,
            payload: c.payload,
            createdAt: c.createdAt,
            syncStatus: 'SYNCING',
            lastError: c.lastError,
          );
        }
        return c;
      }).toList();
      final str = jsonEncode(updated.map((c) => c.toJson()).toList());
      await _storage.saveData(_offlineCreationsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to mark as syncing: $e',
      );
    }
  }

  /// Mark a creation as FAILED with error message (for retry)
  Future<void> markAsFailed(String tempId, String error) async {
    try {
      final all = await _getAllCreations();
      final updated = all.map((c) {
        if (c.tempId == tempId) {
          return OfflineTeacherHomeworkCreationModel(
            tempId: c.tempId,
            payload: c.payload,
            createdAt: c.createdAt,
            syncStatus: 'FAILED',
            lastError: error,
          );
        }
        return c;
      }).toList();
      final str = jsonEncode(updated.map((c) => c.toJson()).toList());
      await _storage.saveData(_offlineCreationsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to mark as failed: $e',
      );
    }
  }

  /// Reset items stuck in SYNCING for more than 2 minutes back to PENDING
  Future<void> resetStaleSyncingItems() async {
    try {
      final all = await _getAllCreations();
      final cutoff = DateTime.now().subtract(const Duration(minutes: 2));
      bool changed = false;

      final updated = all.map((c) {
        if (c.syncStatus == 'SYNCING' && c.createdAt.isBefore(cutoff)) {
          changed = true;
          return OfflineTeacherHomeworkCreationModel(
            tempId: c.tempId,
            payload: c.payload,
            createdAt: c.createdAt,
            syncStatus: 'PENDING',
            lastError: 'Reset from stale SYNCING state',
          );
        }
        return c;
      }).toList();

      if (changed) {
        final str = jsonEncode(updated.map((c) => c.toJson()).toList());
        await _storage.saveData(_offlineCreationsQueueKey, str);
        debugPrint('♻️ [TeacherHomeworkStorage] Reset stale SYNCING items back to PENDING');
      }
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to reset stale syncing items: $e',
      );
    }
  }

  /// Remove a creation once successfully synced
  Future<void> removePendingCreation(String tempId) async {
    try {
      final all = await _getAllCreations();
      all.removeWhere((c) => c.tempId == tempId);
      final str = jsonEncode(all.map((c) => c.toJson()).toList());
      await _storage.saveData(_offlineCreationsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [TeacherHomeworkStorage] Failed to remove pending creation: $e',
      );
    }
  }

  /// Get count of pending creations (PENDING + FAILED only)
  Future<int> getPendingCreationsCount() async {
    final list = await getPendingCreations();
    return list.length;
  }
}
