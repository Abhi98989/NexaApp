import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
class TeacherDirectoryItem {
  final String id;
  final String fullName;
  final String profileImageUrl;
  final String email;
  final String phone;
  final String gender;
  final String assignmentType;
  final String subjectName;
  final List<String> subjects;
  final bool isClassTeacherFlag;
  final String className;
  final String sectionName;
  final String roleName;
  final String roleCode;
  final String permanentAddress;
  final String temporaryAddress;

  const TeacherDirectoryItem({
    required this.id,
    required this.fullName,
    required this.profileImageUrl,
    required this.email,
    required this.phone,
    this.gender = '',
    this.assignmentType = '',
    this.subjectName = '',
    this.subjects = const [],
    this.isClassTeacherFlag = false,
    this.className = '',
    this.sectionName = '',
    this.roleName = '',
    this.roleCode = '',
    this.permanentAddress = '',
    this.temporaryAddress = '',
  });

  bool get isClassTeacher =>
      isClassTeacherFlag ||
      assignmentType == 'CLASS_TEACHER' ||
      roleCode == 'CLASS_TEACHER' ||
      roleName.toLowerCase().contains('class teacher');

  bool get isSubjectTeacher =>
      subjects.isNotEmpty ||
      subjectName.isNotEmpty ||
      assignmentType == 'SUBJECT_TEACHER';

  String get roleDisplay {
    final subjectStr = subjects.isNotEmpty ? subjects.join(', ') : subjectName;
    if (isClassTeacher) {
      if (subjectStr.isNotEmpty) {
        return 'Class Teacher • $subjectStr';
      }
      return className.isNotEmpty
          ? 'Class Teacher ($className)'
          : 'Class Teacher';
    }
    if (subjectStr.isNotEmpty) {
      return subjectStr;
    }
    if (roleName.isNotEmpty) {
      return roleName;
    }
    return 'Teacher';
  }

  factory TeacherDirectoryItem.fromJson(Map<String, dynamic> json) {
    final rawAvatar = json['profile_image_url'] ?? json['avatar_url'] ?? '';
    String avatar = rawAvatar.toString();
    if (avatar.isNotEmpty && !avatar.startsWith('http')) {
      if (!avatar.startsWith('/')) avatar = '/$avatar';
      avatar = '${ApiEndpoints.origin}$avatar';
    }

    final rawSubjects = json['subjects'];
    final List<String> parsedSubjects = [];
    if (rawSubjects is List) {
      for (final s in rawSubjects) {
        if (s != null && s.toString().trim().isNotEmpty) {
          parsedSubjects.add(s.toString().trim());
        }
      }
    } else if (json['subject_name'] != null &&
        json['subject_name'].toString().trim().isNotEmpty) {
      parsedSubjects.add(json['subject_name'].toString().trim());
    }

    return TeacherDirectoryItem(
      id: json['id']?.toString() ?? '',
      fullName:
          json['full_name']?.toString() ??
          json['name']?.toString() ??
          'Teacher',
      profileImageUrl: avatar,
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      assignmentType: json['assignment_type']?.toString() ?? '',
      subjectName: json['subject_name']?.toString() ?? '',
      subjects: parsedSubjects,
      isClassTeacherFlag:
          json['is_class_teacher'] == true ||
          json['assignment_type'] == 'CLASS_TEACHER',
      className: json['class_name']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? '',
      roleName: json['role_name']?.toString() ?? '',
      roleCode: json['role_code']?.toString() ?? '',
      permanentAddress: json['permanent_address']?.toString() ?? '',
      temporaryAddress: json['temporary_address']?.toString() ?? '',
    );
  }
}

class StudentTeachersDirectoryResponse {
  final List<TeacherDirectoryItem> myTeachers;
  final List<TeacherDirectoryItem> otherStaff;

  const StudentTeachersDirectoryResponse({
    required this.myTeachers,
    required this.otherStaff,
  });
}
