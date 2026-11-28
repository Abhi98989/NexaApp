import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/attendance_assignment_model.dart';
import '../model/attendance_record_model.dart';
import '../model/teacher_checkin_model.dart';
import '../service/attendance_service.dart';
import 'attendance_repo.dart';

class AttendanceRepoImpl implements AttendanceRepo {
  final AttendanceService _service;
  final AppDatabase _db;

  AttendanceRepoImpl({AttendanceService? service, AppDatabase? db})
    : _service = service ?? AttendanceService(),
      _db = db ?? AppDatabase.instance;

  @override
  Future<Map<String, List<AttendanceAssignmentModel>>>
  getTeacherAssignments() async {
    try {
      final assignments = await _service.fetchTeacherAssignments();

      // Cache to Drift SQLite
      final companions = <CachedAssignmentsCompanion>[];
      for (final cls
          in assignments['classAssignments'] ?? <AttendanceAssignmentModel>[]) {
        final id = cls.assignmentId.isNotEmpty
            ? cls.assignmentId
            : 'CLASS_${cls.classId}_${cls.sectionId ?? 'none'}';
        companions.add(
          CachedAssignmentsCompanion(
            id: Value(id),
            assignmentType: const Value('CLASS'),
            classId: Value(cls.classId),
            className: Value(cls.className),
            sectionId: Value(cls.sectionId),
            sectionName: Value(cls.sectionName),
            subjectId: Value(cls.subjectId),
            subjectName: Value(cls.subjectName),
            subjectCode: const Value(null),
            isClassTeacher: Value(cls.isClassTeacher),
            canTakeDailyAttendance: Value(cls.canEdit),
            canTakeSubjectAttendance: const Value(false),
            isCollegeClass: const Value(false),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
      for (final sub
          in assignments['subjectAssignments'] ??
              <AttendanceAssignmentModel>[]) {
        final id = sub.assignmentId.isNotEmpty
            ? sub.assignmentId
            : 'SUB_${sub.classId}_${sub.sectionId ?? 'none'}_${sub.subjectId ?? 'none'}';
        companions.add(
          CachedAssignmentsCompanion(
            id: Value(id),
            assignmentType: const Value('SUBJECT'),
            classId: Value(sub.classId),
            className: Value(sub.className),
            sectionId: Value(sub.sectionId),
            sectionName: Value(sub.sectionName),
            subjectId: Value(sub.subjectId),
            subjectName: Value(sub.subjectName),
            subjectCode: const Value(null),
            isClassTeacher: Value(sub.isClassTeacher),
            canTakeDailyAttendance: const Value(false),
            canTakeSubjectAttendance: const Value(true),
            isCollegeClass: const Value(false),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }

      // Cache to Drift SQLite safely without failing the network request
      try {
        final seenIds = <String>{};
        final uniqueCompanions = companions
            .where((c) => seenIds.add(c.id.value))
            .toList();
        if (uniqueCompanions.isNotEmpty) {
          await _db.clearAssignments();
          await _db.cacheAssignments(uniqueCompanions);
        }
      } catch (cacheErr) {
        debugPrint(
          "[AttendanceRepo] Failed to update local assignments cache: $cacheErr",
        );
      }

      return assignments;
    } catch (e) {
      if (!NetworkException.isConnectivityError(e)) rethrow;
      debugPrint(
        "[AttendanceRepo] Failed to fetch online assignments ($e). Falling back to Drift SQLite cache.",
      );
      try {
        final cached = await _db.getCachedAssignments();
        if (cached.isNotEmpty) {
          final classAssignments = <AttendanceAssignmentModel>[];
          final subjectAssignments = <AttendanceAssignmentModel>[];

          for (final row in cached) {
            final model = AttendanceAssignmentModel(
              assignmentId: row.id,
              assignmentType: row.assignmentType == 'CLASS'
                  ? 'CLASS_TEACHER'
                  : 'SUBJECT_TEACHER',
              classId: row.classId,
              className: row.className,
              sectionId: row.sectionId,
              sectionName: row.sectionName,
              subjectId: row.subjectId,
              subjectName: row.subjectName,
              canEdit: row.canTakeDailyAttendance,
            );

            if (row.assignmentType == 'CLASS') {
              classAssignments.add(model);
            } else {
              subjectAssignments.add(model);
            }
          }

          return {
            'classAssignments': classAssignments,
            'subjectAssignments': subjectAssignments,
          };
        }
      } catch (cacheReadErr) {
        debugPrint(
          "[AttendanceRepo] Failed to read cached assignments: $cacheReadErr",
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type,
  }) async {
    try {
      final data = await _service.fetchAttendanceRecords(
        classId: classId,
        sectionId: sectionId,
        subjectId: subjectId,
        date: date,
        type: type,
      );

      // Cache students to Drift SQLite safely without failing the network request
      final students = data['students'] as List<AttendanceRecordModel>? ?? [];
      if (students.isNotEmpty) {
        try {
          final normalizedSection =
              (sectionId != null && sectionId.isNotEmpty) ? sectionId : null;
          final seenIds = <String>{};
          final companions = <CachedStudentsCompanion>[];
          for (final s in students) {
            final id =
                '${classId}_${normalizedSection ?? 'none'}_${s.studentId}';
            if (seenIds.add(id)) {
              companions.add(
                CachedStudentsCompanion(
                  id: Value(id),
                  studentId: Value(s.studentId),
                  membershipId: const Value(null),
                  userId: Value(s.userId),
                  classId: Value(classId),
                  sectionId: Value(normalizedSection),
                  fullName: Value(s.fullName),
                  rollNumber: Value(s.rollNumber),
                  avatarUrl: Value(s.avatarUrl),
                  gender: const Value(null),
                  updatedAt: Value(DateTime.now()),
                ),
              );
            }
          }
          await _db.replaceStudentsForClass(
            classId: classId,
            sectionId: normalizedSection,
            entries: companions,
          );
        } catch (cacheErr) {
          debugPrint(
            "[AttendanceRepo] Failed to cache students to Drift SQLite: $cacheErr",
          );
        }
      }

      // If records already exist on server for this session, purge any obsolete pending queue item
      final serverHasSession =
          data['sessionId'] != null &&
          students.any((s) => s.status != AttendanceStatus.unmarked);
      if (serverHasSession) {
        try {
          await _db.deleteSubmissionsForSession(
            classId: classId,
            date: date,
            sectionId: sectionId,
            subjectId: subjectId,
          );
        } catch (e) {
          debugPrint('[AttendanceRepo] Failed to delete session queue: $e');
        }
      } else {
        // If there is an offline submission pending for this session, overlay it so pending marks are visible
        try {
          final pendingSubmissions = await _db
              .getPendingAttendanceSubmissions();
          final sessionId =
              '${classId}_${sectionId ?? 'all'}_${subjectId ?? 'daily'}_$date';
          final queueItem = pendingSubmissions
              .cast<OfflineAttendanceQueueData?>()
              .firstWhere((q) => q?.id == sessionId, orElse: () => null);

          if (queueItem != null) {
            final List<dynamic> decoded = jsonDecode(queueItem.recordsJson);
            final pendingRecords = decoded
                .map(
                  (j) =>
                      AttendanceRecordModel.fromJson(j as Map<String, dynamic>),
                )
                .toList();
            final Map<String, AttendanceRecordModel> pendingMap = {
              for (final r in pendingRecords) r.studentId: r,
            };
            final mergedStudents = students.map((s) {
              final pending = pendingMap[s.studentId];
              if (pending != null &&
                  pending.status != AttendanceStatus.unmarked) {
                return s.copyWith(
                  status: pending.status,
                  reason: pending.reason,
                );
              }
              return s;
            }).toList();

            data['students'] = mergedStudents;
            data['isOffline'] = true;
          }
        } catch (_) {}
      }

      return data;
    } catch (e) {
      if (!NetworkException.isConnectivityError(e)) {
        rethrow;
      }
      debugPrint(
        "[AttendanceRepo] Failed to fetch online records ($e). Loading cached roster from Drift SQLite.",
      );
      var cachedStudents = await _db.getStudentsForClass(
        classId: classId,
        sectionId: sectionId,
      );
      if (cachedStudents.isEmpty && sectionId != null) {
        cachedStudents = await _db.getStudentsForClass(
          classId: classId,
          sectionId: null,
          includeAllSections: true,
        );
      }
      if (cachedStudents.isEmpty) rethrow;

      // Check if there is an offline queue entry for this exact session
      final pendingSubmissions = await _db.getPendingAttendanceSubmissions();
      final sessionId =
          '${classId}_${sectionId ?? 'all'}_${subjectId ?? 'daily'}_$date';
      final queueItem = pendingSubmissions
          .cast<OfflineAttendanceQueueData?>()
          .firstWhere((q) => q?.id == sessionId, orElse: () => null);

      List<AttendanceRecordModel> recordModels = [];
      if (queueItem != null) {
        final List<dynamic> decoded = jsonDecode(queueItem.recordsJson);
        recordModels = decoded
            .map(
              (j) => AttendanceRecordModel.fromJson(j as Map<String, dynamic>),
            )
            .toList();
      } else {
        recordModels = cachedStudents
            .map(
              (cs) => AttendanceRecordModel(
                studentId: cs.studentId,
                userId: cs.userId,
                fullName: cs.fullName,
                rollNumber: cs.rollNumber,
                avatarUrl: cs.avatarUrl,
                status: AttendanceStatus.unmarked,
              ),
            )
            .toList();
      }

      return {
        'students': recordModels,
        'session': null,
        'summary': {
          'present': recordModels
              .where((r) => r.status == AttendanceStatus.present)
              .length,
          'absent': recordModels
              .where((r) => r.status == AttendanceStatus.absent)
              .length,
          'late': recordModels
              .where((r) => r.status == AttendanceStatus.late)
              .length,
          'leave': recordModels
              .where((r) => r.status == AttendanceStatus.leave)
              .length,
          'unmarked': recordModels
              .where((r) => r.status == AttendanceStatus.unmarked)
              .length,
        },
        'isOffline': true,
      };
    }
  }

  @override
  Future<String?> saveAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type,
    required List<AttendanceRecordModel> records,
  }) async {
    final sessionId =
        '${classId}_${sectionId ?? 'all'}_${subjectId ?? 'daily'}_$date';

    try {
      final serverSessionId = await _service.saveAttendanceRecords(
        classId: classId,
        sectionId: sectionId,
        subjectId: subjectId,
        date: date,
        type: type,
        records: records,
      );

      // Successfully submitted online; clear any matching queue item if it existed
      await _db.updateSyncStatus(id: sessionId, status: 'SYNCED');
      await _db.deleteSyncedSubmissions();
      await _db.deleteSubmissionsForSession(
        classId: classId,
        date: date,
        sectionId: sectionId,
        subjectId: subjectId,
      );
      return serverSessionId;
    } catch (e) {
      if (!NetworkException.isConnectivityError(e)) {
        debugPrint(
          "❌ [AttendanceRepo] Business/Server error saving attendance ($e). Not queuing offline.",
        );
        rethrow;
      }

      debugPrint(
        "⚠️ [AttendanceRepo] Network save failed ($e). Enqueuing to Drift SQLite Offline Queue.",
      );

      // Save to Drift SQLite offline queue
      final recordsJson = jsonEncode(records.map((r) => r.toJson()).toList());
      await _db.enqueueAttendance(
        OfflineAttendanceQueueCompanion(
          id: Value(sessionId),
          classId: Value(classId),
          sectionId: Value(sectionId),
          subjectId: Value(subjectId),
          date: Value(date),
          type: Value(type),
          recordsJson: Value(recordsJson),
          syncStatus: const Value('PENDING'),
          createdAt: Value(DateTime.now()),
        ),
      );

      return 'OFFLINE_SAVED';
    }
  }

  @override
  Future<TeacherCheckInDataModel> getTeacherCheckIn() async {
    try {
      final data = await _service.fetchTeacherCheckIn();
      try {
        await LocalStorage().saveData(
          'cached_teacher_checkin_data',
          jsonEncode(data.toJson()),
        );
      } catch (cacheErr) {
        debugPrint(
          '⚠️ [AttendanceRepo] Failed to cache teacher check-in: $cacheErr',
        );
      }
      return data;
    } catch (e) {
      if (!NetworkException.isConnectivityError(e)) rethrow;
      debugPrint(
        '⚠️ [AttendanceRepo] Failed to fetch teacher check-in online: $e. Falling back to local cache.',
      );
      try {
        final cached = await LocalStorage().getData(
          'cached_teacher_checkin_data',
        );
        if (cached is String && cached.isNotEmpty) {
          final decoded = jsonDecode(cached) as Map<String, dynamic>;
          return TeacherCheckInDataModel.fromJson(decoded);
        }
      } catch (cacheReadErr) {
        debugPrint(
          '⚠️ [AttendanceRepo] Failed to read cached check-in: $cacheReadErr',
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> submitTeacherCheckIn({
    required String action,
    double? latitude,
    double? longitude,
  }) {
    return _service.submitTeacherCheckIn(
      action: action,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
