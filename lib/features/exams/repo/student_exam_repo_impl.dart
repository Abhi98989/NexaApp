import '../model/student_exam_models.dart';
import '../service/student_exam_service.dart';
import 'student_exam_repo.dart';

class StudentExamRepoImpl implements StudentExamRepo {
  final StudentExamService _service;

  StudentExamRepoImpl({StudentExamService? service})
      : _service = service ?? StudentExamService();

  @override
  Future<StudentExamPayloadModel> getStudentExams() {
    return _service.fetchStudentExams();
  }

  @override
  Future<List<StudentExamDocumentModel>> getStudentDocuments() {
    return _service.fetchStudentDocuments();
  }

  @override
  Future<Map<String, dynamic>?> getDocumentDetail(
    String termId,
    String documentType,
  ) {
    return _service.fetchDocumentDetail(termId, documentType);
  }
}
