import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'institution_profile_model.dart';

class StudentProfileModel {
  final String? id;
  final String fullName;
  final String? gender;
  final String? category;
  final String? program;
  final String? className;
  final String? sectionName;
  final String? shiftName;
  final String? academicYearId;
  final String? academicYearName;
  final String? iemisCode;
  final String? rollNumber;
  final String? registrationNumber;
  final String? dob;
  final String? nepaliDob;
  final String? status;
  final bool isActive;
  final String? sourceOfStudent;
  final String? presentDays;
  final String? bloodGroup;
  final String? profileImageUrl;
  final String? contactNo;
  final String? email;
  final String? permanentAddress;
  final String? currentAddress;
  final String? province;
  final String? district;
  final String? city;
  final String? wardNo;
  final String? fatherName;
  final String? fatherContact;
  final String? motherName;
  final String? motherContact;
  final String? guardianName;
  final String? guardianContact;
  final String? transportRoute;
  final String? previousDue;
  final String? institutionId;
  final String? institutionName;
  final InstitutionProfileModel? institution;
  final String? disabilityType;
  final String? motherTongue;
  final bool? hasEcdExperience;
  final String? scholarshipType;

  const StudentProfileModel({
    this.id,
    required this.fullName,
    this.gender,
    this.category,
    this.program,
    this.className,
    this.sectionName,
    this.shiftName,
    this.academicYearId,
    this.academicYearName,
    this.iemisCode,
    this.rollNumber,
    this.registrationNumber,
    this.dob,
    this.nepaliDob,
    this.status,
    this.isActive = true,
    this.sourceOfStudent,
    this.presentDays,
    this.bloodGroup,
    this.profileImageUrl,
    this.contactNo,
    this.email,
    this.permanentAddress,
    this.currentAddress,
    this.province,
    this.district,
    this.city,
    this.wardNo,
    this.fatherName,
    this.fatherContact,
    this.motherName,
    this.motherContact,
    this.guardianName,
    this.guardianContact,
    this.transportRoute,
    this.previousDue,
    this.institutionId,
    this.institutionName,
    this.institution,
    this.disabilityType,
    this.motherTongue,
    this.hasEcdExperience,
    this.scholarshipType,
  });

  /// Helper getters
  String get displayClassSection {
    final parts = <String>[];
    if (className != null && className!.isNotEmpty) parts.add(className!);
    if (sectionName != null && sectionName!.isNotEmpty) {
      parts.add('Section $sectionName');
    }
    if (shiftName != null && shiftName!.isNotEmpty) {
      parts.add(shiftName!);
    }
    return parts.join(' • ');
  }

  String get fullAddress {
    final parts = <String>[];
    if (currentAddress != null && currentAddress!.isNotEmpty) {
      parts.add(currentAddress!);
    }
    if (wardNo != null && wardNo!.isNotEmpty) parts.add('Ward $wardNo');
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (district != null && district!.isNotEmpty) parts.add(district!);
    if (province != null && province!.isNotEmpty) parts.add(province!);
    return parts.isEmpty ? 'N/A' : parts.join(', ');
  }

  String get initials {
    if (fullName.isEmpty) return 'ST';
    final parts = fullName.trim().split(' ');
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Whether this student is in higher secondary (+2: Grade 11/12) or higher education
  /// (Bachelor, Master, Degree), where subject-wise attendance is used.
  /// Students from UKG to Grade 10 have general/daily attendance, NOT subject-wise.
  bool get allowsSubjectWiseAttendance => isHigherEducationClass(
    className: className,
    program: program,
    isCollegeInstitution: institution?.isCollege,
  );

  /// Evaluates whether class/program indicates higher education (+2 or above)
  /// where subject-wise attendance applies vs UKG to 10 class (daily attendance only).
  static bool isHigherEducationClass({
    String? className,
    String? program,
    bool? isCollegeInstitution,
  }) {
    final combined = '${className ?? ''} ${program ?? ''}'.trim().toLowerCase();
    if (combined.isEmpty) {
      return isCollegeInstitution == true;
    }

    // 1. Explicit school level keywords (Playgroup, Nursery, LKG, UKG, etc.) -> NO subject-wise
    final schoolKeywords = [
      'ukg',
      'lkg',
      'nursery',
      'playgroup',
      'play group',
      'pre-kg',
      'pre kg',
      'kg',
      'kindergarten',
      'montessori',
      'primary',
      'basic education',
    ];
    for (final kw in schoolKeywords) {
      if (RegExp('\\b$kw\\b').hasMatch(combined)) {
        return false;
      }
    }

    // 2. Explicit higher education / +2 / university keywords -> YES subject-wise
    final higherEdKeywords = [
      r'\+2',
      'plus two',
      'plus 2',
      'plus-two',
      'bachelor',
      'master',
      'degree',
      'bba',
      'bca',
      'bsc',
      'bbs',
      'bsw',
      'bit',
      'be',
      'b.ed',
      'b.sc',
      'b.ba',
      'b.ca',
      'bhm',
      'mba',
      'mbs',
      'msc',
      'm.ed',
      'm.sc',
      'ma',
      'mca',
      'mphil',
      'phd',
      'diploma',
      'semester',
    ];
    for (final kw in higherEdKeywords) {
      if (RegExp('\\b$kw\\b').hasMatch(combined)) {
        return true;
      }
    }

    // 3. Roman numerals: XI, XII = 11, 12 (+2) vs I..X = 1..10 (School)
    if (RegExp(r'\b(xi|xii)\b').hasMatch(combined)) {
      return true;
    }
    if (RegExp(r'\b(x|ix|viii|vii|vi|v|iv|iii|ii|i)\b').hasMatch(combined)) {
      return false;
    }

    // 4. Numeric class/grade matching (e.g. Class 10, Grade 8, 11, 12, etc.)
    final numberMatches = RegExp(r'\b(\d{1,2})\b').allMatches(combined);
    for (final match in numberMatches) {
      final numStr = match.group(1);
      if (numStr != null) {
        final grade = int.tryParse(numStr);
        if (grade != null) {
          if (grade >= 1 && grade <= 10) {
            // Strictly UKG to 10 class -> NO subject-wise
            return false;
          }
          if (grade >= 11 && grade <= 12) {
            // Strictly +2 (11, 12) -> YES subject-wise
            return true;
          }
        }
      }
    }

    // 5. Fallback if no specific grade number is present:
    if (isCollegeInstitution == true) {
      if (combined == 'regular' ||
          combined == 'general' ||
          combined == 'school' ||
          combined == 'basic') {
        return false;
      }
      return true;
    }

    return false;
  }

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      id:
          json['id']?.toString() ??
          json['userId']?.toString() ??
          json['user_id']?.toString(),
      fullName:
          json['fullName']?.toString() ??
          json['full_name']?.toString() ??
          json['name']?.toString() ??
          'Student',
      gender: json['gender']?.toString(),
      category: json['category']?.toString(),
      program: json['program']?.toString() ?? json['program_name']?.toString(),
      className:
          json['className']?.toString() ?? json['class_name']?.toString(),
      sectionName:
          json['sectionName']?.toString() ?? json['section_name']?.toString(),
      shiftName:
          json['shiftName']?.toString() ?? json['shift_name']?.toString(),
      academicYearId:
          json['academicYearId']?.toString() ??
          json['academic_year_id']?.toString(),
      academicYearName:
          json['academicYearName']?.toString() ??
          json['academic_year_name']?.toString(),
      iemisCode:
          json['iemisCode']?.toString() ?? json['iemis_code']?.toString(),
      rollNumber:
          json['rollNumber']?.toString() ??
          json['roll_number']?.toString() ??
          json['current_roll']?.toString(),
      registrationNumber:
          json['registrationNumber']?.toString() ??
          json['registration_number']?.toString() ??
          json['admission_number']?.toString(),
      dob: json['dob']?.toString(),
      nepaliDob:
          json['nepaliDob']?.toString() ?? json['nepali_dob']?.toString(),
      status:
          json['status']?.toString() ??
          json['user_status']?.toString() ??
          'ACTIVE',
      isActive:
          json['isActive'] == true ||
          json['status'] == 'ACTIVE' ||
          json['user_status'] == 'ACTIVE' ||
          json['enrollment_status'] == 'ACTIVE',
      sourceOfStudent:
          json['sourceOfStudent']?.toString() ??
          json['source_of_student']?.toString(),
      presentDays:
          json['presentDays']?.toString() ?? json['present_days']?.toString(),
      bloodGroup:
          json['bloodGroup']?.toString() ?? json['blood_group']?.toString(),
      profileImageUrl: () {
        final raw =
            json['profileImageUrl']?.toString() ??
            json['profile_image_url']?.toString() ??
            json['avatar_url']?.toString() ??
            json['avatarUrl']?.toString() ??
            json['avatar']?.toString() ??
            json['photoUrl']?.toString() ??
            json['photo_url']?.toString() ??
            json['photo']?.toString() ??
            json['image_url']?.toString() ??
            json['imageUrl']?.toString() ??
            json['image']?.toString();
        final trimmed = raw?.trim();
        if (trimmed != null && trimmed.isNotEmpty) {
          if (!trimmed.startsWith('http')) {
            return '${ApiEndpoints.origin}${trimmed.startsWith('/') ? '' : '/'}$trimmed';
          }
          return trimmed;
        }
        return null;
      }(),
      contactNo:
          json['contactNo']?.toString() ??
          json['phone']?.toString() ??
          json['parent_phone']?.toString(),
      email: json['email']?.toString() ?? json['parent_email']?.toString(),
      permanentAddress:
          json['permanentAddress']?.toString() ??
          json['permanent_address']?.toString(),
      currentAddress:
          json['currentAddress']?.toString() ??
          json['current_address']?.toString(),
      province: json['province']?.toString(),
      district: json['district']?.toString(),
      city: json['city']?.toString() ?? json['municipality']?.toString(),
      wardNo: json['wardNo']?.toString() ?? json['ward_no']?.toString(),
      fatherName:
          json['fatherName']?.toString() ?? json['father_name']?.toString(),
      fatherContact:
          json['fatherContact']?.toString() ??
          json['father_contact']?.toString() ??
          json['parent_phone']?.toString(),
      motherName:
          json['motherName']?.toString() ?? json['mother_name']?.toString(),
      motherContact:
          json['motherContact']?.toString() ??
          json['mother_contact']?.toString(),
      guardianName:
          json['guardianName']?.toString() ?? json['guardian_name']?.toString(),
      guardianContact:
          json['guardianContact']?.toString() ??
          json['guardian_contact']?.toString(),
      transportRoute:
          json['transportRoute']?.toString() ??
          json['transport_route']?.toString(),
      previousDue:
          json['previousDue']?.toString() ?? json['previous_due']?.toString(),
      institutionId:
          json['institutionId']?.toString() ??
          json['institution_id']?.toString(),
      institutionName:
          json['institutionName']?.toString() ??
          json['institution_name']?.toString(),
      institution: json['institution'] is Map<String, dynamic>
          ? InstitutionProfileModel.fromJson(
              json['institution'] as Map<String, dynamic>,
            )
          : null,
      disabilityType:
          json['disabilityType']?.toString() ?? json['disability_type']?.toString(),
      motherTongue:
          json['motherTongue']?.toString() ?? json['mother_tongue']?.toString(),
      hasEcdExperience: json['hasEcdExperience'] == true ||
          json['has_ecd_experience'] == true ||
          json['has_ecd_experience'] == 1,
      scholarshipType:
          json['scholarshipType']?.toString() ?? json['scholarship_type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'gender': gender,
      'category': category,
      'program': program,
      'className': className,
      'sectionName': sectionName,
      'iemisCode': iemisCode,
      'rollNumber': rollNumber,
      'registrationNumber': registrationNumber,
      'dob': dob,
      'nepaliDob': nepaliDob,
      'status': status,
      'isActive': isActive,
      'sourceOfStudent': sourceOfStudent,
      'presentDays': presentDays,
      'bloodGroup': bloodGroup,
      'profileImageUrl': profileImageUrl,
      'contactNo': contactNo,
      'email': email,
      'permanentAddress': permanentAddress,
      'currentAddress': currentAddress,
      'province': province,
      'district': district,
      'city': city,
      'wardNo': wardNo,
      'fatherName': fatherName,
      'fatherContact': fatherContact,
      'motherName': motherName,
      'motherContact': motherContact,
      'guardianName': guardianName,
      'guardianContact': guardianContact,
      'transportRoute': transportRoute,
      'previousDue': previousDue,
      'institutionId': institutionId,
      'institutionName': institutionName,
      'institution': institution?.toJson(),
      'disabilityType': disabilityType,
      'motherTongue': motherTongue,
      'hasEcdExperience': hasEcdExperience,
      'scholarshipType': scholarshipType,
    };
  }

  StudentProfileModel copyWith({
    String? id,
    String? fullName,
    String? gender,
    String? category,
    String? program,
    String? className,
    String? sectionName,
    String? iemisCode,
    String? rollNumber,
    String? registrationNumber,
    String? dob,
    String? nepaliDob,
    String? status,
    bool? isActive,
    String? sourceOfStudent,
    String? presentDays,
    String? bloodGroup,
    String? profileImageUrl,
    String? contactNo,
    String? email,
    String? permanentAddress,
    String? currentAddress,
    String? province,
    String? district,
    String? city,
    String? wardNo,
    String? fatherName,
    String? fatherContact,
    String? motherName,
    String? motherContact,
    String? guardianName,
    String? guardianContact,
    String? transportRoute,
    String? previousDue,
    String? institutionId,
    String? institutionName,
    InstitutionProfileModel? institution,
    String? disabilityType,
    String? motherTongue,
    bool? hasEcdExperience,
    String? scholarshipType,
  }) {
    return StudentProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      gender: gender ?? this.gender,
      category: category ?? this.category,
      program: program ?? this.program,
      className: className ?? this.className,
      sectionName: sectionName ?? this.sectionName,
      iemisCode: iemisCode ?? this.iemisCode,
      rollNumber: rollNumber ?? this.rollNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      dob: dob ?? this.dob,
      nepaliDob: nepaliDob ?? this.nepaliDob,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      sourceOfStudent: sourceOfStudent ?? this.sourceOfStudent,
      presentDays: presentDays ?? this.presentDays,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      contactNo: contactNo ?? this.contactNo,
      email: email ?? this.email,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      currentAddress: currentAddress ?? this.currentAddress,
      province: province ?? this.province,
      district: district ?? this.district,
      city: city ?? this.city,
      wardNo: wardNo ?? this.wardNo,
      fatherName: fatherName ?? this.fatherName,
      fatherContact: fatherContact ?? this.fatherContact,
      motherName: motherName ?? this.motherName,
      motherContact: motherContact ?? this.motherContact,
      guardianName: guardianName ?? this.guardianName,
      guardianContact: guardianContact ?? this.guardianContact,
      transportRoute: transportRoute ?? this.transportRoute,
      previousDue: previousDue ?? this.previousDue,
      institutionId: institutionId ?? this.institutionId,
      institutionName: institutionName ?? this.institutionName,
      institution: institution ?? this.institution,
      disabilityType: disabilityType ?? this.disabilityType,
      motherTongue: motherTongue ?? this.motherTongue,
      hasEcdExperience: hasEcdExperience ?? this.hasEcdExperience,
      scholarshipType: scholarshipType ?? this.scholarshipType,
    );
  }
}
