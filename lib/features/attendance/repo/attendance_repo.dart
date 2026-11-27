import '../model/attendance_assignment_model.dart';
import '../model/attendance_record_model.dart';
import '../model/teacher_checkin_model.dart';

abstract class AttendanceRepo {
  Future<Map<String, List<AttendanceAssignmentModel>>> getTeacherAssignments();

  Future<Map<String, dynamic>> getAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type,
  });

  Future<String?> saveAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type,
    required List<AttendanceRecordModel> records,
  });

  Future<TeacherCheckInDataModel> getTeacherCheckIn();

  Future<Map<String, dynamic>> submitTeacherCheckIn({
    required String action,
    double? latitude,
    double? longitude,
  });
}
