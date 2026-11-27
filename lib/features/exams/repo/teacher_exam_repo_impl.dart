import '../model/exam_models.dart';
import '../service/teacher_exam_service.dart';
import 'teacher_exam_repo.dart';

class TeacherExamRepoImpl implements TeacherExamRepo {
  final TeacherExamService _service;

  TeacherExamRepoImpl({TeacherExamService? service})
      : _service = service ?? TeacherExamService();

  @override
  Future<TeacherExamPayloadModel> getTeacherExams({String? examId}) {
    return _service.fetchTeacherExams(examId: examId);
  }

  @override
  Future<bool> saveMarks({
    required String examId,
    required List<Map<String, dynamic>> marks,
    bool submit = false,
  }) {
    return _service.saveMarks(examId: examId, marks: marks, submit: submit);
  }

  @override
  Future<bool> completeGuardDuty(String dutyId) {
    return _service.completeGuardDuty(dutyId);
  }
}
