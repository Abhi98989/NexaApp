import '../model/student_progress_model.dart';
import '../service/student_progress_service.dart';

class StudentProgressRepo {
  final StudentProgressService _service;

  StudentProgressRepo({StudentProgressService? service})
      : _service = service ?? StudentProgressService();

  Future<StudentProgressDataModel> getStudentProgress() async {
    return await _service.fetchStudentProgress();
  }
}
