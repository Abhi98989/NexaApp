import '../model/student_attendance_model.dart';

abstract class StudentAttendanceRepo {
  Future<StudentAttendanceDataModel> getStudentAttendance();
}
