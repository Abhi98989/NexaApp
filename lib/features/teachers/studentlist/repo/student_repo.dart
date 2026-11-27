import '../model/student_model.dart';
import '../service/student_service.dart';

class StudentRepo {
  final StudentService _studentService;

  StudentRepo({StudentService? studentService})
      : _studentService = studentService ?? StudentService();

  Future<TeacherStudentsResponse> fetchTeacherStudents({
    String? classId,
    String? sectionId,
  }) async {
    return _studentService.fetchTeacherStudents(
      classId: classId,
      sectionId: sectionId,
    );
  }

  Future<List<TeacherStudentModel>> getStudentsByClass(String className) async {
    return _studentService.getStudentsByClass(className);
  }
}
