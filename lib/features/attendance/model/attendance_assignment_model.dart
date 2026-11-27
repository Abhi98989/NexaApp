class AttendanceAssignmentModel {
  final String assignmentId;
  final String assignmentType; // 'CLASS_TEACHER' or 'SUBJECT_TEACHER'
  final String classId;
  final String? sectionId;
  final String? subjectId;
  final String className;
  final int? yearNumber;
  final String? sectionName;
  final String? subjectName;
  final bool canEdit;

  const AttendanceAssignmentModel({
    required this.assignmentId,
    required this.assignmentType,
    required this.classId,
    this.sectionId,
    this.subjectId,
    required this.className,
    this.yearNumber,
    this.sectionName,
    this.subjectName,
    this.canEdit = true,
  });

  bool get isClassTeacher => assignmentType == 'CLASS_TEACHER';
  bool get isSubjectTeacher => assignmentType == 'SUBJECT_TEACHER';

  int get classGradeNumber {
    if (yearNumber != null && yearNumber! > 0) return yearNumber!;
    final match = RegExp(r'\d+').firstMatch(className);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    final lower = className.toLowerCase();
    if (lower.contains('bachelor') ||
        lower.contains('master') ||
        lower.contains('college') ||
        lower.contains('degree') ||
        lower.contains('plus two') ||
        lower.contains('+2')) {
      return 11;
    }
    return 0;
  }

  bool get allowsSubjectWise => classGradeNumber > 10;

  String get displayName {
    final readOnlySuffix = !canEdit ? ' (Read Only)' : '';
    if (isSubjectTeacher &&
        allowsSubjectWise &&
        subjectName != null &&
        subjectName!.isNotEmpty) {
      final sectionPart = (sectionName != null && sectionName!.isNotEmpty)
          ? ' - Sec $sectionName'
          : '';
      return '$subjectName ($className$sectionPart)$readOnlySuffix';
    }
    final sectionPart = (sectionName != null && sectionName!.isNotEmpty)
        ? ' - Section $sectionName'
        : '';
    final trimmedName = className.trim();
    final formattedClassName = trimmedName.toLowerCase().startsWith('class')
        ? trimmedName
        : 'Class $trimmedName';
    return '$formattedClassName$sectionPart$readOnlySuffix';
  }

  factory AttendanceAssignmentModel.fromJson(Map<String, dynamic> json) {
    final bool canEditVal = json['canEdit'] == false || json['can_edit'] == false
        ? false
        : true;

    return AttendanceAssignmentModel(
      assignmentId: (json['assignment_id'] ?? json['assignmentId'] ?? '')
          .toString(),
      assignmentType:
          (json['assignment_type'] ?? json['assignmentType'] ?? 'CLASS_TEACHER')
              .toString(),
      classId: (json['class_id'] ?? json['classId'] ?? '').toString(),
      sectionId: (json['section_id'] ?? json['sectionId'])?.toString(),
      subjectId: (json['subject_id'] ?? json['subjectId'])?.toString(),
      className: (json['class_name'] ?? json['className'] ?? 'Class')
          .toString(),
      yearNumber: json['year_number'] is int
          ? json['year_number'] as int
          : int.tryParse(json['year_number']?.toString() ?? ''),
      sectionName: (json['section_name'] ?? json['sectionName'])?.toString(),
      subjectName: (json['subject_name'] ?? json['subjectName'])?.toString(),
      canEdit: canEditVal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'assignment_id': assignmentId,
      'assignment_type': assignmentType,
      'class_id': classId,
      'section_id': sectionId,
      'subject_id': subjectId,
      'class_name': className,
      'year_number': yearNumber,
      'section_name': sectionName,
      'subject_name': subjectName,
      'can_edit': canEdit,
    };
  }
}
