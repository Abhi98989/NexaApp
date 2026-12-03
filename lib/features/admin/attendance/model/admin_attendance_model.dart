import '../../../../core/constants/api_endpoints.dart';

class AdminTeacherAttendanceSummary {
  final int totalTeachers;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;
  final int pendingCheckInCount;

  const AdminTeacherAttendanceSummary({
    this.totalTeachers = 0,
    this.presentCount = 0,
    this.lateCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.pendingCheckInCount = 0,
  });

  factory AdminTeacherAttendanceSummary.fromJson(Map<String, dynamic> json) {
    int n(dynamic v) => v is int ? v : int.tryParse('${v ?? 0}') ?? 0;
    return AdminTeacherAttendanceSummary(
      totalTeachers: n(json['totalTeachers']),
      presentCount: n(json['presentCount']),
      lateCount: n(json['lateCount']),
      absentCount: n(json['absentCount']),
      leaveCount: n(json['leaveCount']),
      pendingCheckInCount: n(json['pendingCheckInCount']),
    );
  }
}

class AdminTeacherAttendanceItem {
  final String teacherMembershipId;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final String designation;
  final String department;
  final String? attendanceId;
  final String status; // PRESENT, LATE, ABSENT, LEAVE, NOT_CHECKED_IN
  final String? checkInTime;
  final String? checkOutTime;
  final String? remarks;

  const AdminTeacherAttendanceItem({
    required this.teacherMembershipId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.designation,
    required this.department,
    this.attendanceId,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.remarks,
  });

  factory AdminTeacherAttendanceItem.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty || s == 'null') ? null : s;
    }

    final rawAvatar = clean(json['avatarUrl']);
    return AdminTeacherAttendanceItem(
      teacherMembershipId: (json['teacherMembershipId'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      fullName: (json['fullName'] ?? 'Teacher').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      avatarUrl: rawAvatar != null ? ApiEndpoints.resolveUrl(rawAvatar) : null,
      designation: (json['designation'] ?? 'Teacher').toString(),
      department: (json['department'] ?? 'Academic').toString(),
      attendanceId: clean(json['attendanceId']),
      status: (json['status'] ?? 'NOT_CHECKED_IN').toString().toUpperCase(),
      checkInTime: clean(json['checkInTime']),
      checkOutTime: clean(json['checkOutTime']),
      remarks: clean(json['remarks']),
    );
  }
}

class AdminStudentAttendanceRecord {
  final String id;
  final String status;
  final String? reason;
  final String? rollNumber;
  final String studentName;
  final String? className;
  final String? sectionName;
  final String? subjectName;
  final String? attendanceMode;

  const AdminStudentAttendanceRecord({
    required this.id,
    required this.status,
    this.reason,
    this.rollNumber,
    required this.studentName,
    this.className,
    this.sectionName,
    this.subjectName,
    this.attendanceMode,
  });

  factory AdminStudentAttendanceRecord.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty || s == 'null') ? null : s;
    }

    return AdminStudentAttendanceRecord(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? 'PRESENT').toString().toUpperCase(),
      reason: clean(json['reason']),
      rollNumber: clean(json['roll_number']),
      studentName: (json['student_name'] ?? 'Student').toString(),
      className: clean(json['class_name']),
      sectionName: clean(json['section_name']),
      subjectName: clean(json['subject_name']),
      attendanceMode: clean(json['attendance_mode']),
    );
  }
}

class AdminAttendanceClassOption {
  final String id;
  final String name;

  const AdminAttendanceClassOption({required this.id, required this.name});

  factory AdminAttendanceClassOption.fromJson(Map<String, dynamic> json) {
    return AdminAttendanceClassOption(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }
}
