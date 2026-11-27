import '../../../../shared/enums/attendance_status.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../../shared/models/notice_model.dart';
import '../../../../shared/models/sample_data.dart';

class DashboardViewModel {
  UserRole role = UserRole.schoolAdmin;
  int selectedIndex = 0;
  final Map<String, AttendanceStatus> attendance = {
    for (final student in SampleData.students)
      student.name: AttendanceStatus.present,
  };
  final List<NoticeModel> notices = List.of(SampleData.notices);
}
