class LibraryMemberModel {
  final String membershipId;
  final String userId;
  final String fullName;
  final String? email;
  final String? phone;
  final String roleCode;
  final String roleName;
  final String? admissionNumber;
  final String? rollNumber;
  final String? className;
  final String? sectionName;
  final String? employeeCode;
  final String? department;
  final int activeLoansCount;
  final bool isStaff;

  const LibraryMemberModel({
    required this.membershipId,
    required this.userId,
    required this.fullName,
    this.email,
    this.phone,
    required this.roleCode,
    required this.roleName,
    this.admissionNumber,
    this.rollNumber,
    this.className,
    this.sectionName,
    this.employeeCode,
    this.department,
    this.activeLoansCount = 0,
    this.isStaff = false,
  });

  String get subtitle {
    if (isStaff) {
      final parts = <String>[];
      if (employeeCode != null && employeeCode!.isNotEmpty) {
        parts.add('Code: $employeeCode');
      }
      if (department != null && department!.isNotEmpty) {
        parts.add(department!);
      }
      return parts.isNotEmpty ? parts.join(' · ') : roleName;
    } else {
      final parts = <String>[];
      if (className != null && className!.isNotEmpty) {
        parts.add('$className ${sectionName ?? ''}'.trim());
      }
      if (rollNumber != null && rollNumber!.isNotEmpty) {
        parts.add('Roll: $rollNumber');
      }
      if (admissionNumber != null && admissionNumber!.isNotEmpty) {
        parts.add('Adm: $admissionNumber');
      }
      return parts.isNotEmpty ? parts.join(' · ') : 'Student';
    }
  }

  factory LibraryMemberModel.fromJson(Map<String, dynamic> json) {
    return LibraryMemberModel(
      membershipId: json['membership_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? json['name']?.toString() ?? 'Unknown Member',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      roleCode: json['role_code']?.toString() ?? 'STUDENT',
      roleName: json['role_name']?.toString() ?? 'Student',
      admissionNumber: json['admission_number']?.toString(),
      rollNumber: json['roll_number']?.toString(),
      className: json['class_name']?.toString(),
      sectionName: json['section_name']?.toString(),
      employeeCode: json['employee_code']?.toString(),
      department: json['department']?.toString(),
      activeLoansCount: int.tryParse(json['active_loans_count']?.toString() ?? '0') ?? 0,
      isStaff: json['is_staff'] == true ||
          json['role_code']?.toString().toUpperCase() != 'STUDENT',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'membership_id': membershipId,
      'user_id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role_code': roleCode,
      'role_name': roleName,
      'admission_number': admissionNumber,
      'roll_number': rollNumber,
      'class_name': className,
      'section_name': sectionName,
      'employee_code': employeeCode,
      'department': department,
      'active_loans_count': activeLoansCount,
      'is_staff': isStaff,
    };
  }
}
