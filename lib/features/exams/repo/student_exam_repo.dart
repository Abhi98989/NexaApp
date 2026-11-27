import '../model/student_exam_models.dart';

abstract class StudentExamRepo {
  Future<StudentExamPayloadModel> getStudentExams();
  Future<List<StudentExamDocumentModel>> getStudentDocuments();
  Future<Map<String, dynamic>?> getDocumentDetail(
    String termId,
    String documentType,
  );
}
