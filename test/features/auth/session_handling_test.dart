import 'dart:convert';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/services/session_cleanup_service.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import 'package:sikshya_nexa/core/storage/secure_storage_service.dart';
import 'package:sikshya_nexa/features/attendance/model/attendance_record_model.dart';
import 'package:sikshya_nexa/features/attendance/service/attendance_service.dart';
import 'package:sikshya_nexa/features/attendance/service/attendance_sync_service.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';

class _UnauthorizedAttendanceService extends AttendanceService {
  @override
  Future<String?> saveAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type,
    required List<AttendanceRecordModel> records,
  }) async {
    throw NetworkException.fromStatusCode(401, 'Unauthorized');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Session Handling & Offline Queue Safety Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SecureStorageService().init();
      await SecureStorageService().clearAll();
    });

    test(
      'THttpHelper.processSetCookie stores nexa_access_token in token key and preserves nexa_refresh_token separately',
      () async {
        final helper = THttpHelper();

        await helper.processSetCookie(
          'nexa_access_token=short_lived_15m; Path=/; HttpOnly, nexa_refresh_token=real_refresh_tok_123; Path=/; HttpOnly',
        );

        final secure = SecureStorageService();
        expect(secure.read('nexa_refresh_token'), 'real_refresh_tok_123');
        expect(secure.read('nexa_access_token'), 'short_lived_15m');
        expect(secure.read('token'), 'short_lived_15m');

        // Subsequent response rotating only nexa_access_token must update token without clobbering refresh token
        await helper.processSetCookie('nexa_access_token=rotated_15m; Path=/');
        expect(secure.read('token'), 'rotated_15m');
        expect(secure.read('nexa_access_token'), 'rotated_15m');
        expect(secure.read('nexa_refresh_token'), 'real_refresh_tok_123');
      },
    );

    test(
      'NetworkException.isConnectivityError distinguishes network failures from HTTP 401/403',
      () {
        expect(
          NetworkException.isConnectivityError(
            const NetworkException(
              'No internet connection. Please check your network.',
            ),
          ),
          isTrue,
        );
        expect(
          NetworkException.isConnectivityError(
            Exception('SocketException: Failed host lookup'),
          ),
          isTrue,
        );
        expect(
          NetworkException.isConnectivityError(
            Exception('Connection timeout. Please try again.'),
          ),
          isTrue,
        );
        expect(
          NetworkException.isConnectivityError(
            NetworkException.fromStatusCode(401, 'Unauthorized'),
          ),
          isFalse,
        );
        expect(
          NetworkException.isConnectivityError(
            NetworkException.fromStatusCode(403, 'Forbidden'),
          ),
          isFalse,
        );
      },
    );

    test(
      'AttendanceSyncService retains queued submission as FAILED (not REJECTED) on HTTP 401',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());

        final recordsJson = jsonEncode([
          const AttendanceRecordModel(
            studentId: 'stud_1',
            userId: 'user_1',
            fullName: 'Test Student',
            rollNumber: '1',
            status: AttendanceStatus.present,
          ).toJson(),
        ]);

        await db.enqueueAttendance(
          OfflineAttendanceQueueCompanion(
            id: const Value('cls1_all_daily_2026-11-28'),
            classId: const Value('cls1'),
            sectionId: const Value(null),
            subjectId: const Value(null),
            date: const Value('2026-11-28'),
            type: const Value('DAILY'),
            recordsJson: Value(recordsJson),
            syncStatus: const Value('PENDING'),
            createdAt: Value(DateTime.now()),
          ),
        );

        final syncService = AttendanceSyncService(
          service: _UnauthorizedAttendanceService(),
          db: db,
        );

        final synced = await syncService.syncPendingQueue();
        expect(synced, 0);

        final remaining = await db.getPendingAttendanceSubmissions();
        expect(remaining.length, 1);
        expect(remaining.first.syncStatus, 'FAILED');
        expect(remaining.first.lastError, contains('Unauthorized'));
      },
    );

    test(
      'SessionCleanupService.wipeAll(clearOfflineQueue: false) preserves offline homework queues and last_user_id',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());

        final local = LocalStorage();
        final secure = SecureStorageService();
        await secure.write('token', 'expired_tok');
        await local.saveData('last_user_id', 'user-123');
        await local.saveData(
          'cached_teacher_offline_creations_queue',
          '[{"tempId":"t1"}]',
        );
        await local.saveData(
          'cached_student_offline_submissions_queue',
          '[{"assignmentId":"a1"}]',
        );
        await local.saveData('some_unrelated_key', 'should_be_cleared');

        await SessionCleanupService.wipeAll(clearOfflineQueue: false, db: db);

        expect(secure.read('token'), isNull);
        expect(local.getDataSync('some_unrelated_key'), isNull);
        expect(local.getDataSync('last_user_id'), 'user-123');
        expect(
          local.getDataSync('cached_teacher_offline_creations_queue'),
          '[{"tempId":"t1"}]',
        );
        expect(
          local.getDataSync('cached_student_offline_submissions_queue'),
          '[{"assignmentId":"a1"}]',
        );
      },
    );

    test(
      'AppDatabase isolates sections and replaceStudentsForClass removes stale students',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());

        CachedStudentsCompanion makeStudent(
          String id,
          String studentId,
          String name,
          String? sectionId,
        ) => CachedStudentsCompanion(
          id: Value(id),
          studentId: Value(studentId),
          classId: const Value('cls_8'),
          sectionId: Value(sectionId),
          fullName: Value(name),
          updatedAt: Value(DateTime.now()),
        );

        await db.replaceStudentsForClass(
          classId: 'cls_8',
          sectionId: 'sec_a',
          entries: [
            makeStudent('cls_8_sec_a_s1', 's1', 'Alice', 'sec_a'),
            makeStudent('cls_8_sec_a_s2', 's2', 'Bob', 'sec_a'),
          ],
        );

        // null sectionId must NOT bleed Section A students unless includeAllSections is true
        final nullSecOnly = await db.getStudentsForClass(
          classId: 'cls_8',
          sectionId: null,
        );
        expect(nullSecOnly, isEmpty);

        final allSecs = await db.getStudentsForClass(
          classId: 'cls_8',
          sectionId: null,
          includeAllSections: true,
        );
        expect(allSecs.length, 2);

        // Replacing Section A roster removes transferred student s2
        await db.replaceStudentsForClass(
          classId: 'cls_8',
          sectionId: 'sec_a',
          entries: [makeStudent('cls_8_sec_a_s1', 's1', 'Alice', 'sec_a')],
        );

        final secA = await db.getStudentsForClass(
          classId: 'cls_8',
          sectionId: 'sec_a',
        );
        expect(secA.map((e) => e.studentId).toList(), ['s1']);
      },
    );

    test(
      'UserRole.fromApi preserves unknown future backend roles dynamically without demoting to student',
      () {
        final warden = UserRole.fromApi(
          roleCode: 'HOSTEL_WARDEN',
          roleName: 'Hostel Warden',
          accountType: 'INSTITUTION_USER',
        );
        expect(warden.code, 'HOSTEL_WARDEN');
        expect(warden.label, 'Hostel Warden');
        expect(warden.isStaffOrAdmin, isTrue);
        expect(warden.isStudent, isFalse);

        final customWithoutLabel = UserRole.fromApi(
          roleCode: 'EXAM_CONTROLLER',
          accountType: 'INSTITUTION_USER',
        );
        expect(customWithoutLabel.code, 'EXAM_CONTROLLER');
        expect(customWithoutLabel.label, 'Exam Controller');
        expect(customWithoutLabel.isStaffOrAdmin, isTrue);

        final principal = UserRole.fromApi(
          roleCode: 'PRINCIPAL',
          roleName: 'Principal',
          accountType: 'INSTITUTION_USER',
        );
        expect(principal, UserRole.schoolAdmin);
        expect(principal.label, 'Principal');
        expect(principal.isAdmin, isTrue);
      },
    );
  });
}
