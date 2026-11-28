import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import '../model/attendance_record_model.dart';
import 'attendance_service.dart';

class AttendanceSyncService {
  final AttendanceService _service;
  final AppDatabase _db;
  static bool _isSyncing = false;
  String? _lastSyncError;

  bool get isSyncing => _isSyncing;
  String? get lastSyncError => _lastSyncError;

  AttendanceSyncService({AttendanceService? service, AppDatabase? db})
    : _service = service ?? AttendanceService(),
      _db = db ?? AppDatabase.instance;

  Future<void> clearQueue() async {
    await _db.clearAllPendingAttendanceSubmissions();
    _lastSyncError = null;
  }

  Future<void> discardSubmission(String id) async {
    await _db.deleteSubmissionById(id);
  }

  /// Syncs all pending offline attendance submissions to the backend API
  Future<int> syncPendingQueue() async {
    if (_isSyncing) return 0;
    _isSyncing = true;

    int syncedCount = 0;

    try {
      // Reset any submissions stuck in SYNCING from a previous crashed sync
      await _db.resetStaleSyncingSubmissions();

      final pendingSubmissions = await _db.getPendingAttendanceSubmissions();
      if (pendingSubmissions.isEmpty) {
        return 0;
      }

      debugPrint(
        "🔄 [AttendanceSync] Starting sync for ${pendingSubmissions.length} offline attendance sessions...",
      );

      for (final submission in pendingSubmissions) {
        try {
          await _db.updateSyncStatus(id: submission.id, status: 'SYNCING');

          // Parse records from stored JSON
          final List<dynamic> decoded = jsonDecode(submission.recordsJson);
          final records = decoded
              .map(
                (e) =>
                    AttendanceRecordModel.fromJson(e as Map<String, dynamic>),
              )
              .where(
                (r) =>
                    r.status != AttendanceStatus.unmarked &&
                    r.studentId.isNotEmpty,
              )
              .toList();

          if (records.isEmpty) {
            debugPrint(
              "⚠️ [AttendanceSync] Submission ${submission.id} has no marked records. Discarding.",
            );
            await _db.updateSyncStatus(id: submission.id, status: 'SYNCED');
            continue;
          }

          // Sanitize sectionId and subjectId to avoid sending invalid identifiers
          String? cleanSectionId = submission.sectionId?.trim();
          if (cleanSectionId != null) {
            final s = cleanSectionId.toLowerCase();
            if (s.isEmpty ||
                s == 'null' ||
                s == 'undefined' ||
                s == 'none' ||
                s == 'all') {
              cleanSectionId = null;
            }
          }

          String? cleanSubjectId = submission.subjectId?.trim();
          if (cleanSubjectId != null) {
            final s = cleanSubjectId.toLowerCase();
            if (s.isEmpty ||
                s == 'null' ||
                s == 'undefined' ||
                s == 'none' ||
                s == 'daily' ||
                s == 'all') {
              cleanSubjectId = null;
            }
          }

          final sessionId = await _service.saveAttendanceRecords(
            classId: submission.classId,
            sectionId: cleanSectionId,
            subjectId: cleanSubjectId,
            date: submission.date,
            type: submission.type,
            records: records,
          );

          // Success: saveAttendanceRecords returned sessionId without throwing
          await _db.updateSyncStatus(id: submission.id, status: 'SYNCED');
          syncedCount++;
          debugPrint(
            "✅ [AttendanceSync] Successfully synced session ${submission.id} (server sessionId: $sessionId) for date ${submission.date}",
          );
        } catch (e) {
          final errorMsg = e.toString().replaceAll('Exception: ', '');
          _lastSyncError = errorMsg;
          final lower = errorMsg.toLowerCase();
          final isAuthError =
              (e is NetworkException && e.statusCode == 401) ||
              lower.contains('unauthorized') ||
              lower.contains('session expired') ||
              lower.contains('401');
          final isPermanentError =
              !isAuthError &&
              (lower.contains('forbidden') ||
                  lower.contains('permission') ||
                  lower.contains('only the class teacher') ||
                  lower.contains('not assigned') ||
                  lower.contains('invalid') ||
                  lower.contains('403') ||
                  lower.contains('400') ||
                  lower.contains('404') ||
                  lower.contains('uuid') ||
                  lower.contains('required') ||
                  lower.contains('not belong'));

          if (isPermanentError) {
            await _db.updateSyncStatus(
              id: submission.id,
              status: 'REJECTED',
              error: errorMsg,
            );
            debugPrint(
              "🛑 [AttendanceSync] Permanent rejection for session ${submission.id}: $errorMsg",
            );
          } else {
            await _db.updateSyncStatus(
              id: submission.id,
              status: 'FAILED',
              error: errorMsg,
            );
            debugPrint(
              "❌ [AttendanceSync] Error syncing session ${submission.id}: $errorMsg",
            );
          }
        }
      }

      // Cleanup successfully synced and rejected submissions
      await _db.deleteSyncedSubmissions();
    } catch (err) {
      _lastSyncError = err.toString().replaceAll('Exception: ', '');
      debugPrint("❌ [AttendanceSync] Sync failed with error: $err");
    } finally {
      _isSyncing = false;
    }

    return syncedCount;
  }
}
