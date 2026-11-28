import 'package:flutter/foundation.dart';
import 'homework_service.dart';
import 'teacher_homework_storage_service.dart';

class TeacherHomeworkSyncService {
  final HomeworkService _service;
  final TeacherHomeworkStorageService _storage;
  bool _isSyncing = false;

  TeacherHomeworkSyncService({
    HomeworkService? service,
    TeacherHomeworkStorageService? storage,
  })  : _service = service ?? HomeworkService(),
        _storage = storage ?? TeacherHomeworkStorageService();

  /// Syncs all pending offline homework creations to the backend API.
  /// Returns the count of successfully synced homework creations.
  ///
  /// Prevents duplicate sync by:
  /// 1. Internal _isSyncing guard prevents concurrent executions
  /// 2. Each item is marked SYNCING before API call so parallel reads skip it
  /// 3. Stale SYNCING items (>2min) are auto-reset to PENDING
  Future<int> syncPendingCreations() async {
    if (_isSyncing) {
      debugPrint('⏳ [TeacherHomeworkSync] Already syncing, skipping duplicate call.');
      return 0;
    }
    _isSyncing = true;

    try {
      // Reset any items stuck in SYNCING from a previous crashed sync
      await _storage.resetStaleSyncingItems();

      final pending = await _storage.getPendingCreations();
      if (pending.isEmpty) return 0;

      debugPrint(
        '🔄 [TeacherHomeworkSync] Starting sync for ${pending.length} offline homework creations...',
      );

      int successCount = 0;

      for (final creation in pending) {
        try {
          // Mark as SYNCING first — prevents concurrent sync from picking it up again
          await _storage.markAsSyncing(creation.tempId);

          final payload = Map<String, dynamic>.from(creation.payload);

          // Add idempotencyKey to prevent duplicate records on backend
          payload['idempotencyKey'] = creation.tempId;

          // If attachments contain local files, upload them now that we are online
          if (payload['attachments'] != null && payload['attachments'] is List) {
            final attachments = payload['attachments'] as List;
            final List<Map<String, dynamic>> processedAttachments = [];

            for (final item in attachments) {
              if (item is Map<String, dynamic>) {
                final fileUrl = item['fileUrl'] as String?;
                final path = item['path'] as String?;

                if (fileUrl != null && fileUrl.isNotEmpty) {
                  processedAttachments.add(item);
                } else if (path != null &&
                    path.isNotEmpty &&
                    !path.startsWith('http')) {
                  try {
                    final uploaded = await _service.uploadFile(path);
                    processedAttachments.add(uploaded);
                  } catch (uploadErr) {
                    debugPrint(
                      '⚠️ [TeacherHomeworkSync] Attachment upload failed for $path: $uploadErr',
                    );
                    // Retain item with available properties
                    processedAttachments.add(item);
                  }
                } else {
                  processedAttachments.add(item);
                }
              }
            }
            payload['attachments'] = processedAttachments;
          }

          await _service.createAssignment(payload);

          // Success: remove from queue
          await _storage.removePendingCreation(creation.tempId);
          successCount++;
          debugPrint(
            '✅ [TeacherHomeworkSync] Successfully synced offline homework: ${creation.tempId}',
          );
        } catch (err) {
          final errorMsg = err.toString().replaceAll('Exception: ', '');
          final lower = errorMsg.toLowerCase();
          final isAuthError =
              lower.contains('unauthorized') ||
              lower.contains('401') ||
              lower.contains('session expired');
          if (isAuthError) {
            await _storage.resetStaleSyncingItems();
            debugPrint(
              '🔐 [TeacherHomeworkSync] Auth expired; pausing sync without marking failed.',
            );
            break;
          }
          // Mark as FAILED so it can be retried later (not stuck in SYNCING)
          await _storage.markAsFailed(creation.tempId, errorMsg);
          debugPrint(
            '❌ [TeacherHomeworkSync] Failed to sync offline homework ${creation.tempId}: $errorMsg',
          );
        }
      }

      return successCount;
    } finally {
      _isSyncing = false;
    }
  }
}
