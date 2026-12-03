import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/t_http_helper.dart';
import '../../../shared/enums/user_role.dart';
import '../model/institution_profile_model.dart';
import '../model/profile_model.dart';
import '../model/student_profile_model.dart';

class ProfileService {
  final THttpHelper _httpHelper;

  ProfileService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetch the authenticated user's profile.
  /// First calls GET /auth/profile, and if the user is a teacher, also calls GET /teacher/profile
  /// to fetch full academic, personal, and teaching assignment details.
  Future<UserProfile> getUserProfile() async {
    final response = await _httpHelper.get(ApiEndpoints.profile);

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      Map<String, dynamic> profileData = {};
      if (resData is Map<String, dynamic>) {
        profileData = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
      }

      final storedRoleCode =
          (await _httpHelper.storage.getData('roleCode'))?.toString().toUpperCase();
      if ((profileData['role_code'] == null ||
              profileData['role_code'].toString().isEmpty) &&
          storedRoleCode != null &&
          storedRoleCode.isNotEmpty &&
          storedRoleCode != 'INSTITUTION_USER') {
        profileData = {...profileData, 'role_code': storedRoleCode};
      }
      var userProfile = UserProfile.fromJson(profileData);

      final resolvedRole = UserRole.fromString(
        profileData['role_code'] ?? storedRoleCode ?? userProfile.accountType,
      );

      final isStudent = resolvedRole == UserRole.student;
      final isTeacher = resolvedRole == UserRole.teacher;

      if (isTeacher) {
        // Attempt to load rich teacher profile if user is a teacher
        try {
          final teacherRes = await _httpHelper.get(ApiEndpoints.teacherProfile);
          if (teacherRes.isSuccess && teacherRes.data != null) {
            final teacherJson = teacherRes.data is Map<String, dynamic>
                ? (teacherRes.data['data'] is Map<String, dynamic>
                      ? teacherRes.data['data'] as Map<String, dynamic>
                      : teacherRes.data as Map<String, dynamic>)
                : <String, dynamic>{};

            if (teacherJson.isNotEmpty) {
              final teacherProfile = UserProfile.fromJson(teacherJson);
              userProfile = userProfile.copyWith(
                fullName: teacherProfile.fullName.isNotEmpty
                    ? teacherProfile.fullName
                    : userProfile.fullName,
                avatarUrl: teacherProfile.avatarUrl ?? userProfile.avatarUrl,
                title: teacherProfile.title ?? userProfile.title,
                employeeId: teacherProfile.employeeId ?? userProfile.employeeId,
                department: teacherProfile.department ?? userProfile.department,
                designation:
                    teacherProfile.designation ?? userProfile.designation,
                qualification:
                    teacherProfile.qualification ?? userProfile.qualification,
                specialization:
                    teacherProfile.specialization ?? userProfile.specialization,
                employmentType:
                    teacherProfile.employmentType ?? userProfile.employmentType,
                joinedDate: teacherProfile.joinedDate ?? userProfile.joinedDate,
                gender: teacherProfile.gender ?? userProfile.gender,
                dob: teacherProfile.dob ?? userProfile.dob,
                bloodGroup: teacherProfile.bloodGroup ?? userProfile.bloodGroup,
                maritalStatus:
                    teacherProfile.maritalStatus ?? userProfile.maritalStatus,
                nationality:
                    teacherProfile.nationality ?? userProfile.nationality,
                language: teacherProfile.language ?? userProfile.language,
                address: teacherProfile.address ?? userProfile.address,
                permanentAddress:
                    teacherProfile.permanentAddress ??
                    userProfile.permanentAddress,
                alternatePhone:
                    teacherProfile.alternatePhone ?? userProfile.alternatePhone,
                classTeacherOf:
                    teacherProfile.classTeacherOf ?? userProfile.classTeacherOf,
                subjectsTaught:
                    teacherProfile.subjectsTaught ?? userProfile.subjectsTaught,
                totalClasses:
                    teacherProfile.totalClasses ?? userProfile.totalClasses,
                totalStudents:
                    teacherProfile.totalStudents ?? userProfile.totalStudents,
                attendanceCompletion:
                    teacherProfile.attendanceCompletion ??
                    userProfile.attendanceCompletion,
                assignmentsCreated:
                    teacherProfile.assignmentsCreated ??
                    userProfile.assignmentsCreated,
                experienceYears:
                    teacherProfile.experienceYears ?? userProfile.experienceYears,
                weeklyPeriods:
                    teacherProfile.weeklyPeriods ?? userProfile.weeklyPeriods,
                pendingTasks:
                    teacherProfile.pendingTasks ?? userProfile.pendingTasks,
              );
            }
          }
        } catch (_) {
          // Teacher endpoint not applicable or failed; return base profile
        }
      } else if (isStudent) {
        // Attempt to load rich student profile
        try {
          final studentRes = await _httpHelper.get(ApiEndpoints.studentProfile);
          if (studentRes.isSuccess && studentRes.data != null) {
            final studentJson = studentRes.data is Map<String, dynamic>
                ? (studentRes.data['data'] is Map<String, dynamic>
                      ? studentRes.data['data'] as Map<String, dynamic>
                      : studentRes.data as Map<String, dynamic>)
                : <String, dynamic>{};

            if (studentJson.isNotEmpty) {
              userProfile = userProfile.copyWith(
                fullName: studentJson['fullName']?.toString().isNotEmpty == true
                    ? studentJson['fullName'].toString()
                    : userProfile.fullName,
                avatarUrl: resolveNetworkUrl(studentJson['profileImage'] ??
                        studentJson['profile_image_url'] ??
                        studentJson['avatarUrl']) ??
                    userProfile.avatarUrl,
                designation:
                    'Class ${studentJson['className'] ?? ''} ${studentJson['sectionName'] ?? ''}'
                        .trim(),
                title: 'Roll No: ${studentJson['rollNumber'] ?? ''}'.trim(),
                department: studentJson['program']?.toString(),
                gender: studentJson['gender']?.toString() ?? userProfile.gender,
                bloodGroup:
                    studentJson['bloodGroup']?.toString() ?? userProfile.bloodGroup,
                address:
                    studentJson['currentAddress']?.toString() ?? userProfile.address,
                permanentAddress:
                    studentJson['permanentAddress']?.toString() ??
                        userProfile.permanentAddress,
                alternatePhone:
                    studentJson['parentPhone']?.toString() ??
                        userProfile.alternatePhone,
              );
            }
          }
        } catch (_) {
          // Student endpoint not applicable or failed
        }
      }

      final storedSchoolName = await _httpHelper.storage.getData(
        'institutionName',
      );
      final storedSchoolId = await _httpHelper.storage.getData('institutionId');
      final instId = userProfile.institutionId ?? storedSchoolId;

      if (storedSchoolName != null && storedSchoolName.isNotEmpty) {
        userProfile = userProfile.copyWith(
          institutionName: userProfile.institutionName ?? storedSchoolName,
          institutionId: instId,
        );
      }

      if (instId != null && instId.isNotEmpty) {
        try {
          final schoolRes = await _httpHelper.get(
            ApiEndpoints.schoolDetails(instId),
          );
          if (schoolRes.isSuccess && schoolRes.data != null) {
            final schoolData = schoolRes.data is Map<String, dynamic>
                ? (schoolRes.data['data'] is Map<String, dynamic>
                      ? schoolRes.data['data'] as Map<String, dynamic>
                      : schoolRes.data as Map<String, dynamic>)
                : <String, dynamic>{};

            if (schoolData.isNotEmpty) {
              final instModel = InstitutionProfileModel.fromJson(schoolData);
              final cityOrAddress =
                  (schoolData['city'] ?? schoolData['address'])?.toString();
              userProfile = userProfile.copyWith(
                institution: instModel,
                institutionName:
                    instModel.name.isNotEmpty ? instModel.name : userProfile.institutionName,
                institutionAddress:
                    cityOrAddress ?? userProfile.institutionAddress,
                institutionLogo: instModel.logoUrl ?? userProfile.institutionLogo,
                schoolCode: instModel.institutionCode,
                schoolType: instModel.institutionType,
                schoolOfficialEmail: instModel.officialEmail,
                schoolOfficialPhone: instModel.officialPhone,
                schoolAddress: instModel.address,
                schoolRegion: instModel.region,
                schoolDistrict: instModel.district,
                schoolCity: instModel.city,
                schoolWard: instModel.ward,
                schoolRegNumber: instModel.registrationNumber,
                schoolPanNumber: instModel.panVatNumber,
                schoolEstablishedYear: instModel.establishedYear,
              );
            }
          }
        } catch (_) {
          // Fallback to cached school name
        }
      }

      return userProfile;
    }

    throw Exception(response.error ?? 'Failed to load profile.');
  }

  /// Update the authenticated user's profile via PATCH /auth/profile.
  Future<UserProfile> updateProfile({
    required String fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    final response = await _httpHelper.request(
      ApiEndpoints.profile,
      method: 'PATCH',
      data: {
        'full_name': fullName,
        ...?phone != null ? {'phone': phone} : null,
        ...?avatarUrl != null ? {'avatar_url': avatarUrl} : null,
      },
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        final profileData = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
        return UserProfile.fromJson(profileData);
      }
      throw Exception('Unexpected profile update response format.');
    }

    throw Exception(response.error ?? 'Failed to update profile.');
  }

  /// Fetch student-specific profile details including institution info.
  Future<StudentProfileModel> getStudentProfile() async {
    final response = await _httpHelper.get(ApiEndpoints.studentProfile);
    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      Map<String, dynamic> studentData = {};
      if (resData is Map<String, dynamic>) {
        studentData = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
      }

      var studentModel = StudentProfileModel.fromJson(studentData);

      final storedSchoolName =
          await _httpHelper.storage.getData('institutionName');
      final storedSchoolId = await _httpHelper.storage.getData('institutionId');
      final instId = studentModel.institutionId ?? storedSchoolId;

      if (instId != null && instId.isNotEmpty) {
        try {
          final schoolRes =
              await _httpHelper.get(ApiEndpoints.schoolDetails(instId));
          if (schoolRes.isSuccess && schoolRes.data != null) {
            final schoolData = schoolRes.data is Map<String, dynamic>
                ? (schoolRes.data['data'] is Map<String, dynamic>
                      ? schoolRes.data['data'] as Map<String, dynamic>
                      : schoolRes.data as Map<String, dynamic>)
                : <String, dynamic>{};

            if (schoolData.isNotEmpty) {
              final instModel = InstitutionProfileModel.fromJson(schoolData);
              studentModel = studentModel.copyWith(
                institution: instModel,
                institutionName: instModel.name.isNotEmpty
                    ? instModel.name
                    : studentModel.institutionName,
                institutionId: instId,
              );
            }
          }
        } catch (_) {
          // School details fallback
        }
      } else if (storedSchoolName != null && storedSchoolName.isNotEmpty) {
        studentModel = studentModel.copyWith(
          institutionName: storedSchoolName,
        );
      }

      return studentModel;
    }

    throw Exception(response.error ?? 'Failed to load student profile.');
  }
}
