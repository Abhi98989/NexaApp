import 'package:intl/intl.dart';
import 'package:nepali_utils/nepali_utils.dart';
import '../../../../core/utils/date_formatter.dart';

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

String _formatTime12Hour(String? rawTime) {
  if (rawTime == null || rawTime.trim().isEmpty) return '';
  final str = rawTime.trim();
  if (str.toUpperCase().contains('AM') || str.toUpperCase().contains('PM')) {
    return str;
  }
  try {
    final parts = str.split(':');
    if (parts.isNotEmpty) {
      final hour = int.tryParse(parts[0]);
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      if (hour != null) {
        final period = hour >= 12 ? 'PM' : 'AM';
        final h12 = (hour % 12 == 0) ? 12 : (hour % 12);
        final minStr = minute.toString().padLeft(2, '0');
        return '$h12:$minStr $period';
      }
    }
  } catch (_) {}
  return str.length > 5 ? str.substring(0, 5) : str;
}

String _formatTimeRange(String? start, String? end) {
  final s = _formatTime12Hour(start);
  final e = _formatTime12Hour(end);
  if (s.isNotEmpty && e.isNotEmpty) {
    return '$s - $e';
  } else if (s.isNotEmpty) {
    return s;
  } else if (e.isNotEmpty) {
    return e;
  }
  return '10:00 AM - 1:00 PM';
}

String _calculateDuration(String? start, String? end) {
  if (start == null || end == null || start.isEmpty || end.isEmpty) return '3 hrs';
  try {
    final sp = start.split(':');
    final ep = end.split(':');
    if (sp.isNotEmpty && ep.isNotEmpty) {
      final sh = int.tryParse(sp[0]) ?? 0;
      final sm = sp.length > 1 ? (int.tryParse(sp[1]) ?? 0) : 0;
      final eh = int.tryParse(ep[0]) ?? 0;
      final em = ep.length > 1 ? (int.tryParse(ep[1]) ?? 0) : 0;
      final diffMins = (eh * 60 + em) - (sh * 60 + sm);
      if (diffMins > 0) {
        final hours = diffMins ~/ 60;
        final mins = diffMins % 60;
        if (hours > 0 && mins > 0) {
          return '$hours hrs $mins mins';
        } else if (hours > 0) {
          return hours == 1 ? '1 hr' : '$hours hrs';
        } else {
          return '$mins mins';
        }
      }
    }
  } catch (_) {}
  return '3 hrs';
}

class TermItem {
  final String id;
  final String name;
  final bool isLocked;

  const TermItem({
    required this.id,
    required this.name,
    this.isLocked = false,
  });
}

class TeacherExamStatsModel {
  final int routines;
  final int duties;
  final int registers;
  final int pendingSubmissions;

  const TeacherExamStatsModel({
    this.routines = 0,
    this.duties = 0,
    this.registers = 0,
    this.pendingSubmissions = 0,
  });

  factory TeacherExamStatsModel.fromJson(Map<String, dynamic> json) {
    return TeacherExamStatsModel(
      routines: _parseInt(json['routines']),
      duties: _parseInt(json['duties']),
      registers: _parseInt(json['registers']),
      pendingSubmissions: _parseInt(json['pendingSubmissions']),
    );
  }
}

class ExamRoutineModel {
  final String id;
  final String? examTermId;
  final String? termName;
  final bool marksLocked;
  final String subjectName;
  final String className;
  final String? sectionName;
  final DateTime date;
  final String timeRange;
  final String room;
  final String duration;
  final String? instructions;

  ExamRoutineModel({
    required this.id,
    this.examTermId,
    this.termName,
    this.marksLocked = false,
    required this.subjectName,
    required this.className,
    this.sectionName,
    required this.date,
    required this.timeRange,
    required this.room,
    this.duration = '3 hrs',
    this.instructions,
  });

  String get displayClass =>
      sectionName != null && sectionName!.isNotEmpty
          ? '$className - $sectionName'
          : className;

  String get formattedAdDate => NepaliDateHelper.formatAd(date, includeYear: true);
  String get formattedBsDate => NepaliDateHelper.formatBs(date, includeYear: true);
  String get formattedDualDate => NepaliDateHelper.formatDual(date);
  String get bsShort => NepaliDateHelper.formatBsShort(date);
  String get bsDay => NepaliDateHelper.toNepali(date)?.day.toString() ?? '';
  String get bsMonth => NepaliDateHelper.toNepali(date) != null
      ? NepaliDateFormat('MMM', Language.english).format(NepaliDateHelper.toNepali(date)!)
      : '';

  factory ExamRoutineModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = json['exam_date'] != null
          ? DateTime.parse(json['exam_date'].toString())
          : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    final start = json['start_time']?.toString() ?? '';
    final end = json['end_time']?.toString() ?? '';
    final timeStr = _formatTimeRange(start, end);
    final durationStr = (json['duration'] != null && json['duration'].toString().trim().isNotEmpty)
        ? json['duration'].toString()
        : _calculateDuration(start, end);

    return ExamRoutineModel(
      id: (json['id'] ?? '').toString(),
      examTermId: json['exam_term_id']?.toString(),
      termName: json['term_name']?.toString() ?? 'Terminal Examination',
      marksLocked: json['marks_locked'] == true || json['marks_locked'] == 1,
      subjectName: (json['subject_name'] ?? json['subject'] ?? 'Subject').toString(),
      className: (json['class_name'] ?? json['class'] ?? 'Class').toString(),
      sectionName: json['section_name']?.toString(),
      date: parsedDate,
      timeRange: timeStr,
      room: (json['room_name'] ?? json['room'] ?? 'Room').toString(),
      duration: durationStr,
      instructions: json['instructions']?.toString(),
    );
  }
}

class InvigilationDutyModel {
  final String id;
  final String? examTermId;
  final String examName;
  final String subjectName;
  final String className;
  final String? sectionName;
  final DateTime date;
  final String timeRange;
  final String room;
  final String reportingTime;
  final String role;
  final String status; // 'ASSIGNED', 'COMPLETED', 'CANCELLED'
  final int studentCount;
  final String dutyInstructions;
  final bool isDutyConfirmed;
  final bool isAttendanceTaken;

  InvigilationDutyModel({
    required this.id,
    this.examTermId,
    required this.examName,
    required this.subjectName,
    required this.className,
    this.sectionName,
    required this.date,
    required this.timeRange,
    required this.room,
    required this.reportingTime,
    this.role = 'INVIGILATOR',
    required this.status,
    this.studentCount = 30,
    this.dutyInstructions =
        'Ensure all students are seated 15 minutes before the exam begins. Check ID cards and admit cards. Collect mobile phones and electronic devices. Distribute question papers exactly on time.',
    this.isDutyConfirmed = false,
    this.isAttendanceTaken = false,
  });

  bool get isCompleted =>
      status.toUpperCase() == 'COMPLETED' || isAttendanceTaken;

  String get displayClass =>
      sectionName != null && sectionName!.isNotEmpty
          ? '$className - $sectionName'
          : className;

  String get formattedAdDate => NepaliDateHelper.formatAd(date, includeYear: true);
  String get formattedBsDate => NepaliDateHelper.formatBs(date, includeYear: true);
  String get formattedDualDate => '${DateFormat('dd MMM yyyy (EEE)').format(date)} • ${NepaliDateHelper.formatBs(date)}';
  String get bsShort => NepaliDateHelper.formatBsShort(date);
  String get bsDay => NepaliDateHelper.toNepali(date)?.day.toString() ?? '';
  String get bsMonth => NepaliDateHelper.toNepali(date) != null
      ? NepaliDateFormat('MMM', Language.english).format(NepaliDateHelper.toNepali(date)!)
      : '';

  factory InvigilationDutyModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = json['duty_date'] != null
          ? DateTime.parse(json['duty_date'].toString())
          : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    final start = json['start_time']?.toString() ?? '';
    final end = json['end_time']?.toString() ?? '';
    final timeStr = _formatTimeRange(start, end);

    final statusStr = (json['status'] ?? 'ASSIGNED').toString();
    final isDone = statusStr.toUpperCase() == 'COMPLETED';

    return InvigilationDutyModel(
      id: (json['id'] ?? '').toString(),
      examTermId: json['exam_term_id']?.toString(),
      examName: json['term_name']?.toString() ?? 'Terminal Examination',
      subjectName: (json['subject_name'] ?? 'Subject').toString(),
      className: (json['class_name'] ?? 'Class').toString(),
      sectionName: json['section_name']?.toString(),
      date: parsedDate,
      timeRange: timeStr,
      room: (json['room_name'] ?? 'Room').toString(),
      reportingTime: '30 mins before',
      role: (json['role'] ?? 'INVIGILATOR').toString(),
      status: statusStr,
      studentCount: _parseInt(json['student_count'], defaultValue: 30),
      isDutyConfirmed: isDone,
      isAttendanceTaken: isDone,
    );
  }
}

class ApprovalHistoryItem {
  final String status;
  final DateTime date;
  final String? remarks;
  final String? actor;

  ApprovalHistoryItem({
    required this.status,
    required this.date,
    this.remarks,
    this.actor,
  });
}

class AssignedExamModel {
  final String id;
  final String? examTermId;
  final String? academicYearId;
  final String examName;
  final String subjectName;
  final String className;
  final String? sectionName;
  final int totalStudents;
  final int totalMarks;
  final int passMarks;
  final double? theoryMarks;
  final double? practicalMarks;
  final int entryProgress;
  final int submittedCount;
  final int approvedCount;
  final int publishedCount;
  final DateTime submissionDeadline;
  final String status;
  final bool marksLocked;

  // Approval / Review Tracking
  final DateTime? submissionDate;
  final String? adminRemarks;
  final String? correctionMessage;
  final int absentStudentsCount;
  final List<ApprovalHistoryItem>? approvalHistory;

  AssignedExamModel({
    required this.id,
    this.examTermId,
    this.academicYearId,
    required this.examName,
    required this.subjectName,
    required this.className,
    this.sectionName,
    required this.totalStudents,
    required this.totalMarks,
    this.passMarks = 40,
    this.theoryMarks,
    this.practicalMarks,
    required this.entryProgress,
    this.submittedCount = 0,
    this.approvedCount = 0,
    this.publishedCount = 0,
    required this.submissionDeadline,
    required this.status,
    this.marksLocked = false,
    this.submissionDate,
    this.adminRemarks,
    this.correctionMessage,
    this.absentStudentsCount = 0,
    this.approvalHistory,
  });

  String get displayClass =>
      sectionName != null && sectionName!.isNotEmpty
          ? '$className - $sectionName'
          : className;

  double get progressPercentage {
    if (totalStudents == 0) return 0;
    return (entryProgress / totalStudents).clamp(0.0, 1.0);
  }

  factory AssignedExamModel.fromJson(Map<String, dynamic> json) {
    final expected = _parseInt(json['expected_count'], defaultValue: _parseInt(json['total_students'], defaultValue: 30));
    final entered = _parseInt(json['entered_count'], defaultValue: _parseInt(json['entry_progress'], defaultValue: 0));
    final submitted = _parseInt(json['submitted_count'], defaultValue: 0);
    final approved = _parseInt(json['approved_count'], defaultValue: 0);
    final published = _parseInt(json['published_count'], defaultValue: 0);

    String statusStr = 'Not Started';
    if (published > 0) {
      statusStr = 'Published';
    } else if (approved > 0) {
      statusStr = 'Approved';
    } else if (submitted > 0 && submitted >= expected) {
      statusStr = 'Waiting for Approval';
    } else if (entered > 0) {
      statusStr = 'In Progress';
    }

    DateTime deadline;
    try {
      deadline = json['exam_date'] != null
          ? DateTime.parse(json['exam_date'].toString()).add(const Duration(days: 7))
          : DateTime.now().add(const Duration(days: 5));
    } catch (_) {
      deadline = DateTime.now().add(const Duration(days: 5));
    }

    return AssignedExamModel(
      id: (json['id'] ?? '').toString(),
      examTermId: json['exam_term_id']?.toString(),
      academicYearId: json['academic_year_id']?.toString(),
      examName: json['term_name']?.toString() ?? 'Terminal Examination',
      subjectName: (json['subject_name'] ?? 'Subject').toString(),
      className: (json['class_name'] ?? 'Class').toString(),
      sectionName: json['section_name']?.toString(),
      totalStudents: expected,
      totalMarks: _parseInt(json['total_marks'], defaultValue: 100),
      passMarks: _parseInt(json['pass_marks'], defaultValue: 40),
      theoryMarks: _parseNullableDouble(json['theory_marks']),
      practicalMarks: _parseNullableDouble(json['practical_marks']),
      entryProgress: entered,
      submittedCount: submitted,
      approvedCount: approved,
      publishedCount: published,
      submissionDeadline: deadline,
      status: statusStr,
      marksLocked: json['marks_locked'] == true || json['marks_locked'] == 1,
    );
  }
}

class StudentExamMarkModel {
  final String id;
  final String name;
  final String rollNo;
  final String? admissionNumber;
  final String imageUrl;
  final String? resultId;
  double? obtainedMarks;
  double? theoryMarks;
  double? practicalMarks;
  bool isAbsent;
  bool isLate;
  bool isExempted;
  String? grade;
  String? remarks;
  String? status;
  String? rejectionReason;

  StudentExamMarkModel({
    required this.id,
    required this.name,
    required this.rollNo,
    this.admissionNumber,
    required this.imageUrl,
    this.resultId,
    this.obtainedMarks,
    this.theoryMarks,
    this.practicalMarks,
    this.isAbsent = false,
    this.isLate = false,
    this.isExempted = false,
    this.grade,
    this.remarks,
    this.status = 'DRAFT',
    this.rejectionReason,
  });

  factory StudentExamMarkModel.fromJson(Map<String, dynamic> json) {
    return StudentExamMarkModel(
      id: (json['student_id'] ?? json['id'] ?? '').toString(),
      name: (json['student_name'] ?? json['name'] ?? 'Student').toString(),
      rollNo: (json['roll_number'] ?? json['rollNo'] ?? '0').toString(),
      admissionNumber: json['admission_number']?.toString(),
      imageUrl: (json['profile_image_url'] ??
              json['avatar_url'] ??
              'https://ui-avatars.com/api/?name=${json['student_name'] ?? 'S'}&background=10b981&color=fff')
          .toString(),
      resultId: json['result_id']?.toString(),
      obtainedMarks: _parseNullableDouble(json['marks_obtained']),
      theoryMarks: _parseNullableDouble(json['theory_marks_obtained']),
      practicalMarks: _parseNullableDouble(json['practical_marks_obtained']),
      isAbsent: json['is_absent'] == true || json['is_absent'] == 1,
      isLate: false,
      isExempted: false,
      grade: json['grade']?.toString(),
      remarks: json['remarks']?.toString(),
      status: (json['status'] ?? 'DRAFT').toString(),
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': id,
      'marksObtained': isAbsent ? null : obtainedMarks,
      'theoryMarksObtained': isAbsent ? null : theoryMarks,
      'practicalMarksObtained': isAbsent ? null : practicalMarks,
      'isAbsent': isAbsent,
      'grade': grade,
      'remarks': remarks,
    };
  }

  StudentExamMarkModel copyWith({
    String? id,
    String? name,
    String? rollNo,
    String? admissionNumber,
    String? imageUrl,
    String? resultId,
    double? obtainedMarks,
    double? theoryMarks,
    double? practicalMarks,
    bool? isAbsent,
    bool? isLate,
    bool? isExempted,
    String? grade,
    String? remarks,
    String? status,
    String? rejectionReason,
    bool nullifyMarks = false,
  }) {
    return StudentExamMarkModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNo: rollNo ?? this.rollNo,
      admissionNumber: admissionNumber ?? this.admissionNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      resultId: resultId ?? this.resultId,
      obtainedMarks:
          nullifyMarks ? null : (obtainedMarks ?? this.obtainedMarks),
      theoryMarks: nullifyMarks ? null : (theoryMarks ?? this.theoryMarks),
      practicalMarks:
          nullifyMarks ? null : (practicalMarks ?? this.practicalMarks),
      isAbsent: isAbsent ?? this.isAbsent,
      isLate: isLate ?? this.isLate,
      isExempted: isExempted ?? this.isExempted,
      grade: grade ?? this.grade,
      remarks: remarks ?? this.remarks,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}

class ExamGradeScaleModel {
  final String? academicYearId;
  final String grade;
  final double minPercentage;
  final double maxPercentage;
  final double? gradePoint;
  final String? description;

  const ExamGradeScaleModel({
    this.academicYearId,
    required this.grade,
    required this.minPercentage,
    required this.maxPercentage,
    this.gradePoint,
    this.description,
  });

  factory ExamGradeScaleModel.fromJson(Map<String, dynamic> json) {
    return ExamGradeScaleModel(
      academicYearId: json['academic_year_id']?.toString(),
      grade: (json['grade'] ?? '').toString(),
      minPercentage: _parseDouble(json['min_percentage'], defaultValue: 0.0),
      maxPercentage: _parseDouble(json['max_percentage'], defaultValue: 100.0),
      gradePoint: _parseNullableDouble(json['grade_point']),
      description: json['description']?.toString(),
    );
  }
}

class TeacherExamPayloadModel {
  final TeacherExamStatsModel stats;
  final List<ExamRoutineModel> routines;
  final List<InvigilationDutyModel> duties;
  final List<AssignedExamModel> registers;
  final List<ExamGradeScaleModel> gradeScales;
  final Map<String, dynamic>? selectedRegister;
  final List<StudentExamMarkModel> students;

  const TeacherExamPayloadModel({
    this.stats = const TeacherExamStatsModel(),
    this.routines = const [],
    this.duties = const [],
    this.registers = const [],
    this.gradeScales = const [],
    this.selectedRegister,
    this.students = const [],
  });

  factory TeacherExamPayloadModel.fromJson(Map<String, dynamic> json) {
    final statsJson = json['stats'] is Map
        ? Map<String, dynamic>.from(json['stats'] as Map)
        : <String, dynamic>{};

    final routinesList = json['routines'] is List
        ? (json['routines'] as List)
            .whereType<Map>()
            .map((e) => ExamRoutineModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <ExamRoutineModel>[];

    final dutiesList = json['duties'] is List
        ? (json['duties'] as List)
            .whereType<Map>()
            .map((e) => InvigilationDutyModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <InvigilationDutyModel>[];

    final registersList = json['registers'] is List
        ? (json['registers'] as List)
            .whereType<Map>()
            .map((e) => AssignedExamModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <AssignedExamModel>[];

    final gradeScalesList = json['gradeScales'] is List
        ? (json['gradeScales'] as List)
            .whereType<Map>()
            .map((e) => ExamGradeScaleModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <ExamGradeScaleModel>[];

    final studentsList = json['students'] is List
        ? (json['students'] as List)
            .whereType<Map>()
            .map((e) => StudentExamMarkModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <StudentExamMarkModel>[];

    return TeacherExamPayloadModel(
      stats: TeacherExamStatsModel.fromJson(statsJson),
      routines: routinesList,
      duties: dutiesList,
      registers: registersList,
      gradeScales: gradeScalesList,
      selectedRegister: json['selectedRegister'] is Map
          ? Map<String, dynamic>.from(json['selectedRegister'] as Map)
          : null,
      students: studentsList,
    );
  }
}
