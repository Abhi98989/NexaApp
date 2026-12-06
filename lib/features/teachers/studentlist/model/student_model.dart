import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
class AssignedClassModel {
  final String id;
  final String name;

  const AssignedClassModel({required this.id, required this.name});

  factory AssignedClassModel.fromJson(Map<String, dynamic> json) {
    return AssignedClassModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class AssignedSectionModel {
  final String id;
  final String name;
  final String classId;

  const AssignedSectionModel({
    required this.id,
    required this.name,
    required this.classId,
  });

  factory AssignedSectionModel.fromJson(Map<String, dynamic> json) {
    return AssignedSectionModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      classId: json['class_id']?.toString() ?? '',
    );
  }
}

class TeacherStudentModel {
  final String id;
  final String name;
  final String rollNumber;
  final String className;
  final String sectionName;
  final String classId;
  final String sectionId;
  final String avatarUrl;
  final double attendancePercentage; // e.g. 0.95 for 95%
  final String parentName;
  final String parentPhone;
  final String email;
  final String phone;

  // Mother info
  final String motherName;
  final String motherPhone;
  final String motherOccupation;

  // Father info
  final String fatherName;
  final String fatherOccupation;

  // Address
  final String permanentAddress;
  final String temporaryAddress;

  // Extra student details
  final int age;
  final String dateOfBirth;
  final String bloodGroup;
  final String gender;
  final String admissionNumber;
  final String enrollmentStatus;
  final String userStatus;

  const TeacherStudentModel({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.className,
    this.sectionName = '',
    this.classId = '',
    this.sectionId = '',
    required this.avatarUrl,
    required this.attendancePercentage,
    required this.parentName,
    required this.parentPhone,
    required this.email,
    this.phone = '',
    this.motherName = '',
    this.motherPhone = '',
    this.motherOccupation = '',
    this.fatherName = '',
    this.fatherOccupation = '',
    this.permanentAddress = '',
    this.temporaryAddress = '',
    this.age = 0,
    this.dateOfBirth = '',
    this.bloodGroup = '',
    this.gender = '',
    this.admissionNumber = '',
    this.enrollmentStatus = 'ACTIVE',
    this.userStatus = 'ACTIVE',
  });

  factory TeacherStudentModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawAvatar = json['profile_image_url'] ??
        json['avatar_url'] ??
        json['avatarUrl'] ??
        json['avatar'] ??
        json['photo_url'] ??
        json['photoUrl'] ??
        json['photo'] ??
        json['image_url'] ??
        json['imageUrl'] ??
        json['image'] ??
        json['profile_image'] ??
        (json['user'] is Map
            ? (json['user']['profile_image_url'] ??
                json['user']['avatar_url'] ??
                json['user']['avatar'] ??
                json['user']['photo_url'] ??
                json['user']['photo'] ??
                json['user']['image'])
            : null) ??
        '';
    String avatar = rawAvatar.toString().trim();
    if (avatar.isNotEmpty && !avatar.startsWith('http')) {
      if (!avatar.startsWith('/')) avatar = '/$avatar';
      avatar = '${ApiEndpoints.origin}$avatar';
    }

    final father = json['father_name']?.toString() ?? '';
    final mother = json['mother_name']?.toString() ?? '';
    final parent = father.isNotEmpty
        ? father
        : (mother.isNotEmpty ? mother : 'Parent');
    final pPhone =
        json['parent_phone']?.toString() ?? json['phone']?.toString() ?? '';

    return TeacherStudentModel(
      id: json['id']?.toString() ?? '',
      name:
          json['full_name']?.toString() ??
          json['name']?.toString() ??
          'Student',
      rollNumber: json['roll_number']?.toString() ?? '-',
      className: json['class_name']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? '',
      classId: json['class_id']?.toString() ?? '',
      sectionId: json['section_id']?.toString() ?? '',
      avatarUrl: avatar,
      attendancePercentage: (json['attendance_percentage'] is num)
          ? (json['attendance_percentage'] as num).toDouble()
          : 0.95,
      parentName: parent,
      parentPhone: pPhone,
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      motherName: mother,
      motherPhone: json['mother_phone']?.toString() ?? '',
      motherOccupation: json['mother_occupation']?.toString() ?? '',
      fatherName: father,
      fatherOccupation: json['father_occupation']?.toString() ?? '',
      permanentAddress: json['permanent_address']?.toString() ?? '',
      temporaryAddress: json['temporary_address']?.toString() ?? '',
      age: json['age'] is int ? json['age'] : 0,
      dateOfBirth: json['date_of_birth']?.toString() ?? '',
      bloodGroup: json['blood_group']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      admissionNumber: json['admission_number']?.toString() ?? '',
      enrollmentStatus: json['enrollment_status']?.toString() ?? 'ACTIVE',
      userStatus: json['user_status']?.toString() ?? 'ACTIVE',
    );
  }

  String get classSectionDisplay {
    if (className.isEmpty) return '';
    if (sectionName.isEmpty) return className;
    return '$className - $sectionName';
  }
}
