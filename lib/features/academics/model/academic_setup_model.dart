class ProgramModel {
  final String id;
  final String name;
  final String? code;
  final int? durationYears;
  final int? totalSemesters;
  final String? status;
  final String? courseType; // 'Yearly' or 'Semester'
  final String? shift;
  final String? levelName;

  const ProgramModel({
    required this.id,
    required this.name,
    this.code,
    this.durationYears,
    this.totalSemesters,
    this.status,
    this.courseType,
    this.shift,
    this.levelName,
  });

  bool get isSemesterBased => courseType?.toLowerCase() == 'semester';

  factory ProgramModel.fromJson(Map<String, dynamic> json) {
    return ProgramModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Program').toString(),
      code: json['code']?.toString(),
      durationYears: json['duration_years'] is int
          ? json['duration_years'] as int
          : int.tryParse(json['duration_years']?.toString() ?? ''),
      totalSemesters: json['total_semesters'] is int
          ? json['total_semesters'] as int
          : int.tryParse(json['total_semesters']?.toString() ?? ''),
      status: json['status']?.toString(),
      courseType: json['course_type']?.toString(),
      shift: json['shift']?.toString(),
      levelName: json['level_name']?.toString(),
    );
  }
}

class AcademicClassModel {
  final String id;
  final String? programId;
  final String name;
  final String? code;
  final int? yearNumber;
  final int? semesterNumber;
  final String? status;
  final int studentCount;
  final String? programName;
  final String? courseType;

  const AcademicClassModel({
    required this.id,
    this.programId,
    required this.name,
    this.code,
    this.yearNumber,
    this.semesterNumber,
    this.status,
    this.studentCount = 0,
    this.programName,
    this.courseType,
  });

  String get displayName {
    if (programName != null && programName!.isNotEmpty) {
      if (semesterNumber != null) {
        return '$name ($programName - Sem $semesterNumber)';
      }
      return '$name ($programName)';
    }
    return name;
  }

  factory AcademicClassModel.fromJson(Map<String, dynamic> json) {
    return AcademicClassModel(
      id: (json['id'] ?? '').toString(),
      programId: json['program_id']?.toString(),
      name: (json['name'] ?? 'Class').toString(),
      code: json['code']?.toString(),
      yearNumber: json['year_number'] is int
          ? json['year_number'] as int
          : int.tryParse(json['year_number']?.toString() ?? ''),
      semesterNumber: json['semester_number'] is int
          ? json['semester_number'] as int
          : int.tryParse(json['semester_number']?.toString() ?? ''),
      status: json['status']?.toString(),
      studentCount: json['student_count'] is int
          ? json['student_count'] as int
          : int.tryParse(json['student_count']?.toString() ?? '0') ?? 0,
      programName: json['program_name']?.toString(),
      courseType: json['course_type']?.toString(),
    );
  }
}

class SectionModel {
  final String id;
  final String classId;
  final String name;
  final int? capacity;
  final String? shift;
  final String? status;
  final String? className;

  const SectionModel({
    required this.id,
    required this.classId,
    required this.name,
    this.capacity,
    this.shift,
    this.status,
    this.className,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: (json['id'] ?? '').toString(),
      classId: (json['class_id'] ?? '').toString(),
      name: (json['name'] ?? 'A').toString(),
      capacity: json['capacity'] is int
          ? json['capacity'] as int
          : int.tryParse(json['capacity']?.toString() ?? ''),
      shift: json['shift']?.toString(),
      status: json['status']?.toString(),
      className: json['class_name']?.toString(),
    );
  }
}

class SubjectModel {
  final String id;
  final String name;
  final String? code;
  final String? status;
  final List<String> classIds;

  const SubjectModel({
    required this.id,
    required this.name,
    this.code,
    this.status,
    this.classIds = const [],
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Subject').toString(),
      code: json['code']?.toString(),
      status: json['status']?.toString(),
      classIds: json['class_ids'] is List
          ? (json['class_ids'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }
}

class AcademicYearModel {
  final String id;
  final String name;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;
  final String? status;

  const AcademicYearModel({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
    this.status,
  });

  factory AcademicYearModel.fromJson(Map<String, dynamic> json) {
    return AcademicYearModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      isCurrent: json['is_current'] == true,
      status: json['status']?.toString(),
    );
  }
}

class AcademicSetupModel {
  final List<ProgramModel> programs;
  final List<AcademicClassModel> classes;
  final List<SectionModel> sections;
  final List<SubjectModel> subjects;
  final List<AcademicYearModel> academicYears;

  const AcademicSetupModel({
    this.programs = const [],
    this.classes = const [],
    this.sections = const [],
    this.subjects = const [],
    this.academicYears = const [],
  });

  factory AcademicSetupModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
    return AcademicSetupModel(
      programs: data['programs'] is List
          ? (data['programs'] as List).map((e) => ProgramModel.fromJson(e as Map<String, dynamic>)).toList()
          : const [],
      classes: data['classes'] is List
          ? (data['classes'] as List).map((e) => AcademicClassModel.fromJson(e as Map<String, dynamic>)).toList()
          : const [],
      sections: data['sections'] is List
          ? (data['sections'] as List).map((e) => SectionModel.fromJson(e as Map<String, dynamic>)).toList()
          : const [],
      subjects: data['subjects'] is List
          ? (data['subjects'] as List).map((e) => SubjectModel.fromJson(e as Map<String, dynamic>)).toList()
          : const [],
      academicYears: data['academicYears'] is List
          ? (data['academicYears'] as List).map((e) => AcademicYearModel.fromJson(e as Map<String, dynamic>)).toList()
          : const [],
    );
  }
}
