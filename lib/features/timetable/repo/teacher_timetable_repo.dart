import '../service/teacher_timetable_service.dart';

class TeacherTimetableRepository {
  final TeacherTimetableService _service;

  TeacherTimetableRepository({TeacherTimetableService? service})
      : _service = service ?? TeacherTimetableService();

  Future<TeacherTimetableResult> getTimetable() async {
    return await _service.fetchTimetable();
  }
}
