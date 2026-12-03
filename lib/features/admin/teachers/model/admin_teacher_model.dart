import '../../../../core/constants/api_endpoints.dart';

/// Summary row returned by `GET /school-admin/teachers`.
class AdminTeacherSummary {
  final String userId;
  final String membershipId;
  final String username;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final String status;
  final String roleCode;
  final String roleName;
  final String? department;
  final String? designation;
  final String? employeeCode;
  final String? classTeacherOf;
  final String? subjectsTaught;

  const AdminTeacherSummary({
    required this.userId,
    required this.membershipId,
    required this.username,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.status,
    required this.roleCode,
    required this.roleName,
    this.department,
    this.designation,
    this.employeeCode,
    this.classTeacherOf,
    this.subjectsTaught,
  });

  factory AdminTeacherSummary.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty || s == 'null') ? null : s;
    }

    final rawAvatar = clean(json['profile_image_url'] ?? json['avatar_url']);
    return AdminTeacherSummary(
      userId: (json['user_id'] ?? json['id'] ?? '').toString(),
      membershipId: (json['membership_id'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['name'] ?? 'Unknown').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      avatarUrl: rawAvatar != null ? ApiEndpoints.resolveUrl(rawAvatar) : null,
      status: (json['status'] ?? 'ACTIVE').toString().toUpperCase(),
      roleCode: (json['role_code'] ?? 'TEACHER').toString().toUpperCase(),
      roleName: (json['role_name'] ?? 'Teacher').toString(),
      department: clean(json['department']),
      designation: clean(json['designation']),
      employeeCode: clean(json['employee_code']),
      classTeacherOf: clean(json['class_teacher_of']),
      subjectsTaught: clean(json['subjects_taught']),
    );
  }

  String get displayTitle => designation ?? roleName;
  bool get isActive => status == 'ACTIVE';
}

/// Full profile returned by `GET /school-admin/teachers/:id`.
class AdminTeacherDetail {
  final String id;
  final String name;
  final String username;
  final String? photoUrl;
  final String role;
  final String roleCode;
  final String roleName;
  final String status;
  final String empId;
  final String department;
  final String email;
  final String phone;
  final String alternatePhone;
  final String gender;
  final String dob;
  final String bloodGroup;
  final String maritalStatus;
  final String nationality;
  final String language;
  final String address;
  final String permanentAddress;
  final String province;
  final String district;
  final String municipality;
  final String wardNo;
  final String qualification;
  final String specialization;
  final String joinDate;
  final String employmentType;
  final String citizenshipNo;
  final String salary;
  final String classTeacherOf;
  final String subjectsTaught;
  final int assignedClassesCount;
  final int subjectsTaughtCount;
  final int experienceYears;

  const AdminTeacherDetail({
    required this.id,
    required this.name,
    required this.username,
    this.photoUrl,
    required this.role,
    required this.roleCode,
    required this.roleName,
    required this.status,
    required this.empId,
    required this.department,
    required this.email,
    required this.phone,
    required this.alternatePhone,
    required this.gender,
    required this.dob,
    required this.bloodGroup,
    required this.maritalStatus,
    required this.nationality,
    required this.language,
    required this.address,
    required this.permanentAddress,
    required this.province,
    required this.district,
    required this.municipality,
    required this.wardNo,
    required this.qualification,
    required this.specialization,
    required this.joinDate,
    required this.employmentType,
    required this.citizenshipNo,
    required this.salary,
    required this.classTeacherOf,
    required this.subjectsTaught,
    required this.assignedClassesCount,
    required this.subjectsTaughtCount,
    required this.experienceYears,
  });

  factory AdminTeacherDetail.fromJson(Map<String, dynamic> json) {
    String str(dynamic v, [String fallback = 'N/A']) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty || s == 'null') ? fallback : s;
    }

    int parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '0') ?? 0;

    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawPhoto = json['photoUrl']?.toString().trim();
    final resolvedPhoto =
        (rawPhoto != null && rawPhoto.isNotEmpty && rawPhoto != 'null')
        ? ApiEndpoints.resolveUrl(rawPhoto)
        : null;

    return AdminTeacherDetail(
      id: str(json['id'], ''),
      name: str(json['name'], 'Unknown'),
      username: str(json['username']),
      photoUrl: resolvedPhoto,
      role: str(json['role'], 'Teacher'),
      roleCode: str(json['roleCode'], 'TEACHER').toUpperCase(),
      roleName: str(json['roleName'], 'Teacher'),
      status: str(json['status'], 'ACTIVE').toUpperCase(),
      empId: str(json['empId']),
      department: str(json['department'], 'Academic'),
      email: str(json['email']),
      phone: str(json['phone']),
      alternatePhone: str(json['alternatePhone']),
      gender: str(json['gender']),
      dob: str(json['dob']),
      bloodGroup: str(json['bloodGroup']),
      maritalStatus: str(json['maritalStatus']),
      nationality: str(json['nationality']),
      language: str(json['language']),
      address: str(json['address']),
      permanentAddress: str(json['permanentAddress']),
      province: str(json['province']),
      district: str(json['district']),
      municipality: str(json['municipality']),
      wardNo: str(json['wardNo']),
      qualification: str(json['qualification']),
      specialization: str(json['specialization']),
      joinDate: str(json['joinDate']),
      employmentType: str(json['employmentType']),
      citizenshipNo: str(json['citizenshipNo']),
      salary: str(json['salary']),
      classTeacherOf: str(json['classTeacherOf']),
      subjectsTaught: str(json['subjectsTaught']),
      assignedClassesCount: parseInt(stats['assignedClasses']),
      subjectsTaughtCount: parseInt(stats['subjectsTaught']),
      experienceYears: parseInt(stats['experienceYears']),
    );
  }

  bool get isActive => status == 'ACTIVE';

  String get formattedLocation {
    final parts = [
      if (wardNo != 'N/A') 'Ward $wardNo',
      if (municipality != 'N/A') municipality,
      if (district != 'N/A') district,
      if (province != 'N/A') province,
    ];
    return parts.isEmpty ? 'N/A' : parts.join(', ');
  }
}
