import '../model/exam_models.dart';

abstract class TeacherExamRepo {
  Future<TeacherExamPayloadModel> getTeacherExams({String? examId});
  Future<bool> saveMarks({
    required String examId,
    required List<Map<String, dynamic>> marks,
    bool submit = false,
  });
  Future<bool> completeGuardDuty(String dutyId);
}
