import 'dart:convert';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/storage/secure_storage_service.dart';
import 'package:sikshya_nexa/features/attendance/model/attendance_record_model.dart';
import 'package:sikshya_nexa/features/attendance/service/attendance_service.dart';
import 'package:sikshya_nexa/features/attendance/service/attendance_sync_service.dart';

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
      'THttpHelper.processSetCookie preserves nexa_refresh_token in token key even when nexa_access_token is present',
      () async {
        final helper = THttpHelper();

        await helper.processSetCookie(
          'nexa_access_token=short_lived_15m; Path=/; HttpOnly, nexa_refresh_token=real_refresh_tok_123; Path=/; HttpOnly',
        );

        final secure = SecureStorageService();
        expect(secure.read('nexa_refresh_token'), 'real_refresh_tok_123');
        expect(secure.read('token'), 'real_refresh_tok_123');

        // Subsequent response rotating only nexa_access_token must not overwrite refresh token
        await helper.processSetCookie('nexa_access_token=rotated_15m; Path=/');
        expect(secure.read('token'), 'real_refresh_tok_123');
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
  });
}
