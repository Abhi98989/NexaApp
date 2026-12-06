import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
enum AttendanceStatus {
  present,
  absent,
  late,
  leave,
  unmarked;

  String get code {
    switch (this) {
      case AttendanceStatus.present:
        return 'PRESENT';
      case AttendanceStatus.absent:
        return 'ABSENT';
      case AttendanceStatus.late:
        return 'LATE';
      case AttendanceStatus.leave:
        return 'LEAVE';
      case AttendanceStatus.unmarked:
        return '';
    }
  }

  static AttendanceStatus fromString(String? raw) {
    if (raw == null || raw.isEmpty) return AttendanceStatus.unmarked;
    switch (raw.toUpperCase()) {
      case 'PRESENT':
        return AttendanceStatus.present;
      case 'ABSENT':
        return AttendanceStatus.absent;
      case 'LATE':
        return AttendanceStatus.late;
      case 'LEAVE':
      case 'EXCUSED':
      case 'HALF_DAY':
      case 'APPROVED_LEAVE':
        return AttendanceStatus.leave;
      default:
        return AttendanceStatus.unmarked;
    }
  }
}

class AttendanceRecordModel {
  final String studentId;
  final String? userId;
  final String fullName;
  final String? rollNumber;
  final String? avatarUrl;
  final AttendanceStatus status;
  final String? reason;
  final LeaveInfoModel? leaveInfo;

  const AttendanceRecordModel({
    required this.studentId,
    this.userId,
    required this.fullName,
    this.rollNumber,
    this.avatarUrl,
    this.status = AttendanceStatus.unmarked,
    this.reason,
    this.leaveInfo,
  });

  String get initials {
    final parts = fullName
        .trim()
        .split(' ')
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  AttendanceRecordModel copyWith({
    String? studentId,
    String? userId,
    String? fullName,
    String? rollNumber,
    String? avatarUrl,
    AttendanceStatus? status,
    String? reason,
    LeaveInfoModel? leaveInfo,
  }) {
    return AttendanceRecordModel(
      studentId: studentId ?? this.studentId,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      leaveInfo: leaveInfo ?? this.leaveInfo,
    );
  }

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    String? rawAvatarUrl =
        (json['profile_image_url'] ?? json['avatarUrl'] ?? json['avatar'])
            ?.toString();
    if (rawAvatarUrl != null &&
        rawAvatarUrl.isNotEmpty &&
        !rawAvatarUrl.startsWith('http')) {
      rawAvatarUrl = '${ApiEndpoints.origin}$rawAvatarUrl';
    }

    LeaveInfoModel? leave;
    if (json['leave_info'] != null && json['leave_info'] is Map) {
      leave = LeaveInfoModel.fromJson(
        Map<String, dynamic>.from(json['leave_info']),
      );
    }

    return AttendanceRecordModel(
      studentId: (json['student_id'] ?? json['studentId'] ?? json['id'] ?? '')
          .toString(),
      userId: (json['user_id'] ?? json['userId'])?.toString(),
      fullName:
          (json['full_name'] ?? json['fullName'] ?? json['name'] ?? 'Student')
              .toString(),
      rollNumber: (json['roll_number'] ?? json['rollNumber'] ?? json['roll_no'])
          ?.toString(),
      avatarUrl: rawAvatarUrl,
      status: AttendanceStatus.fromString(json['status']?.toString()),
      reason: (json['reason'] ?? json['remarks'])?.toString(),
      leaveInfo: leave,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      if (userId != null) 'user_id': userId,
      'full_name': fullName,
      'roll_number': rollNumber,
      'status': status.code,
      'reason': reason ?? '',
    };
  }
}

class LeaveInfoModel {
  final String id;
  final String leaveType;
  final String? reason;

  const LeaveInfoModel({
    required this.id,
    required this.leaveType,
    this.reason,
  });

  factory LeaveInfoModel.fromJson(Map<String, dynamic> json) {
    return LeaveInfoModel(
      id: (json['id'] ?? json['leave_id'] ?? '').toString(),
      leaveType: (json['leave_type'] ?? json['leaveType'] ?? 'General')
          .toString(),
      reason: json['reason']?.toString(),
    );
  }
}
