import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/student_assignment_model.dart';

class OfflineStudentSubmissionModel {
  final String assignmentId;
  final String submissionText;
  final bool isFinal;
  final List<Map<String, dynamic>> attachments;
  final DateTime submittedAt;
  final String syncStatus; // 'PENDING', 'SYNCING', 'FAILED'
  final String? lastError;

  const OfflineStudentSubmissionModel({
    required this.assignmentId,
    required this.submissionText,
    this.isFinal = true,
    this.attachments = const [],
    required this.submittedAt,
    this.syncStatus = 'PENDING',
    this.lastError,
  });

  Map<String, dynamic> toJson() => {
    'assignmentId': assignmentId,
    'submissionText': submissionText,
    'isFinal': isFinal,
    'attachments': attachments,
    'submittedAt': submittedAt.toIso8601String(),
    'syncStatus': syncStatus,
    'lastError': lastError,
  };

  factory OfflineStudentSubmissionModel.fromJson(Map<String, dynamic> json) {
    return OfflineStudentSubmissionModel(
      assignmentId: (json['assignmentId'] ?? '').toString(),
      submissionText: (json['submissionText'] ?? '').toString(),
      isFinal: json['isFinal'] == true,
      attachments: json['attachments'] is List
          ? (json['attachments'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList()
          : const [],
      submittedAt: DateTime.tryParse(json['submittedAt']?.toString() ?? '') ??
          DateTime.now(),
      syncStatus: (json['syncStatus'] ?? 'PENDING').toString(),
      lastError: json['lastError']?.toString(),
    );
  }
}

class StudentAssignmentStorageService {
  static const String _cachedAssignmentsKey = 'cached_student_assignments_list';
  static const String _offlineSubmissionsQueueKey =
      'cached_student_offline_submissions_queue';

  final LocalStorage _storage;

  StudentAssignmentStorageService({LocalStorage? storage})
      : _storage = storage ?? LocalStorage();

  /// Cache list of student assignments for offline browsing
  Future<void> cacheAssignments(List<StudentAssignmentModel> list) async {
    try {
      final jsonList = list.map((a) => a.toJson()).toList();
      final str = jsonEncode(jsonList);
      await _storage.saveData(_cachedAssignmentsKey, str);
    } catch (e) {
      debugPrint('⚠️ [StudentAssignmentStorage] Failed to cache assignments: $e');
    }
  }

  /// Retrieve cached assignments
  Future<List<StudentAssignmentModel>> getCachedAssignments() async {
    try {
      final str = await _storage.getData(_cachedAssignmentsKey);
      if (str is String && str.isNotEmpty) {
        final decoded = jsonDecode(str);
        if (decoded is List) {
          return decoded
              .map((item) =>
                  StudentAssignmentModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to read cached assignments: $e',
      );
    }
    return [];
  }

  /// Enqueue an assignment submission for background sync
  Future<void> enqueueSubmission(OfflineStudentSubmissionModel submission) async {
    try {
      final submissions = await _getAllSubmissions();
      // Remove any previous submission for same assignment ID
      submissions.removeWhere((s) => s.assignmentId == submission.assignmentId);
      submissions.add(submission);

      final str = jsonEncode(submissions.map((s) => s.toJson()).toList());
      await _storage.saveData(_offlineSubmissionsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to enqueue submission: $e',
      );
    }
  }

  /// Get ALL offline student submissions (regardless of status)
  Future<List<OfflineStudentSubmissionModel>> _getAllSubmissions() async {
    try {
      final str = await _storage.getData(_offlineSubmissionsQueueKey);
      if (str is String && str.isNotEmpty) {
        final decoded = jsonDecode(str);
        if (decoded is List) {
          return decoded
              .map((item) => OfflineStudentSubmissionModel.fromJson(
                    item as Map<String, dynamic>,
                  ))
              .toList();
        }
      }
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to read submissions: $e',
      );
    }
    return [];
  }

  /// Get only PENDING or FAILED submissions (excludes SYNCING to prevent duplicates)
  Future<List<OfflineStudentSubmissionModel>> getPendingSubmissions() async {
    final all = await _getAllSubmissions();
    return all
        .where((s) => s.syncStatus == 'PENDING' || s.syncStatus == 'FAILED')
        .toList();
  }

  /// Atomically mark a submission as SYNCING so concurrent sync attempts skip it
  Future<void> markAsSyncing(String assignmentId) async {
    try {
      final all = await _getAllSubmissions();
      final updated = all.map((s) {
        if (s.assignmentId == assignmentId) {
          return OfflineStudentSubmissionModel(
            assignmentId: s.assignmentId,
            submissionText: s.submissionText,
            isFinal: s.isFinal,
            attachments: s.attachments,
            submittedAt: s.submittedAt,
            syncStatus: 'SYNCING',
            lastError: s.lastError,
          );
        }
        return s;
      }).toList();
      final str = jsonEncode(updated.map((s) => s.toJson()).toList());
      await _storage.saveData(_offlineSubmissionsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to mark as syncing: $e',
      );
    }
  }

  /// Mark a submission as FAILED with error message (for retry)
  Future<void> markAsFailed(String assignmentId, String error) async {
    try {
      final all = await _getAllSubmissions();
      final updated = all.map((s) {
        if (s.assignmentId == assignmentId) {
          return OfflineStudentSubmissionModel(
            assignmentId: s.assignmentId,
            submissionText: s.submissionText,
            isFinal: s.isFinal,
            attachments: s.attachments,
            submittedAt: s.submittedAt,
            syncStatus: 'FAILED',
            lastError: error,
          );
        }
        return s;
      }).toList();
      final str = jsonEncode(updated.map((s) => s.toJson()).toList());
      await _storage.saveData(_offlineSubmissionsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to mark as failed: $e',
      );
    }
  }

  /// Reset submissions stuck in SYNCING for more than 2 minutes back to PENDING
  Future<void> resetStaleSyncingItems() async {
    try {
      final all = await _getAllSubmissions();
      final cutoff = DateTime.now().subtract(const Duration(minutes: 2));
      bool changed = false;

      final updated = all.map((s) {
        if (s.syncStatus == 'SYNCING' && s.submittedAt.isBefore(cutoff)) {
          changed = true;
          return OfflineStudentSubmissionModel(
            assignmentId: s.assignmentId,
            submissionText: s.submissionText,
            isFinal: s.isFinal,
            attachments: s.attachments,
            submittedAt: s.submittedAt,
            syncStatus: 'PENDING',
            lastError: 'Reset from stale SYNCING state',
          );
        }
        return s;
      }).toList();

      if (changed) {
        final str = jsonEncode(updated.map((s) => s.toJson()).toList());
        await _storage.saveData(_offlineSubmissionsQueueKey, str);
        debugPrint('♻️ [StudentAssignmentStorage] Reset stale SYNCING submissions back to PENDING');
      }
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to reset stale syncing items: $e',
      );
    }
  }

  /// Remove a submission once successfully synced with server
  Future<void> removePendingSubmission(String assignmentId) async {
    try {
      final submissions = await _getAllSubmissions();
      submissions.removeWhere((s) => s.assignmentId == assignmentId);
      final str = jsonEncode(submissions.map((s) => s.toJson()).toList());
      await _storage.saveData(_offlineSubmissionsQueueKey, str);
    } catch (e) {
      debugPrint(
        '⚠️ [StudentAssignmentStorage] Failed to remove pending submission: $e',
      );
    }
  }

  /// Get pending submission count (PENDING + FAILED only)
  Future<int> getPendingSubmissionsCount() async {
    final list = await getPendingSubmissions();
    return list.length;
  }
}
