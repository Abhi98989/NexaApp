import 'package:flutter_test/flutter_test.dart';
import 'package:sikshya_nexa/features/attendance/model/student_attendance_model.dart';
import 'package:sikshya_nexa/features/attendance/provider/student_attendance_provider.dart';
import 'package:sikshya_nexa/features/attendance/repo/student_attendance_repo.dart';

class MockStudentAttendanceRepo implements StudentAttendanceRepo {
  StudentAttendanceDataModel dataToReturn = const StudentAttendanceDataModel(
    summary: StudentAttendanceSummaryModel(
      totalClasses: 50,
      present: 46,
      absent: 2,
      late: 2,
      leave: 0,
      percentage: 96.0,
      weekPercentage: 100.0,
      monthPercentage: 95.5,
      subjects: [
        StudentSubjectAttendanceModel(
          name: 'Mathematics',
          total: 15,
          present: 14,
          absent: 1,
          percentage: 93.33,
        ),
      ],
    ),
    history: [
      StudentAttendanceHistoryItemModel(
        id: 'hist_1',
        status: 'PRESENT',
        attendanceDate: '2026-08-12T00:00:00.000Z',
        attendanceMode: 'DAILY_CLASS_ATTENDANCE',
      ),
    ],
  );

  @override
  Future<StudentAttendanceDataModel> getStudentAttendance() async {
    return dataToReturn;
  }
}

void main() {
  group('Student Attendance Model & Provider Tests', () {
    test('StudentAttendanceDataModel parses summary, subjects, and history correctly', () {
      final json = {
        'summary': {
          'totalClasses': 30,
          'present': 27,
          'absent': 2,
          'late': 1,
          'leave': 0,
          'percentage': '93.3',
          'weekPercentage': '100.0',
          'monthPercentage': '90.0',
          'subjects': [
            {
              'name': 'Science',
              'total': 10,
              'present': 9,
              'absent': 1,
              'late': 0,
              'leave': 0,
              'percentage': '90.0',
            }
          ]
        },
        'history': [
          {
            'id': 'rec_100',
            'status': 'PRESENT',
            'reason': null,
            'attendance_date': '2026-08-10',
            'attendance_mode': 'SUBJECT_PERIOD_ATTENDANCE',
            'subject_name': 'Science',
          }
        ]
      };

      final model = StudentAttendanceDataModel.fromJson(json);
      expect(model.summary.totalClasses, 30);
      expect(model.summary.present, 27);
      expect(model.summary.percentage, 93.3);
      expect(model.summary.subjects.length, 1);
      expect(model.summary.subjects.first.name, 'Science');
      expect(model.history.length, 1);
      expect(model.history.first.subjectName, 'Science');
    });

    test('StudentAttendanceSummaryModel parses weekly, monthly, and yearly aggregates', () {
      final json = {
        'totalClasses': 20,
        'present': 18,
        'absent': 1,
        'late': 1,
        'leave': 0,
        'percentage': 90.0,
        'weeklyAggregates': [
          {
            'label': 'Week 34',
            'startDate': '2026-08-17',
            'endDate': '2026-08-23',
            'total': 5,
            'present': 5,
            'absent': 0,
            'late': 0,
            'leave': 0,
            'percentage': 100.0,
          }
        ],
        'monthlyAggregates': [
          {
            'label': 'Aug 2026',
            'startDate': '2026-08-01',
            'endDate': '2026-08-31',
            'total': 20,
            'present': 18,
            'absent': 1,
            'late': 1,
            'leave': 0,
            'percentage': 90.0,
          }
        ],
        'yearlyAggregates': [
          {
            'label': '2026',
            'startDate': '2026-01-01',
            'endDate': '2026-12-31',
            'total': 150,
            'present': 140,
            'absent': 5,
            'late': 3,
            'leave': 2,
            'percentage': 93.3,
          }
        ],
      };

      final summary = StudentAttendanceSummaryModel.fromJson(json);
      expect(summary.weeklyAggregates.length, 1);
      expect(summary.weeklyAggregates.first.label, 'Week 34');
      expect(summary.weeklyAggregates.first.percentage, 100.0);
      expect(summary.monthlyAggregates.length, 1);
      expect(summary.monthlyAggregates.first.label, 'Aug 2026');
      expect(summary.yearlyAggregates.length, 1);
      expect(summary.yearlyAggregates.first.label, '2026');
      expect(summary.yearlyAggregates.first.present, 140);
    });

    test('StudentAttendanceProvider fetches data and updates state', () async {
      final mockRepo = MockStudentAttendanceRepo();
      final provider = StudentAttendanceProvider(repo: mockRepo);

      expect(provider.loading, false);
      expect(provider.data, isNull);

      await provider.fetchAttendance();

      expect(provider.loading, false);
      expect(provider.data, isNotNull);
      expect(provider.summary.totalClasses, 50);
      expect(provider.summary.percentage, 96.0);
      expect(provider.history.length, 1);
    });
  });
}
