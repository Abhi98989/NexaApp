import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';
import 'package:sikshya_nexa/features/attendance/model/attendance_assignment_model.dart';
import 'package:sikshya_nexa/features/attendance/model/attendance_record_model.dart';
import 'package:sikshya_nexa/features/attendance/model/teacher_checkin_model.dart';
import 'package:sikshya_nexa/features/attendance/provider/attendance_provider.dart';
import 'package:sikshya_nexa/features/attendance/repo/attendance_repo.dart';

class MockAttendanceRepo implements AttendanceRepo {
  Map<String, List<AttendanceAssignmentModel>> assignmentsToReturn = {
    'classAssignments': [
      const AttendanceAssignmentModel(
        assignmentId: 'assign_1',
        assignmentType: 'CLASS_TEACHER',
        classId: 'class_8',
        className: '8',
        sectionId: 'sec_a',
        sectionName: 'A',
      ),
    ],
    'subjectAssignments': [
      const AttendanceAssignmentModel(
        assignmentId: 'assign_sub_1',
        assignmentType: 'SUBJECT_TEACHER',
        classId: 'class_11',
        className: '11',
        sectionId: 'sec_b',
        sectionName: 'B',
        subjectId: 'sub_physics',
        subjectName: 'Physics',
      ),
    ],
  };

  List<AttendanceRecordModel> studentsToReturn = [
    const AttendanceRecordModel(
      studentId: 'stud_1',
      userId: 'user_stud_1',
      fullName: 'Manish Stha',
      rollNumber: '01',
      status: AttendanceStatus.unmarked,
    ),
    const AttendanceRecordModel(
      studentId: 'stud_2',
      userId: 'user_stud_2',
      fullName: 'Aarav Sharma',
      rollNumber: '02',
      status: AttendanceStatus.unmarked,
    ),
  ];

  TeacherCheckInDataModel checkInToReturn = const TeacherCheckInDataModel(
    todayRecord: TeacherCheckInRecordModel(
      id: 'rec_today',
      checkInFormatted: '09:15 AM',
      status: 'PRESENT',
    ),
    summary: TeacherAttendanceSummaryModel(
      totalDays: 24,
      presentCount: 22,
      lateCount: 1,
      absentCount: 1,
      leaveCount: 0,
      attendancePercentage: 91.67,
    ),
    history: [
      TeacherAttendanceHistoryItemModel(
        id: 'hist_1',
        date: '2026-08-12',
        dateFormatted: 'Wed, Aug 12',
        checkInTime: '09:10 AM',
        checkOutTime: '04:05 PM',
        status: 'PRESENT',
      ),
    ],
  );

  @override
  Future<Map<String, List<AttendanceAssignmentModel>>>
  getTeacherAssignments() async {
    return assignmentsToReturn;
  }

  @override
  Future<Map<String, dynamic>> getAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type,
  }) async {
    return {'sessionId': 'session_123', 'students': studentsToReturn};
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
    return 'new_session_456';
  }

  @override
  Future<TeacherCheckInDataModel> getTeacherCheckIn() async {
    return checkInToReturn;
  }

  @override
  Future<Map<String, dynamic>> submitTeacherCheckIn({
    required String action,
    double? latitude,
    double? longitude,
  }) async {
    return {'success': true, 'message': 'Action $action recorded'};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  group('Attendance Model Tests', () {
    test('AttendanceAssignmentModel parses from JSON correctly', () {
      final json = {
        'assignment_id': 'as_1',
        'assignment_type': 'CLASS_TEACHER',
        'class_id': 'c_1',
        'class_name': 'Grade 10',
        'section_name': 'A',
        'year_number': 10,
      };
      final model = AttendanceAssignmentModel.fromJson(json);
      expect(model.assignmentId, 'as_1');
      expect(model.isClassTeacher, true);
      expect(model.displayName, 'Class Grade 10 - Section A');
      expect(model.allowsSubjectWise, false);

      const model11 = AttendanceAssignmentModel(
        assignmentId: 'as_11',
        assignmentType: 'SUBJECT_TEACHER',
        classId: 'c11',
        className: 'Class 11',
        yearNumber: 11,
      );
      expect(model11.allowsSubjectWise, true);
    });

    test('AttendanceRecordModel parses and converts to JSON correctly', () {
      final json = {
        'student_id': 'st_99',
        'user_id': 'usr_99',
        'full_name': 'John Doe',
        'roll_number': '12',
        'status': 'PRESENT',
        'reason': 'On time',
      };
      final record = AttendanceRecordModel.fromJson(json);
      expect(record.studentId, 'st_99');
      expect(record.status, AttendanceStatus.present);
      expect(record.initials, 'JD');

      final serialized = record.toJson();
      expect(serialized['student_id'], 'st_99');
      expect(serialized['status'], 'PRESENT');
      expect(serialized['reason'], 'On time');
    });

    test('TeacherCheckInDataModel parses summary and history', () {
      final json = {
        'todayRecord': {
          'check_in_formatted': '08:45 AM',
          'check_out_formatted': '04:30 PM',
          'status': 'PRESENT',
        },
        'summary': {
          'totalDays': 20,
          'presentCount': 18,
          'lateCount': 2,
          'absentCount': 0,
          'leaveCount': 0,
          'attendancePercentage': 90.0,
          'weeklyAggregates': [
            {
              'label': 'Week 34',
              'totalDays': 5,
              'presentCount': 5,
              'lateCount': 0,
              'absentCount': 0,
              'leaveCount': 0,
              'attendancePercentage': 100.0,
            }
          ],
          'monthlyAggregates': [
            {
              'label': 'Aug 2026',
              'totalDays': 20,
              'presentCount': 18,
              'lateCount': 2,
              'absentCount': 0,
              'leaveCount': 0,
              'attendancePercentage': 90.0,
            }
          ],
          'yearlyAggregates': [
            {
              'label': '2026',
              'totalDays': 160,
              'presentCount': 150,
              'lateCount': 6,
              'absentCount': 2,
              'leaveCount': 2,
              'attendancePercentage': 93.75,
            }
          ],
        },
        'history': [
          {
            'date': '2026-08-10',
            'date_formatted': 'Mon, Aug 10',
            'status': 'PRESENT',
          },
        ],
      };
      final checkIn = TeacherCheckInDataModel.fromJson(json);
      expect(checkIn.todayRecord?.hasCheckedIn, true);
      expect(checkIn.todayRecord?.hasCheckedOut, true);
      expect(checkIn.summary.attendancePercentage, 90.0);
      expect(checkIn.summary.weeklyAggregates.length, 1);
      expect(checkIn.summary.weeklyAggregates.first.label, 'Week 34');
      expect(checkIn.summary.monthlyAggregates.length, 1);
      expect(checkIn.summary.monthlyAggregates.first.label, 'Aug 2026');
      expect(checkIn.summary.yearlyAggregates.length, 1);
      expect(checkIn.summary.yearlyAggregates.first.label, '2026');
      expect(checkIn.summary.yearlyAggregates.first.presentCount, 150);
      expect(checkIn.history.length, 1);
    });
  });

  group('AttendanceProvider Logic & State Tests', () {
    late MockAttendanceRepo mockRepo;
    late AttendanceProvider provider;
    late AppDatabase testDb;

    setUp(() {
      mockRepo = MockAttendanceRepo();
      testDb = AppDatabase(NativeDatabase.memory());
      provider = AttendanceProvider(repo: mockRepo, db: testDb);
    });

    tearDown(() async {
      await testDb.close();
    });

    test('School mode defaults to DAILY class teacher attendance', () async {
      await provider.fetchAssignments(isCollege: false);
      expect(provider.selectedType, 'DAILY');
      expect(provider.selectedAssignmentId, 'assign_1');
      expect(provider.students.length, 2);
      expect(provider.currentSessionId, 'session_123');
    });

    test('College mode defaults to SUBJECT teacher attendance', () async {
      await provider.fetchAssignments(isCollege: true);
      expect(provider.selectedType, 'SUBJECT');
      expect(provider.selectedAssignmentId, 'assign_sub_1');
      expect(provider.students.length, 2);
    });

    test('Individual and bulk student status changes work properly', () async {
      await provider.fetchAssignments(isCollege: false);

      // Mark first student present
      provider.updateStudentStatus('stud_1', AttendanceStatus.present);
      expect(provider.presentCount, 1);
      expect(provider.unmarkedCount, 1);

      // Mark all present
      provider.markAll(AttendanceStatus.present);
      expect(provider.presentCount, 2);
      expect(provider.unmarkedCount, 0);

      // Mark all absent
      provider.markAll(AttendanceStatus.absent);
      expect(provider.absentCount, 2);
    });

    test(
      'Saving prevents unmarked students and succeeds when fully marked',
      () async {
        await provider.fetchAssignments(isCollege: false);

        // Try saving while students are unmarked
        final failResult = await provider.saveAttendance();
        expect(failResult, false);
        expect(provider.errorMessage, isNotNull);

        // Now mark all
        provider.markAll(AttendanceStatus.present);
        final successResult = await provider.saveAttendance();
        expect(successResult, true);
        expect(provider.currentSessionId, 'new_session_456');
      },
    );

    test('Teacher self check-in and check-out updates status', () async {
      await provider.fetchAssignments(isCollege: false);
      provider.setSelectedType('MY_ATTENDANCE');
      await provider.fetchCheckInStatus();

      expect(provider.checkInData?.todayRecord?.hasCheckedIn, true);
      expect(provider.checkInData?.summary.totalDays, 24);

      final checkInMsg = await provider.submitCheckIn();
      expect(checkInMsg, contains('Action CHECK_IN recorded'));
    });
  });
}
