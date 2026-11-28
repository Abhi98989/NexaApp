import 'package:flutter/foundation.dart';
import 'student_assignment_service.dart';
import 'student_assignment_storage_service.dart';

class StudentAssignmentSyncService {
  final StudentAssignmentService _service;
  final StudentAssignmentStorageService _storage;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  StudentAssignmentSyncService({
    StudentAssignmentService? service,
    StudentAssignmentStorageService? storage,
  })  : _service = service ?? StudentAssignmentService(),
        _storage = storage ?? StudentAssignmentStorageService();

  /// Syncs all pending offline student submissions to the backend API.
  /// Returns the count of successfully synced submissions.
  Future<int> syncPendingSubmissions() async {
    if (_isSyncing) {
      debugPrint('⏳ [StudentAssignmentSync] Already syncing, skipping duplicate call.');
      return 0;
    }
    _isSyncing = true;

    try {
      // Reset any submissions stuck in SYNCING from a previous crashed sync
      await _storage.resetStaleSyncingItems();

      final pending = await _storage.getPendingSubmissions();
      if (pending.isEmpty) return 0;

      debugPrint(
        '🔄 [StudentAssignmentSync] Starting sync for ${pending.length} offline assignment submissions...',
      );

      int successCount = 0;

      for (final submission in pending) {
        try {
          // Mark as SYNCING first to prevent duplicate sync
          await _storage.markAsSyncing(submission.assignmentId);

          // Upload local attachments if any
          final List<Map<String, dynamic>> processedAttachments = [];
          for (final att in submission.attachments) {
            final fileUrl = att['fileUrl'] as String?;
            final path = att['path'] as String?;
            if (fileUrl != null && fileUrl.isNotEmpty) {
              processedAttachments.add(att);
            } else if (path != null &&
                path.isNotEmpty &&
                !path.startsWith('http')) {
              try {
                final uploaded = await _service.uploadFile(path);
                processedAttachments.add(uploaded);
              } catch (uploadErr) {
                debugPrint(
                  '⚠️ [StudentAssignmentSync] Failed to upload attachment $path: $uploadErr',
                );
                processedAttachments.add(att);
              }
            } else {
              processedAttachments.add(att);
            }
          }

          final success = await _service.submitAssignment(
            submission.assignmentId,
            submissionText: submission.submissionText,
            isFinal: submission.isFinal,
            attachments: processedAttachments,
          );

          if (success) {
            await _storage.removePendingSubmission(submission.assignmentId);
            successCount++;
            debugPrint(
              '✅ [StudentAssignmentSync] Successfully synced submission for assignment: ${submission.assignmentId}',
            );
          } else {
            await _storage.markAsFailed(
              submission.assignmentId,
              'Submission rejected by server',
            );
          }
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
              '🔐 [StudentAssignmentSync] Auth expired; pausing sync without marking failed.',
            );
            break;
          }
          await _storage.markAsFailed(submission.assignmentId, errorMsg);
          debugPrint(
            '❌ [StudentAssignmentSync] Failed to sync submission for ${submission.assignmentId}: $errorMsg',
          );
        }
      }

      return successCount;
    } finally {
      _isSyncing = false;
    }
  }
}
