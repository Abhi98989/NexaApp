import '../model/student_timetable_model.dart';
import '../service/student_timetable_service.dart';

class StudentTimetableRepository {
  final StudentTimetableService _service;

  StudentTimetableRepository({StudentTimetableService? service})
      : _service = service ?? StudentTimetableService();

  Future<StudentTimetableDataModel> getStudentTimetable() async {
    return await _service.fetchStudentTimetable();
  }
}
