import '../../../core/constants/api_endpoints.dart';
import '../../../shared/enums/user_role.dart';
import 'institution_profile_model.dart';

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double? _asDouble(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

String? resolveNetworkUrl(dynamic rawUrl) {
  final resolved = ApiEndpoints.resolveUrl(rawUrl?.toString());
  return resolved.isEmpty ? null : resolved;
}

/// Unified profile model that works for all roles (teacher, student, admin, parent).
/// Contains base user details, role-specific teacher details, and complete school details.
class UserProfile {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String accountType;
  final String status;
  final String? institutionId;

  // School / Institution Full Details
  final InstitutionProfileModel? institution;
  final String? institutionName;
  final String? institutionAddress;
  final String? institutionLogo;
  final String? schoolCode;
  final String? schoolType;
  final String? schoolOfficialEmail;
  final String? schoolOfficialPhone;
  final String? schoolAddress;
  final String? schoolRegion;
  final String? schoolDistrict;
  final String? schoolCity;
  final String? schoolWard;
  final String? schoolRegNumber;
  final String? schoolPanNumber;
  final String? schoolEstablishedYear;

  // Teacher / Staff Details
  final String? title;
  final String? employeeId;
  final String? department;
  final String? designation;
  final String? qualification;
  final String? specialization;
  final String? employmentType;
  final String? joinedDate;

  // Personal Details
  final String? gender;
  final String? dob;
  final String? bloodGroup;
  final String? maritalStatus;
  final String? nationality;
  final String? language;
  final String? address;
  final String? permanentAddress;
  final String? alternatePhone;
  final String? province;
  final String? district;
  final String? municipality;
  final String? wardNo;

  // Teaching Assignments & Stats
  final String? classTeacherOf;
  final String? subjectsTaught;
  final int? totalClasses;
  final int? totalStudents;
  final double? attendanceCompletion;
  final int? assignmentsCreated;
  final int? experienceYears;
  final int? weeklyPeriods;
  final int? pendingTasks;

  // Documents
  final String? certificatesUrl;
  final String? cvUrl;
  final String? idDocUrl;

  final List<ProfileClassAssignment> assignedClasses;
  final List<ProfileSubject> subjects;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    this.phone,
    this.avatarUrl,
    required this.accountType,
    this.status = 'ACTIVE',
    this.institutionId,
    this.institution,
    this.institutionName,
    this.institutionAddress,
    this.institutionLogo,
    this.schoolCode,
    this.schoolType,
    this.schoolOfficialEmail,
    this.schoolOfficialPhone,
    this.schoolAddress,
    this.schoolRegion,
    this.schoolDistrict,
    this.schoolCity,
    this.schoolWard,
    this.schoolRegNumber,
    this.schoolPanNumber,
    this.schoolEstablishedYear,
    this.title,
    this.employeeId,
    this.department,
    this.designation,
    this.qualification,
    this.specialization,
    this.employmentType,
    this.joinedDate,
    this.gender,
    this.dob,
    this.bloodGroup,
    this.maritalStatus,
    this.nationality,
    this.language,
    this.address,
    this.permanentAddress,
    this.alternatePhone,
    this.province,
    this.district,
    this.municipality,
    this.wardNo,
    this.classTeacherOf,
    this.subjectsTaught,
    this.totalClasses,
    this.totalStudents,
    this.attendanceCompletion,
    this.assignmentsCreated,
    this.experienceYears,
    this.weeklyPeriods,
    this.pendingTasks,
    this.certificatesUrl,
    this.cvUrl,
    this.idDocUrl,
    this.assignedClasses = const [],
    this.subjects = const [],
  });

  /// Parse the role using the shared UserRole enum with intelligent fallback.
  UserRole get role {
    if (designation != null &&
        designation!.isNotEmpty &&
        designation != 'N/A') {
      final parsed = UserRole.fromString(designation);
      if (parsed != UserRole.student ||
          designation!.toUpperCase().contains('STUDENT')) {
        return parsed;
      }
    }
    if (title != null && title!.isNotEmpty && title != 'N/A') {
      final parsed = UserRole.fromString(title);
      if (parsed != UserRole.student ||
          title!.toUpperCase().contains('STUDENT')) {
        return parsed;
      }
    }
    if (classTeacherOf != null &&
        classTeacherOf!.isNotEmpty &&
        classTeacherOf != 'N/A') {
      return UserRole.teacher;
    }
    if (subjectsTaught != null &&
        subjectsTaught!.isNotEmpty &&
        subjectsTaught != 'N/A') {
      return UserRole.teacher;
    }
    return UserRole.fromString(accountType);
  }

  /// Whether this user has a verified/active status.
  bool get isVerified => status == 'ACTIVE';

  /// Factory to parse `/auth/profile`, `/teacher/profile`, and `/api/schools/[id]`.
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : null;
    final instData = json['institution'] is Map<String, dynamic>
        ? json['institution'] as Map<String, dynamic>
        : null;

    return UserProfile(
      id: (json['id'] ?? json['userId'] ?? json['user_id'] ?? '').toString(),
      fullName:
          (json['full_name'] ??
                  json['fullName'] ??
                  json['name'] ??
                  json['username'] ??
                  '')
              .toString(),
      username: (json['username'] ?? json['email'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      avatarUrl: resolveNetworkUrl(
        json['avatar_url'] ??
            json['avatarUrl'] ??
            json['photoUrl'] ??
            json['profile_image_url'],
      ),
      accountType:
          (json['account_type'] ??
                  json['accountType'] ??
                  json['role'] ??
                  'TEACHER')
              .toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      institutionId: (json['institution_id'] ?? json['institutionId'])
          ?.toString(),
      institution: instData != null
          ? InstitutionProfileModel.fromJson(instData)
          : null,
      institutionName:
          (json['institution_name'] ??
                  json['institutionName'] ??
                  json['schoolName'] ??
                  json['name'])
              ?.toString(),
      institutionAddress:
          (json['institution_address'] ??
                  json['institutionAddress'] ??
                  json['schoolAddress'] ??
                  json['city'] ??
                  json['address'])
              ?.toString(),
      institutionLogo: resolveNetworkUrl(
        json['institution_logo'] ??
            json['institutionLogo'] ??
            json['logo_url'] ??
            json['logoUrl'],
      ),
      schoolCode: (json['institution_code'] ?? json['schoolCode'])?.toString(),
      schoolType: (json['institution_type'] ?? json['schoolType'])?.toString(),
      schoolOfficialEmail:
          (json['official_email'] ?? json['schoolOfficialEmail'])?.toString(),
      schoolOfficialPhone:
          (json['official_phone'] ?? json['schoolOfficialPhone'])?.toString(),
      schoolAddress:
          (json['schoolAddress'] ?? json['streetAddress'] ?? json['address'])
              ?.toString(),
      schoolRegion: (json['region'] ?? json['schoolRegion'])?.toString(),
      schoolDistrict: (json['district'] ?? json['schoolDistrict'])?.toString(),
      schoolCity: (json['city'] ?? json['schoolCity'])?.toString(),
      schoolWard: (json['ward'] ?? json['ward_no'] ?? json['schoolWard'])
          ?.toString(),
      schoolRegNumber: (json['registration_number'] ?? json['schoolRegNumber'])
          ?.toString(),
      schoolPanNumber: (json['pan_vat_number'] ?? json['schoolPanNumber'])
          ?.toString(),
      schoolEstablishedYear:
          (json['established_year'] ?? json['schoolEstablishedYear'])
              ?.toString(),
      title: (json['designation'] ?? json['role'] ?? json['title'])?.toString(),
      employeeId:
          (json['empId'] ??
                  json['employee_id'] ??
                  json['employeeId'] ??
                  json['employee_code'])
              ?.toString(),
      department: (json['department'] ?? 'Academic')?.toString(),
      designation: (json['designation'] ?? json['role'])?.toString(),
      qualification: json['qualification']?.toString(),
      specialization: json['specialization']?.toString(),
      employmentType: (json['employment_type'] ?? json['employmentType'])
          ?.toString(),
      joinedDate:
          (json['joinDate'] ??
                  json['join_date'] ??
                  json['joined_date'] ??
                  json['joinedDate'] ??
                  json['created_at'])
              ?.toString(),
      gender: json['gender']?.toString(),
      dob: (json['dob'] ?? json['date_of_birth'])?.toString(),
      bloodGroup: (json['bloodGroup'] ?? json['blood_group'])?.toString(),
      maritalStatus: (json['maritalStatus'] ?? json['marital_status'])
          ?.toString(),
      nationality: json['nationality']?.toString(),
      language: (json['language'] ?? json['languages'])?.toString(),
      address: (json['address'] ?? json['current_address'])?.toString(),
      permanentAddress: (json['permanentAddress'] ?? json['permanent_address'])
          ?.toString(),
      alternatePhone: (json['alternatePhone'] ?? json['alternate_phone'])
          ?.toString(),
      province: json['province']?.toString(),
      district: json['district']?.toString(),
      municipality: json['municipality']?.toString(),
      wardNo: (json['wardNo'] ?? json['ward_no'])?.toString(),
      classTeacherOf:
          (json['classTeacherOf'] ?? json['class_teacher_of'] ?? json['grades'])
              ?.toString(),
      subjectsTaught: (json['subjectsTaught'] ?? json['subjects_taught'])
          ?.toString(),
      totalClasses: stats != null
          ? _asInt(stats['assignedClasses'])
          : _asInt(json['total_classes']),
      totalStudents: _asInt(json['total_students']),
      attendanceCompletion: stats != null && stats['attendanceRate'] != null
          ? (_asDouble(stats['attendanceRate']) ?? 0) / 100
          : _asDouble(json['attendance_completion']),
      assignmentsCreated: _asInt(json['assignments_created']),
      experienceYears: stats != null ? _asInt(stats['experienceYears']) : null,
      weeklyPeriods: stats != null ? _asInt(stats['weeklyPeriods']) : null,
      pendingTasks: stats != null ? _asInt(stats['pendingTasks']) : null,
      certificatesUrl: resolveNetworkUrl(
        json['certificatesUrl'] ?? json['certificates_url'],
      ),
      cvUrl: resolveNetworkUrl(json['cvUrl'] ?? json['cv_url']),
      idDocUrl: resolveNetworkUrl(json['idDocUrl'] ?? json['id_doc_url']),
      assignedClasses: json['assigned_classes'] is List
          ? (json['assigned_classes'] as List)
                .map(
                  (e) => ProfileClassAssignment.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList()
          : const [],
      subjects: json['subjects'] is List
          ? (json['subjects'] as List)
                .map((e) => ProfileSubject.fromJson(e as Map<String, dynamic>))
                .toList()
          : const [],
    );
  }

  /// Complete serialization for local caching and session hydration.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'fullName': fullName,
      'username': username,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'avatarUrl': avatarUrl,
      'account_type': accountType,
      'accountType': accountType,
      'role': role.label.toUpperCase(),
      'status': status,
      'institution_id': institutionId,
      'institutionId': institutionId,
      'institution_name': institutionName,
      'institutionName': institutionName,
      'institution_address': institutionAddress,
      'institution_logo': institutionLogo,
      'school_code': schoolCode,
      'title': title,
      'employee_id': employeeId,
      'department': department,
      'designation': designation,
      'qualification': qualification,
      'specialization': specialization,
      'employment_type': employmentType,
      'joined_date': joinedDate,
      'gender': gender,
      'dob': dob,
      'blood_group': bloodGroup,
      'class_teacher_of': classTeacherOf,
      'subjects_taught': subjectsTaught,
      if (institution != null)
        'institution': {
          'institutionId': institutionId,
          'institutionName': institutionName,
          'roleCode': accountType,
          'roleName': designation ?? title ?? (role == UserRole.teacher ? 'Teacher' : 'Staff'),
        },
    };
  }

  /// Immutable copy helper for local state updates or merging teacher/school data.
  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? title,
    String? status,
    String? institutionId,
    InstitutionProfileModel? institution,
    String? institutionName,
    String? institutionAddress,
    String? institutionLogo,
    String? schoolCode,
    String? schoolType,
    String? schoolOfficialEmail,
    String? schoolOfficialPhone,
    String? schoolAddress,
    String? schoolRegion,
    String? schoolDistrict,
    String? schoolCity,
    String? schoolWard,
    String? schoolRegNumber,
    String? schoolPanNumber,
    String? schoolEstablishedYear,
    String? employeeId,
    String? department,
    String? designation,
    String? qualification,
    String? specialization,
    String? employmentType,
    String? joinedDate,
    String? gender,
    String? dob,
    String? bloodGroup,
    String? maritalStatus,
    String? nationality,
    String? language,
    String? address,
    String? permanentAddress,
    String? alternatePhone,
    String? classTeacherOf,
    String? subjectsTaught,
    int? totalClasses,
    int? totalStudents,
    double? attendanceCompletion,
    int? assignmentsCreated,
    int? experienceYears,
    int? weeklyPeriods,
    int? pendingTasks,
    String? certificatesUrl,
    String? cvUrl,
    String? idDocUrl,
    List<ProfileClassAssignment>? assignedClasses,
    List<ProfileSubject>? subjects,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      username: username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      accountType: accountType,
      status: status ?? this.status,
      institutionId: institutionId ?? this.institutionId,
      institution: institution ?? this.institution,
      institutionName: institutionName ?? this.institutionName,
      institutionAddress: institutionAddress ?? this.institutionAddress,
      institutionLogo: institutionLogo ?? this.institutionLogo,
      schoolCode: schoolCode ?? this.schoolCode,
      schoolType: schoolType ?? this.schoolType,
      schoolOfficialEmail: schoolOfficialEmail ?? this.schoolOfficialEmail,
      schoolOfficialPhone: schoolOfficialPhone ?? this.schoolOfficialPhone,
      schoolAddress: schoolAddress ?? this.schoolAddress,
      schoolRegion: schoolRegion ?? this.schoolRegion,
      schoolDistrict: schoolDistrict ?? this.schoolDistrict,
      schoolCity: schoolCity ?? this.schoolCity,
      schoolWard: schoolWard ?? this.schoolWard,
      schoolRegNumber: schoolRegNumber ?? this.schoolRegNumber,
      schoolPanNumber: schoolPanNumber ?? this.schoolPanNumber,
      schoolEstablishedYear:
          schoolEstablishedYear ?? this.schoolEstablishedYear,
      title: title ?? this.title,
      employeeId: employeeId ?? this.employeeId,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      qualification: qualification ?? this.qualification,
      specialization: specialization ?? this.specialization,
      employmentType: employmentType ?? this.employmentType,
      joinedDate: joinedDate ?? this.joinedDate,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      nationality: nationality ?? this.nationality,
      language: language ?? this.language,
      address: address ?? this.address,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      province: province,
      district: district,
      municipality: municipality,
      wardNo: wardNo,
      classTeacherOf: classTeacherOf ?? this.classTeacherOf,
      subjectsTaught: subjectsTaught ?? this.subjectsTaught,
      totalClasses: totalClasses ?? this.totalClasses,
      totalStudents: totalStudents ?? this.totalStudents,
      attendanceCompletion: attendanceCompletion ?? this.attendanceCompletion,
      assignmentsCreated: assignmentsCreated ?? this.assignmentsCreated,
      experienceYears: experienceYears ?? this.experienceYears,
      weeklyPeriods: weeklyPeriods ?? this.weeklyPeriods,
      pendingTasks: pendingTasks ?? this.pendingTasks,
      certificatesUrl: certificatesUrl ?? this.certificatesUrl,
      cvUrl: cvUrl ?? this.cvUrl,
      idDocUrl: idDocUrl ?? this.idDocUrl,
      assignedClasses: assignedClasses ?? this.assignedClasses,
      subjects: subjects ?? this.subjects,
    );
  }
}

class ProfileClassAssignment {
  final String className;
  final String subject;
  final int studentCount;
  final String iconType;

  const ProfileClassAssignment({
    required this.className,
    required this.subject,
    required this.studentCount,
    required this.iconType,
  });

  factory ProfileClassAssignment.fromJson(Map<String, dynamic> json) {
    return ProfileClassAssignment(
      className: (json['class_name'] ?? json['className'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      studentCount:
          _asInt(json['student_count'] ?? json['studentCount']) ?? 0,
      iconType: (json['icon_type'] ?? json['iconType'] ?? 'default').toString(),
    );
  }
}

class ProfileSubject {
  final String name;
  final List<String> classes;

  const ProfileSubject({required this.name, required this.classes});

  factory ProfileSubject.fromJson(Map<String, dynamic> json) {
    return ProfileSubject(
      name: (json['name'] ?? '').toString(),
      classes: json['classes'] is List
          ? (json['classes'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }
}
