import 'package:flutter_test/flutter_test.dart';
import 'package:sikshya_nexa/features/homework/model/homework_model.dart';
import 'package:sikshya_nexa/features/homework/provider/homework_provider.dart';
import 'package:sikshya_nexa/features/homework/service/homework_service.dart';

class FakeHomeworkService extends HomeworkService {
  final List<TeacherHomeworkModel> stubAssignments;
  final List<TeacherAssignmentOptionModel> stubOptions;
  final List<TeacherSubmissionModel> stubSubmissions;

  FakeHomeworkService({
    this.stubAssignments = const [],
    this.stubOptions = const [],
    this.stubSubmissions = const [],
  });

  @override
  Future<TeacherAssignmentsResponseModel> fetchAssignmentsAndOptions() async {
    return TeacherAssignmentsResponseModel(
      assignments: stubAssignments,
      options: stubOptions,
    );
  }

  @override
  Future<TeacherHomeworkModel> createAssignment(
    Map<String, dynamic> payload,
  ) async {
    return TeacherHomeworkModel(
      id: 'hw-new-1',
      title: payload['title'] ?? 'New Title',
      description: payload['description'] ?? '',
      dueDate: payload['dueDate'],
      status: payload['status'] ?? 'PUBLISHED',
      totalMarks: payload['totalMarks'],
      className: 'Class 9A',
      subjectName: 'Science',
      totalStudents: 30,
      submittedCount: 0,
    );
  }

  @override
  Future<List<TeacherSubmissionModel>> fetchSubmissions(
    String homeworkId,
  ) async {
    return stubSubmissions;
  }

  @override
  Future<bool> gradeSubmission(
    String homeworkId,
    String submissionId, {
    double? obtainedMarks,
    String? remarks,
  }) async {
    return true;
  }

  @override
  Future<bool> archiveAssignment(String id) async {
    return true;
  }

  @override
  Future<bool> deleteAssignment(String id) async {
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Teacher Homework Model & Provider Tests', () {
    test('TeacherHomeworkModel parses JSON correctly', () {
      final json = {
        'id': 'hw-101',
        'title': 'Trigonometry Homework',
        'description': 'Solve exercises 4.1 to 4.3',
        'due_date': '2026-08-20T23:59:00.000Z',
        'status': 'PUBLISHED',
        'total_marks': 50,
        'allow_late_submission': true,
        'late_penalty_percent': 10,
        'max_file_size_mb': 100,
        'allowed_file_types': ['PDF', 'PNG'],
        'class_name': 'Class 10',
        'section_name': 'A',
        'subject_name': 'Mathematics',
        'total_students': 40,
        'submitted_count': 30,
        'late_count': 5,
        'attachments': [
          {
            'fileUrl': 'https://example.com/math.pdf',
            'fileName': 'math.pdf',
            'fileType': 'application/pdf',
            'fileSize': 204800,
          },
        ],
      };

      final model = TeacherHomeworkModel.fromJson(json);

      expect(model.id, 'hw-101');
      expect(model.title, 'Trigonometry Homework');
      expect(model.totalMarks, 50);
      expect(model.className, 'Class 10');
      expect(model.sectionName, 'A');
      expect(model.targetClassDisplay, 'Class 10 (Sec A)');
      expect(model.subjectName, 'Mathematics');
      expect(model.totalStudents, 40);
      expect(model.submittedCount, 30);
      expect(model.submissionRate, 0.75);
      expect(model.attachments.length, 1);
      expect(model.attachments.first.fileName, 'math.pdf');
    });

    test(
      'TeacherAssignmentOptionModel parses JSON and generates displayName',
      () {
        final json = {
          'teacher_assignment_id': 'ta-1',
          'class_id': 'c-1',
          'class_name': 'Class 8',
          'section_id': 'sec-1',
          'section_name': 'B',
          'subject_id': 'sub-1',
          'subject_name': 'Social Studies',
          'can_create_homework': true,
        };

        final option = TeacherAssignmentOptionModel.fromJson(json);

        expect(option.teacherAssignmentId, 'ta-1');
        expect(option.className, 'Class 8');
        expect(option.sectionName, 'B');
        expect(option.subjectName, 'Social Studies');
        expect(option.displayName, 'Class 8 (Sec B) • Social Studies');
      },
    );

    test('TeacherSubmissionModel parses and identifies submission state', () {
      final json = {
        'student_id': 'st-1',
        'student_name': 'Ankit Sharma',
        'roll_number': '14',
        'submission_id': 'sub-99',
        'submission_text': 'Completed all 10 questions.',
        'status': 'SUBMITTED',
        'is_completed': false,
        'submitted_at': '2026-08-13T10:00:00.000Z',
        'display_status': 'Submitted',
      };

      final sub = TeacherSubmissionModel.fromJson(json);

      expect(sub.studentId, 'st-1');
      expect(sub.studentName, 'Ankit Sharma');
      expect(sub.rollNumber, '14');
      expect(sub.isSubmitted, true);
      expect(sub.isCompleted, false);
      expect(sub.displayStatus, 'Submitted');
    });

    test(
      'HomeworkProvider filters and calculates metrics accurately',
      () async {
        final stubAssignments = [
          const TeacherHomeworkModel(
            id: '1',
            title: 'Science Project',
            className: 'Class 9',
            subjectName: 'Science',
            status: 'PUBLISHED',
            totalStudents: 30,
            submittedCount: 20,
          ),
          const TeacherHomeworkModel(
            id: '2',
            title: 'Math Quiz Prep',
            className: 'Class 8',
            subjectName: 'Math',
            status: 'DRAFT',
            totalStudents: 25,
            submittedCount: 0,
          ),
        ];

        final provider = HomeworkProvider(
          service: FakeHomeworkService(stubAssignments: stubAssignments),
        );

        await provider.fetchAssignments();

        expect(provider.totalAssignmentsCount, 2);
        expect(provider.activeCount, 1);
        expect(provider.draftCount, 1);
        expect(provider.totalSubmissionsCount, 20);
        expect(provider.totalStudentsCount, 55);

        // Test status filter
        provider.setFilterStatus('DRAFT');
        expect(provider.filteredAssignments.length, 1);
        expect(provider.filteredAssignments.first.title, 'Math Quiz Prep');

        // Test search filter
        provider.setFilterStatus('ALL');
        provider.setSearchQuery('science');
        expect(provider.filteredAssignments.length, 1);
        expect(provider.filteredAssignments.first.id, '1');
      },
    );

    test(
      'HomeworkProvider.archiveAssignment removes assignment from list',
      () async {
        final stubAssignments = [
          const TeacherHomeworkModel(
            id: 'hw-a1',
            title: 'Archive Test',
            className: 'Class 7',
            subjectName: 'English',
            status: 'PUBLISHED',
            totalStudents: 20,
            submittedCount: 10,
          ),
        ];

        final provider = HomeworkProvider(
          service: FakeHomeworkService(stubAssignments: stubAssignments),
        );

        await provider.fetchAssignments();
        expect(provider.totalAssignmentsCount, 1);

        final success = await provider.archiveAssignment('hw-a1');
        expect(success, true);
        expect(provider.totalAssignmentsCount, 0);
      },
    );

    test(
      'HomeworkProvider.deleteAssignment removes assignment from list',
      () async {
        final stubAssignments = [
          const TeacherHomeworkModel(
            id: 'hw-d1',
            title: 'Delete Test',
            className: 'Class 6',
            subjectName: 'Art',
            status: 'DRAFT',
            totalStudents: 15,
            submittedCount: 0,
          ),
          const TeacherHomeworkModel(
            id: 'hw-d2',
            title: 'Keep This',
            className: 'Class 6',
            subjectName: 'Music',
            status: 'PUBLISHED',
            totalStudents: 15,
            submittedCount: 5,
          ),
        ];

        final provider = HomeworkProvider(
          service: FakeHomeworkService(stubAssignments: stubAssignments),
        );

        await provider.fetchAssignments();
        expect(provider.totalAssignmentsCount, 2);

        final success = await provider.deleteAssignment('hw-d1');
        expect(success, true);
        expect(provider.totalAssignmentsCount, 1);
        expect(provider.filteredAssignments.first.title, 'Keep This');
      },
    );
  });
}
