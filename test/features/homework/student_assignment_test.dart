import 'package:flutter_test/flutter_test.dart';
import 'package:sikshya_nexa/features/homework/model/student_assignment_model.dart';
import 'package:sikshya_nexa/features/homework/provider/student_assignment_provider.dart';
import 'package:sikshya_nexa/features/homework/service/student_assignment_service.dart';

class FakeStudentAssignmentService extends StudentAssignmentService {
  final List<StudentAssignmentModel> stubList;

  FakeStudentAssignmentService({this.stubList = const []});

  @override
  Future<List<StudentAssignmentModel>> fetchAssignments() async {
    return stubList;
  }

  @override
  Future<bool> submitAssignment(
    String assignmentId, {
    String submissionText = '',
    bool isFinal = true,
    List<Map<String, dynamic>> attachments = const [],
  }) async {
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Student Assignment Model & Provider Tests', () {
    test(
      'StudentAssignmentModel parses JSON and calculates states correctly',
      () {
        final json = {
          'id': 'st-hw-1',
          'title': 'English Essay - Global Warming',
          'description': 'Write 300 words on environmental conservation',
          'due_date': '2026-08-25T18:00:00.000Z',
          'created_at': '2026-08-10T08:00:00.000Z',
          'assignment_status': 'PUBLISHED',
          'display_status': 'Submitted',
          'total_marks': 20,
          'allow_late_submission': true,
          'class_name': 'Class 8',
          'section_name': 'A',
          'subject_name': 'English',
          'teacher_name': 'Mr. Ramesh',
          'submission_id': 'sub-88',
          'submission_status': 'SUBMITTED',
          'is_completed': false,
          'submission_text': 'Here is my essay draft...',
          'submit_count': 1,
          'attachments': [
            {
              'fileUrl': 'https://example.com/essay_prompt.pdf',
              'fileName': 'essay_prompt.pdf',
              'fileType': 'application/pdf',
              'fileSize': 10240,
            },
          ],
        };

        final model = StudentAssignmentModel.fromJson(json);

        expect(model.id, 'st-hw-1');
        expect(model.title, 'English Essay - Global Warming');
        expect(model.subjectName, 'English');
        expect(model.teacherName, 'Mr. Ramesh');
        expect(model.isSubmitted, true);
        expect(model.isGraded, false);
        expect(model.submitCount, 1);
        expect(model.attachments.length, 1);
        expect(model.attachments.first.fileName, 'essay_prompt.pdf');
      },
    );

    test(
      'StudentAssignmentProvider filters by To-Do, Submitted, and Graded tabs',
      () async {
        final stubAssignments = [
          const StudentAssignmentModel(
            id: '1',
            title: 'Math Homework 1',
            className: 'Class 8',
            subjectName: 'Math',
            teacherName: 'Teacher A',
            displayStatus: 'Pending',
          ),
          const StudentAssignmentModel(
            id: '2',
            title: 'Science Lab 2',
            className: 'Class 8',
            subjectName: 'Science',
            teacherName: 'Teacher B',
            displayStatus: 'Submitted',
            submissionStatus: 'SUBMITTED',
          ),
          const StudentAssignmentModel(
            id: '3',
            title: 'History Notes',
            className: 'Class 8',
            subjectName: 'History',
            teacherName: 'Teacher C',
            displayStatus: 'Graded',
            submissionStatus: 'GRADED',
            isCompleted: true,
          ),
        ];

        final provider = StudentAssignmentProvider(
          service: FakeStudentAssignmentService(stubList: stubAssignments),
        );

        await provider.fetchAssignments();

        expect(provider.totalCount, 3);
        expect(provider.todoCount, 1);
        expect(provider.submittedCount, 1);
        expect(provider.gradedCount, 1);

        // Filter by TODO
        provider.setFilterTab('TODO');
        expect(provider.filteredAssignments.length, 1);
        expect(provider.filteredAssignments.first.title, 'Math Homework 1');

        // Filter by SUBMITTED
        provider.setFilterTab('SUBMITTED');
        expect(provider.filteredAssignments.length, 1);
        expect(provider.filteredAssignments.first.title, 'Science Lab 2');

        // Filter by GRADED
        provider.setFilterTab('GRADED');
        expect(provider.filteredAssignments.length, 1);
        expect(provider.filteredAssignments.first.title, 'History Notes');
      },
    );
  });
}
