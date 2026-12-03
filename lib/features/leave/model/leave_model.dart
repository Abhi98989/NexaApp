class LeaveModel {
  final String id;
  final String? userId;
  final String? applicantType;
  final String? applicantName;
  final String? className;
  final String? sectionName;
  final String? rollNumber;
  final String? employeeCode;
  final String? department;
  final String? designation;
  final String? applicantAvatar;
  final String reason;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final String status; // PENDING, APPROVED, REJECTED, CANCELLED
  final String leaveType; // Sick Leave, Casual Leave, etc.
  final DateTime appliedOn;
  final String? actionRemarks;
  String? get remarks => actionRemarks;
  bool get isStaff {
    final t = applicantType?.toUpperCase() ?? '';
    return t == 'TEACHER' || t == 'STAFF';
  }
  final String? actionByRole;
  final String? reviewerName;
  final String? attachmentUrl;
  final bool isUrgent;

  LeaveModel({
    required this.id,
    this.userId,
    this.applicantType,
    this.applicantName,
    this.className,
    this.sectionName,
    this.rollNumber,
    this.employeeCode,
    this.department,
    this.designation,
    this.applicantAvatar,
    required this.reason,
    required this.startDate,
    required this.endDate,
    this.totalDays = 1,
    required this.status,
    required this.leaveType,
    required this.appliedOn,
    this.actionRemarks,
    this.actionByRole,
    this.reviewerName,
    this.attachmentUrl,
    this.isUrgent = false,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is DateTime) return val;
      return DateTime.tryParse(val.toString()) ?? DateTime.now();
    }

    return LeaveModel(
      id: (json['id'] ?? '').toString(),
      userId: json['applicant_user_id']?.toString() ?? json['userId']?.toString(),
      applicantType: json['applicant_type']?.toString() ?? json['applicantType']?.toString(),
      applicantName: json['applicant_name']?.toString() ?? json['student_name']?.toString() ?? json['applicantName']?.toString(),
      className: json['class_name']?.toString() ?? json['className']?.toString(),
      sectionName: json['section_name']?.toString() ?? json['sectionName']?.toString(),
      rollNumber: json['roll_number']?.toString() ?? json['rollNumber']?.toString(),
      employeeCode: json['employee_code']?.toString() ?? json['employeeCode']?.toString(),
      department: json['teacher_dept']?.toString() ?? json['department']?.toString(),
      designation: json['teacher_desig']?.toString() ?? json['designation']?.toString(),
      applicantAvatar: json['applicant_avatar']?.toString() ?? json['applicantAvatar']?.toString(),
      reason: (json['reason'] ?? '').toString(),
      startDate: parseDate(json['start_date'] ?? json['startDate']),
      endDate: parseDate(json['end_date'] ?? json['endDate']),
      totalDays: (json['total_days'] ?? json['totalDays'] ?? 1) is int 
          ? (json['total_days'] ?? json['totalDays'] ?? 1) 
          : int.tryParse((json['total_days'] ?? json['totalDays'] ?? 1).toString()) ?? 1,
      status: (json['status'] ?? 'PENDING').toString().toUpperCase(),
      leaveType: (json['leave_type'] ?? json['leaveType'] ?? 'Sick Leave').toString(),
      appliedOn: parseDate(json['created_at'] ?? json['appliedOn']),
      actionRemarks: json['action_remarks']?.toString() ?? json['actionRemarks']?.toString(),
      actionByRole: json['action_by_role']?.toString() ?? json['actionByRole']?.toString(),
      reviewerName: json['reviewer_name']?.toString() ?? json['reviewerName']?.toString(),
      attachmentUrl: json['attachment_url']?.toString() ?? json['attachmentUrl']?.toString(),
      isUrgent: json['is_urgent'] == true || json['isUrgent'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'applicant_user_id': userId,
      'applicant_type': applicantType,
      'applicant_name': applicantName,
      'class_name': className,
      'section_name': sectionName,
      'roll_number': rollNumber,
      'reason': reason,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'total_days': totalDays,
      'status': status,
      'leave_type': leaveType,
      'created_at': appliedOn.toIso8601String(),
      'action_remarks': actionRemarks,
      'action_by_role': actionByRole,
      'reviewer_name': reviewerName,
      'attachment_url': attachmentUrl,
      'is_urgent': isUrgent,
    };
  }
}
