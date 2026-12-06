import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/date_formatter.dart';
import 'exam_models.dart';

int _parseInt(dynamic val, {int defaultValue = 0}) {
  if (val == null) return defaultValue;
  if (val is num) return val.toInt();
  if (val is String) {
    return int.tryParse(val) ?? (double.tryParse(val)?.toInt() ?? defaultValue);
  }
  return defaultValue;
}

double _parseDouble(dynamic val, {double defaultValue = 0.0}) {
  if (val == null) return defaultValue;
  if (val is num) return val.toDouble();
  if (val is String) {
    return double.tryParse(val) ?? defaultValue;
  }
  return defaultValue;
}

double? _parseNullableDouble(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toDouble();
  if (val is String) {
    return double.tryParse(val);
  }
  return null;
}

String? _resolveImageUrl(dynamic rawUrl) {
  if (rawUrl == null) return null;
  final str = rawUrl.toString().trim();
  if (str.isEmpty) return null;
  if (str.startsWith('http://') || str.startsWith('https://')) {
    return str;
  }
  if (str.startsWith('/')) {
    return '${ApiEndpoints.origin}$str';
  }
  return '${ApiEndpoints.origin}/$str';
}

class StudentProfileInfoModel {
  final String fullName;
  final String? profileImageUrl;
  final String? admissionNumber;
  final String? rollNumber;
  final String className;
  final String? sectionName;
  final String? academicYearName;
  final String? membershipStatus;

  const StudentProfileInfoModel({
    required this.fullName,
    this.profileImageUrl,
    this.admissionNumber,
    this.rollNumber,
    this.className = '',
    this.sectionName,
    this.academicYearName,
    this.membershipStatus,
  });

  String get displayClass => sectionName != null && sectionName!.isNotEmpty
      ? '$className - $sectionName'
      : className;

  factory StudentProfileInfoModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileInfoModel(
      fullName: (json['full_name'] ?? json['name'] ?? 'Student').toString(),
      profileImageUrl: _resolveImageUrl(json['profile_image_url']),
      admissionNumber: json['admission_number']?.toString(),
      rollNumber: (json['roll_number'] ?? json['rollNo'] ?? '').toString(),
      className: (json['class_name'] ?? json['className'] ?? '').toString(),
      sectionName: json['section_name']?.toString(),
      academicYearName: json['academic_year_name']?.toString(),
      membershipStatus: json['membership_status']?.toString() ?? 'ACTIVE',
    );
  }
}

class StudentInstitutionInfoModel {
  final String name;
  final String? institutionCode;
  final String? address;
  final String? officialPhone;
  final String? officialEmail;
  final String? logoUrl;

  const StudentInstitutionInfoModel({
    required this.name,
    this.institutionCode,
    this.address,
    this.officialPhone,
    this.officialEmail,
    this.logoUrl,
  });

  factory StudentInstitutionInfoModel.fromJson(Map<String, dynamic> json) {
    return StudentInstitutionInfoModel(
      name: (json['name'] ?? 'School').toString(),
      institutionCode: json['institution_code']?.toString(),
      address: json['address']?.toString(),
      officialPhone: json['official_phone']?.toString(),
      officialEmail: json['official_email']?.toString(),
      logoUrl: _resolveImageUrl(json['logo_url']),
    );
  }
}

class StudentExamTermModel {
  final String id;
  final String name;
  final String? startDate;
  final String? endDate;
  final String? routinePublishedAt;
  final String? resultPublishedAt;
  final String? status;
  final int routineCount;
  final int publishedResultCount;

  const StudentExamTermModel({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
    this.routinePublishedAt,
    this.resultPublishedAt,
    this.status,
    this.routineCount = 0,
    this.publishedResultCount = 0,
  });

  bool get hasPublishedResults =>
      resultPublishedAt != null || publishedResultCount > 0;

  bool get hasPublishedRoutine =>
      routinePublishedAt != null || routineCount > 0;

  factory StudentExamTermModel.fromJson(Map<String, dynamic> json) {
    return StudentExamTermModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Terminal Exam').toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      routinePublishedAt: json['routine_published_at']?.toString(),
      resultPublishedAt: json['result_published_at']?.toString(),
      status: json['status']?.toString(),
      routineCount: _parseInt(json['routine_count']),
      publishedResultCount: _parseInt(json['published_result_count']),
    );
  }
}

class StudentExamRoutineModel {
  final String id;
  final String examTermId;
  final String termName;
  final String subjectName;
  final String className;
  final String? sectionName;
  final String examDate;
  final String? startTime;
  final String? endTime;
  final String? roomName;
  final String? instructions;

  const StudentExamRoutineModel({
    required this.id,
    required this.examTermId,
    required this.termName,
    required this.subjectName,
    required this.className,
    this.sectionName,
    required this.examDate,
    this.startTime,
    this.endTime,
    this.roomName,
    this.instructions,
  });

  DateTime get date {
    try {
      return DateTime.parse(examDate);
    } catch (_) {
      return DateTime.now();
    }
  }

  String get formattedDate {
    try {
      final parsed = DateTime.parse(examDate);
      return '${DateFormat('dd MMM yyyy (EEE)').format(parsed)} • ${NepaliDateHelper.formatBs(parsed)}';
    } catch (_) {
      return examDate;
    }
  }

  String get formattedAdDate {
    try {
      final parsed = DateTime.parse(examDate);
      return DateFormat('dd MMM yyyy (EEE)').format(parsed);
    } catch (_) {
      return examDate;
    }
  }

  String get formattedBsDate {
    try {
      final parsed = DateTime.parse(examDate);
      return NepaliDateHelper.formatBs(parsed);
    } catch (_) {
      return '';
    }
  }

  String get formattedTime {
    final start = startTime ?? '';
    final end = endTime ?? '';
    if (start.isEmpty && end.isEmpty) return '10:00 AM - 1:00 PM';

    String formatSingle(String raw) {
      if (raw.trim().isEmpty) return '';
      final str = raw.trim();
      if (str.toUpperCase().contains('AM') || str.toUpperCase().contains('PM')) {
        return str;
      }
      try {
        final parts = str.split(':');
        if (parts.isNotEmpty) {
          final hour = int.tryParse(parts[0]);
          final min = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
          if (hour != null) {
            final period = hour >= 12 ? 'PM' : 'AM';
            final h12 = (hour % 12 == 0) ? 12 : (hour % 12);
            final minStr = min.toString().padLeft(2, '0');
            return '$h12:$minStr $period';
          }
        }
      } catch (_) {}
      return str.length > 5 ? str.substring(0, 5) : str;
    }

    final s = formatSingle(start);
    final e = formatSingle(end);
    if (s.isNotEmpty && e.isNotEmpty) return '$s - $e';
    if (s.isNotEmpty) return s;
    if (e.isNotEmpty) return e;
    return '10:00 AM - 1:00 PM';
  }

  String get durationLabel {
    if (startTime == null || endTime == null) return '3 hrs';
    try {
      final sh = int.parse(startTime!.substring(0, 2));
      final sm = int.parse(startTime!.substring(3, 5));
      final eh = int.parse(endTime!.substring(0, 2));
      final em = int.parse(endTime!.substring(3, 5));
      final totalMins = (eh * 60 + em) - (sh * 60 + sm);
      if (totalMins <= 0) return '3 hrs';
      final h = totalMins ~/ 60;
      final m = totalMins % 60;
      return '${h > 0 ? '$h hrs' : ''}${m > 0 ? ' $m mins' : ''}'.trim();
    } catch (_) {
      return '3 hrs';
    }
  }

  factory StudentExamRoutineModel.fromJson(Map<String, dynamic> json) {
    return StudentExamRoutineModel(
      id: (json['id'] ?? '').toString(),
      examTermId: (json['exam_term_id'] ?? '').toString(),
      termName: (json['term_name'] ?? 'Terminal Exam').toString(),
      subjectName: (json['subject_name'] ?? 'Subject').toString(),
      className: (json['class_name'] ?? 'Class').toString(),
      sectionName: json['section_name']?.toString(),
      examDate: (json['exam_date'] ?? '').toString(),
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
      roomName: json['room_name']?.toString(),
      instructions: json['instructions']?.toString(),
    );
  }
}

class StudentExamResultModel {
  final String id;
  final String examId;
  final String examTermId;
  final String termName;
  final String subjectName;
  final double? marksObtained;
  final double? theoryMarksObtained;
  final double? practicalMarksObtained;
  final double totalMarks;
  final double passMarks;
  final String? grade;
  final String? remarks;
  final bool isAbsent;
  final String? publishedAt;
  final String? examDate;

  const StudentExamResultModel({
    required this.id,
    required this.examId,
    required this.examTermId,
    required this.termName,
    required this.subjectName,
    this.marksObtained,
    this.theoryMarksObtained,
    this.practicalMarksObtained,
    this.totalMarks = 100,
    this.passMarks = 40,
    this.grade,
    this.remarks,
    this.isAbsent = false,
    this.publishedAt,
    this.examDate,
  });

  bool get isPassed => !isAbsent && (marksObtained ?? 0) >= passMarks;

  double get percentage =>
      totalMarks > 0 ? ((marksObtained ?? 0) / totalMarks * 100) : 0.0;

  factory StudentExamResultModel.fromJson(Map<String, dynamic> json) {
    return StudentExamResultModel(
      id: (json['id'] ?? '').toString(),
      examId: (json['exam_id'] ?? '').toString(),
      examTermId: (json['exam_term_id'] ?? '').toString(),
      termName: (json['term_name'] ?? 'Terminal Exam').toString(),
      subjectName: (json['subject_name'] ?? 'Subject').toString(),
      marksObtained: _parseNullableDouble(json['marks_obtained']),
      theoryMarksObtained: _parseNullableDouble(json['theory_marks_obtained']),
      practicalMarksObtained: _parseNullableDouble(
        json['practical_marks_obtained'],
      ),
      totalMarks: _parseDouble(json['total_marks'], defaultValue: 100.0),
      passMarks: _parseDouble(json['pass_marks'], defaultValue: 40.0),
      grade: json['grade']?.toString(),
      remarks: json['remarks']?.toString(),
      isAbsent: json['is_absent'] == true || json['is_absent'] == 1,
      publishedAt: json['published_at']?.toString(),
      examDate: json['exam_date']?.toString(),
    );
  }
}

class StudentExamDocumentModel {
  final String id;
  final String
  documentType; // 'ADMIT_CARD', 'MARKSHEET_OLD', 'MARKSHEET_NEW', 'CERTIFICATE'
  final String documentNumber;
  final String generatedAt;
  final String examTermId;
  final String termName;

  const StudentExamDocumentModel({
    required this.id,
    required this.documentType,
    required this.documentNumber,
    required this.generatedAt,
    required this.examTermId,
    required this.termName,
  });

  String get displayTitle {
    switch (documentType.toUpperCase()) {
      case 'ADMIT_CARD':
        return 'Exam Admit Card';
      case 'MARKSHEET_NEW':
      case 'MARKSHEET_OLD':
        return 'Terminal Mark Sheet';
      case 'CERTIFICATE':
        return 'Academic Certificate';
      default:
        return documentType.replaceAll('_', ' ');
    }
  }

  factory StudentExamDocumentModel.fromJson(Map<String, dynamic> json) {
    return StudentExamDocumentModel(
      id: (json['id'] ?? '').toString(),
      documentType: (json['document_type'] ?? 'ADMIT_CARD').toString(),
      documentNumber: (json['document_number'] ?? '').toString(),
      generatedAt: (json['generated_at'] ?? '').toString(),
      examTermId: (json['exam_term_id'] ?? '').toString(),
      termName: (json['term_name'] ?? 'Terminal Exam').toString(),
    );
  }
}

class StudentExamSummaryModel {
  final double totalObtained;
  final double totalFull;
  final double? percentage;
  final double? gpa;
  final String? grade;
  final int resultCount;

  const StudentExamSummaryModel({
    this.totalObtained = 0.0,
    this.totalFull = 0.0,
    this.percentage,
    this.gpa,
    this.grade,
    this.resultCount = 0,
  });

  factory StudentExamSummaryModel.fromJson(Map<String, dynamic> json) {
    return StudentExamSummaryModel(
      totalObtained: _parseDouble(json['totalObtained']),
      totalFull: _parseDouble(json['totalFull']),
      percentage: _parseNullableDouble(json['percentage']),
      gpa: _parseNullableDouble(json['gpa']),
      grade: json['grade']?.toString(),
      resultCount: _parseInt(json['resultCount']),
    );
  }
}

class StudentExamPayloadModel {
  final StudentProfileInfoModel? student;
  final StudentInstitutionInfoModel? institution;
  final List<StudentExamTermModel> terms;
  final List<StudentExamRoutineModel> routines;
  final List<StudentExamResultModel> results;
  final List<ExamGradeScaleModel> gradeScales;
  final StudentExamSummaryModel summary;
  final List<StudentExamDocumentModel> documents;

  const StudentExamPayloadModel({
    this.student,
    this.institution,
    this.terms = const [],
    this.routines = const [],
    this.results = const [],
    this.gradeScales = const [],
    this.summary = const StudentExamSummaryModel(),
    this.documents = const [],
  });

  factory StudentExamPayloadModel.fromJson(Map<String, dynamic> json) {
    final termsList = json['terms'] is List
        ? (json['terms'] as List)
              .whereType<Map>()
              .map(
                (e) =>
                    StudentExamTermModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
        : <StudentExamTermModel>[];

    final routinesList = json['routines'] is List
        ? (json['routines'] as List)
              .whereType<Map>()
              .map(
                (e) => StudentExamRoutineModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : <StudentExamRoutineModel>[];

    final resultsList = json['results'] is List
        ? (json['results'] as List)
              .whereType<Map>()
              .map(
                (e) => StudentExamResultModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : <StudentExamResultModel>[];

    final gradeScalesList = json['gradeScales'] is List
        ? (json['gradeScales'] as List)
              .whereType<Map>()
              .map(
                (e) =>
                    ExamGradeScaleModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
        : <ExamGradeScaleModel>[];

    final documentsList = json['documents'] is List
        ? (json['documents'] as List)
              .whereType<Map>()
              .map(
                (e) => StudentExamDocumentModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : <StudentExamDocumentModel>[];

    final summaryJson = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : <String, dynamic>{};

    return StudentExamPayloadModel(
      student: json['student'] is Map
          ? StudentProfileInfoModel.fromJson(
              Map<String, dynamic>.from(json['student'] as Map),
            )
          : null,
      institution: json['institution'] is Map
          ? StudentInstitutionInfoModel.fromJson(
              Map<String, dynamic>.from(json['institution'] as Map),
            )
          : null,
      terms: termsList,
      routines: routinesList,
      results: resultsList,
      gradeScales: gradeScalesList,
      summary: StudentExamSummaryModel.fromJson(summaryJson),
      documents: documentsList,
    );
  }
}
