import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikshya_nexa/features/attendance/model/student_attendance_model.dart';
import 'package:sikshya_nexa/features/homework/model/homework_model.dart';
import 'package:sikshya_nexa/features/homework/service/student_assignment_service.dart';
import 'package:sikshya_nexa/features/homework/service/student_assignment_storage_service.dart';
import 'package:sikshya_nexa/features/homework/service/student_assignment_sync_service.dart';
import 'package:sikshya_nexa/features/homework/service/homework_service.dart';
import 'package:sikshya_nexa/features/homework/service/teacher_homework_storage_service.dart';
import 'package:sikshya_nexa/features/homework/service/teacher_homework_sync_service.dart';

class MockStudentAssignmentService extends StudentAssignmentService {
  final List<String> submittedIds = [];

  @override
  Future<bool> submitAssignment(
    String assignmentId, {
    String submissionText = '',
    bool isFinal = true,
    List<Map<String, dynamic>> attachments = const [],
  }) async {
    submittedIds.add(assignmentId);
    return true;
  }
}

class MockHomeworkService extends HomeworkService {
  final List<String> createdTitles = [];

  @override
  Future<TeacherHomeworkModel> createAssignment(
    Map<String, dynamic> payload,
  ) async {
    final title = (payload['title'] ?? '').toString();
    createdTitles.add(title);
    return TeacherHomeworkModel(
      id: 'mock-hw-id',
      title: title,
      className: 'Class 10',
      subjectName: 'Mathematics',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Offline Synchronization Suite', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'Attendance models preserve weekly, monthly, and yearly aggregates',
      () {
        final summary = StudentAttendanceSummaryModel(
          totalClasses: 100,
          present: 95,
          weeklyAggregates: [
            const AttendanceAggregateItemModel(
              label: 'Week 1',
              startDate: '2026-09-01',
              total: 5,
              present: 5,
              percentage: 100.0,
            ),
          ],
          monthlyAggregates: [
            const AttendanceAggregateItemModel(
              label: 'September 2026',
              startDate: '2026-09-01',
              total: 22,
              present: 21,
              percentage: 95.5,
            ),
          ],
          yearlyAggregates: [
            const AttendanceAggregateItemModel(
              label: '2026',
              startDate: '2026-01-01',
              total: 100,
              present: 95,
              percentage: 95.0,
            ),
          ],
        );

        expect(summary.weeklyAggregates.length, 1);
        expect(summary.weeklyAggregates.first.percentage, 100.0);
        expect(summary.monthlyAggregates.first.label, 'September 2026');
        expect(summary.yearlyAggregates.first.present, 95);

        final json = summary.toJson();
        expect(json['weekly_aggregates'], isA<List>());
        expect(json['monthly_aggregates'], isA<List>());
        expect(json['yearly_aggregates'], isA<List>());
      },
    );

    test(
      'Student Assignment offline submission queue serializes and deserializes',
      () {
        final submission = OfflineStudentSubmissionModel(
          assignmentId: 'assign-test-101',
          submissionText: 'Completed offline while traveling.',
          isFinal: true,
          attachments: [
            {
              'name': 'solution.pdf',
              'path': '/storage/emulated/0/solution.pdf',
            },
          ],
          submittedAt: DateTime(2026, 9, 21, 10, 0),
          syncStatus: 'PENDING',
        );

        final json = submission.toJson();
        final restored = OfflineStudentSubmissionModel.fromJson(json);

        expect(restored.assignmentId, 'assign-test-101');
        expect(restored.submissionText, 'Completed offline while traveling.');
        expect(restored.isFinal, isTrue);
        expect(restored.attachments.length, 1);
        expect(restored.syncStatus, 'PENDING');
      },
    );

    test(
      'StudentAssignmentSyncService triggers upload and clears queue',
      () async {
        final mockService = MockStudentAssignmentService();
        final storage = StudentAssignmentStorageService();

        // Clear any prior queue state
        final pendingPrior = await storage.getPendingSubmissions();
        for (final p in pendingPrior) {
          await storage.removePendingSubmission(p.assignmentId);
        }

        // Enqueue 2 items
        await storage.enqueueSubmission(
          OfflineStudentSubmissionModel(
            assignmentId: 'assign-sync-1',
            submissionText: 'Answer 1',
            submittedAt: DateTime.now(),
          ),
        );
        await storage.enqueueSubmission(
          OfflineStudentSubmissionModel(
            assignmentId: 'assign-sync-2',
            submissionText: 'Answer 2',
            submittedAt: DateTime.now(),
          ),
        );

        expect(await storage.getPendingSubmissionsCount(), 2);

        final syncService = StudentAssignmentSyncService(
          service: mockService,
          storage: storage,
        );

        final syncedCount = await syncService.syncPendingSubmissions();

        expect(syncedCount, 2);
        expect(
          mockService.submittedIds,
          containsAll(['assign-sync-1', 'assign-sync-2']),
        );
        expect(await storage.getPendingSubmissionsCount(), 0);
      },
    );

    test(
      'Teacher Homework offline creation queue serializes and syncs',
      () async {
        final mockService = MockHomeworkService();
        final storage = TeacherHomeworkStorageService();

        // Clear any prior queue state
        final pendingPrior = await storage.getPendingCreations();
        for (final p in pendingPrior) {
          await storage.removePendingCreation(p.tempId);
        }

        await storage.enqueueCreation(
          OfflineTeacherHomeworkCreationModel(
            tempId: 'temp-hw-1',
            payload: {
              'title': 'Offline Math Worksheet',
              'description': 'Solve exercises 1-10',
              'className': 'Class 10',
              'subjectName': 'Mathematics',
            },
            createdAt: DateTime.now(),
          ),
        );

        expect(await storage.getPendingCreationsCount(), 1);

        final syncService = TeacherHomeworkSyncService(
          service: mockService,
          storage: storage,
        );

        final count = await syncService.syncPendingCreations();

        expect(count, 1);
        expect(mockService.createdTitles, contains('Offline Math Worksheet'));
        expect(await storage.getPendingCreationsCount(), 0);
      },
    );
  });
}
