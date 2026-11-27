class HomeworkAttachmentModel {
  final String fileUrl;
  final String fileName;
  final String fileType;
  final int fileSize;

  const HomeworkAttachmentModel({
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    this.fileSize = 0,
  });

  factory HomeworkAttachmentModel.fromJson(Map<String, dynamic> json) {
    return HomeworkAttachmentModel(
      fileUrl: (json['fileUrl'] ?? json['file_url'] ?? '').toString(),
      fileName: (json['fileName'] ?? json['file_name'] ?? 'Attachment')
          .toString(),
      fileType: (json['fileType'] ?? json['file_type'] ?? 'file').toString(),
      fileSize: json['fileSize'] is int
          ? json['fileSize'] as int
          : int.tryParse(json['fileSize']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'fileUrl': fileUrl,
    'fileName': fileName,
    'fileType': fileType,
    'fileSize': fileSize,
  };
}

class TeacherAssignmentOptionModel {
  final String teacherAssignmentId;
  final String classId;
  final String className;
  final String? sectionId;
  final String? sectionName;
  final String? subjectId;
  final String? subjectName;
  final bool canCreateHomework;

  const TeacherAssignmentOptionModel({
    required this.teacherAssignmentId,
    required this.classId,
    required this.className,
    this.sectionId,
    this.sectionName,
    this.subjectId,
    this.subjectName,
    this.canCreateHomework = true,
  });

  String get displayName {
    final sec = sectionName != null && sectionName!.isNotEmpty
        ? ' (Sec $sectionName)'
        : '';
    final sub = subjectName != null && subjectName!.isNotEmpty
        ? ' • $subjectName'
        : '';
    return '$className$sec$sub';
  }

  factory TeacherAssignmentOptionModel.fromJson(Map<String, dynamic> json) {
    return TeacherAssignmentOptionModel(
      teacherAssignmentId:
          (json['teacher_assignment_id'] ?? json['teacherAssignmentId'] ?? '')
              .toString(),
      classId: (json['class_id'] ?? json['classId'] ?? '').toString(),
      className: (json['class_name'] ?? json['className'] ?? '').toString(),
      sectionId:
          json['section_id']?.toString() ?? json['sectionId']?.toString(),
      sectionName:
          json['section_name']?.toString() ?? json['sectionName']?.toString(),
      subjectId:
          json['subject_id']?.toString() ?? json['subjectId']?.toString(),
      subjectName:
          json['subject_name']?.toString() ?? json['subjectName']?.toString(),
      canCreateHomework:
          json['can_create_homework'] == true ||
          json['can_create_homework'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'teacher_assignment_id': teacherAssignmentId,
    'class_id': classId,
    'class_name': className,
    'section_id': sectionId,
    'section_name': sectionName,
    'subject_id': subjectId,
    'subject_name': subjectName,
    'can_create_homework': canCreateHomework,
  };
}

class TeacherHomeworkModel {
  final String id;
  final String title;
  final String description;
  final String? dueDate;
  final String status; // 'PUBLISHED', 'DRAFT', 'CLOSED', 'ARCHIVED'
  final int? totalMarks;
  final bool allowLateSubmission;
  final int latePenaltyPercent;
  final int maxFileSizeMb;
  final List<String> allowedFileTypes;
  final String? createdAt;
  final String? teacherAssignmentId;
  final String className;
  final String? sectionName;
  final String subjectName;
  final int totalStudents;
  final int submittedCount;
  final int lateCount;
  final List<HomeworkAttachmentModel> attachments;

  const TeacherHomeworkModel({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.status = 'PUBLISHED',
    this.totalMarks,
    this.allowLateSubmission = true,
    this.latePenaltyPercent = 0,
    this.maxFileSizeMb = 1000,
    this.allowedFileTypes = const [
      'PDF',
      'DOC',
      'DOCX',
      'JPG',
      'PNG',
      'JPEG',
      'WEBP',
    ],
    this.createdAt,
    this.teacherAssignmentId,
    required this.className,
    this.sectionName,
    required this.subjectName,
    this.totalStudents = 0,
    this.submittedCount = 0,
    this.lateCount = 0,
    this.isOfflinePending = false,
    this.attachments = const [],
  });

  final bool isOfflinePending;

  double get submissionRate {
    if (totalStudents <= 0) return 0.0;
    return (submittedCount / totalStudents).clamp(0.0, 1.0);
  }

  bool get isDueSoon {
    if (dueDate == null) return false;
    final due = DateTime.tryParse(dueDate!);
    if (due == null) return false;
    final now = DateTime.now();
    final diff = due.difference(now);
    return diff.inDays >= 0 && diff.inDays <= 2;
  }

  bool get isOverdue {
    if (dueDate == null) return false;
    final due = DateTime.tryParse(dueDate!);
    if (due == null) return false;
    return DateTime.now().isAfter(due);
  }

  String get targetClassDisplay {
    final sec = sectionName != null && sectionName!.isNotEmpty
        ? ' (Sec $sectionName)'
        : '';
    return '$className$sec';
  }

  factory TeacherHomeworkModel.fromJson(Map<String, dynamic> json) {
    var rawAttachments = json['attachments'];
    List<HomeworkAttachmentModel> parsedAttachments = [];
    if (rawAttachments is List) {
      parsedAttachments = rawAttachments
          .map(
            (a) => HomeworkAttachmentModel.fromJson(a as Map<String, dynamic>),
          )
          .toList();
    }

    var rawAllowedTypes =
        json['allowed_file_types'] ?? json['allowedFileTypes'];
    List<String> parsedAllowedTypes = [
      'PDF',
      'DOC',
      'DOCX',
      'JPG',
      'PNG',
      'JPEG',
      'WEBP',
    ];
    if (rawAllowedTypes is List) {
      parsedAllowedTypes = rawAllowedTypes.map((e) => e.toString()).toList();
    }

    return TeacherHomeworkModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      dueDate: json['due_date']?.toString() ?? json['dueDate']?.toString(),
      status: (json['status'] ?? 'PUBLISHED').toString().toUpperCase(),
      totalMarks: json['total_marks'] != null
          ? (json['total_marks'] is int
                ? json['total_marks'] as int
                : int.tryParse(json['total_marks'].toString()))
          : (json['totalMarks'] != null
                ? int.tryParse(json['totalMarks'].toString())
                : null),
      allowLateSubmission:
          json['allow_late_submission'] == true ||
          json['allowLateSubmission'] == true,
      latePenaltyPercent: json['late_penalty_percent'] is int
          ? json['late_penalty_percent'] as int
          : int.tryParse(json['late_penalty_percent']?.toString() ?? '0') ?? 0,
      maxFileSizeMb: json['max_file_size_mb'] is int
          ? json['max_file_size_mb'] as int
          : int.tryParse(json['max_file_size_mb']?.toString() ?? '1000') ??
                1000,
      allowedFileTypes: parsedAllowedTypes,
      createdAt:
          json['created_at']?.toString() ?? json['createdAt']?.toString(),
      teacherAssignmentId:
          json['teacher_assignment_id']?.toString() ??
          json['teacherAssignmentId']?.toString(),
      className: (json['class_name'] ?? json['className'] ?? 'Class')
          .toString(),
      sectionName:
          json['section_name']?.toString() ?? json['sectionName']?.toString(),
      subjectName: (json['subject_name'] ?? json['subjectName'] ?? 'Subject')
          .toString(),
      totalStudents: json['total_students'] is int
          ? json['total_students'] as int
          : int.tryParse(json['total_students']?.toString() ?? '0') ?? 0,
      submittedCount: json['submitted_count'] is int
          ? json['submitted_count'] as int
          : int.tryParse(json['submitted_count']?.toString() ?? '0') ?? 0,
      lateCount: json['late_count'] is int
          ? json['late_count'] as int
          : int.tryParse(json['late_count']?.toString() ?? '0') ?? 0,
      attachments: parsedAttachments,
      isOfflinePending: json['is_offline_pending'] == true || json['isOfflinePending'] == true,
    );
  }

  TeacherHomeworkModel copyWith({
    String? id,
    String? title,
    String? description,
    String? dueDate,
    String? status,
    int? totalMarks,
    bool? allowLateSubmission,
    int? latePenaltyPercent,
    int? maxFileSizeMb,
    List<String>? allowedFileTypes,
    String? createdAt,
    String? teacherAssignmentId,
    String? className,
    String? sectionName,
    String? subjectName,
    int? totalStudents,
    int? submittedCount,
    int? lateCount,
    bool? isOfflinePending,
    List<HomeworkAttachmentModel>? attachments,
  }) {
    return TeacherHomeworkModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      totalMarks: totalMarks ?? this.totalMarks,
      allowLateSubmission: allowLateSubmission ?? this.allowLateSubmission,
      latePenaltyPercent: latePenaltyPercent ?? this.latePenaltyPercent,
      maxFileSizeMb: maxFileSizeMb ?? this.maxFileSizeMb,
      allowedFileTypes: allowedFileTypes ?? this.allowedFileTypes,
      createdAt: createdAt ?? this.createdAt,
      teacherAssignmentId: teacherAssignmentId ?? this.teacherAssignmentId,
      className: className ?? this.className,
      sectionName: sectionName ?? this.sectionName,
      subjectName: subjectName ?? this.subjectName,
      totalStudents: totalStudents ?? this.totalStudents,
      submittedCount: submittedCount ?? this.submittedCount,
      lateCount: lateCount ?? this.lateCount,
      isOfflinePending: isOfflinePending ?? this.isOfflinePending,
      attachments: attachments ?? this.attachments,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'due_date': dueDate,
    'status': status,
    'total_marks': totalMarks,
    'allow_late_submission': allowLateSubmission,
    'late_penalty_percent': latePenaltyPercent,
    'max_file_size_mb': maxFileSizeMb,
    'allowed_file_types': allowedFileTypes,
    'created_at': createdAt,
    'teacher_assignment_id': teacherAssignmentId,
    'class_name': className,
    'section_name': sectionName,
    'subject_name': subjectName,
    'total_students': totalStudents,
    'submitted_count': submittedCount,
    'late_count': lateCount,
    'is_offline_pending': isOfflinePending,
    'attachments': attachments.map((a) => a.toJson()).toList(),
  };
}

class TeacherSubmissionModel {
  final String studentId;
  final String studentName;
  final String? rollNumber;
  final String? submissionId;
  final String? submissionText;
  final String? status;
  final bool isCompleted;
  final String? submittedAt;
  final String displayStatus;
  final double? obtainedMarks;
  final String? teacherRemarks;
  final List<HomeworkAttachmentModel> submissionAttachments;

  const TeacherSubmissionModel({
    required this.studentId,
    required this.studentName,
    this.rollNumber,
    this.submissionId,
    this.submissionText,
    this.status,
    this.isCompleted = false,
    this.submittedAt,
    required this.displayStatus,
    this.obtainedMarks,
    this.teacherRemarks,
    this.submissionAttachments = const [],
  });

  bool get isSubmitted =>
      submissionId != null &&
      (isCompleted || status == 'SUBMITTED' || status == 'GRADED');
  bool get isGraded =>
      status == 'GRADED' ||
      displayStatus == 'Graded' ||
      displayStatus == 'Checked';

  factory TeacherSubmissionModel.fromJson(Map<String, dynamic> json) {
    var rawAttachments =
        json['submission_attachments'] ?? json['submissionAttachments'];
    List<HomeworkAttachmentModel> parsedAttachments = [];
    if (rawAttachments is List) {
      parsedAttachments = rawAttachments
          .map(
            (a) => HomeworkAttachmentModel.fromJson(a as Map<String, dynamic>),
          )
          .toList();
    }

    return TeacherSubmissionModel(
      studentId: (json['student_id'] ?? json['studentId'] ?? '').toString(),
      studentName: (json['student_name'] ?? json['studentName'] ?? 'Student')
          .toString(),
      rollNumber:
          json['roll_number']?.toString() ?? json['rollNumber']?.toString(),
      submissionId:
          json['submission_id']?.toString() ?? json['submissionId']?.toString(),
      submissionText:
          json['submission_text']?.toString() ??
          json['submissionText']?.toString(),
      status: json['status']?.toString(),
      isCompleted: json['is_completed'] == true || json['is_completed'] == 1,
      submittedAt:
          json['submitted_at']?.toString() ?? json['submittedAt']?.toString(),
      displayStatus:
          (json['display_status'] ?? json['displayStatus'] ?? 'Pending')
              .toString(),
      obtainedMarks: json['obtained_marks'] != null
          ? double.tryParse(json['obtained_marks'].toString())
          : (json['obtainedMarks'] != null
                ? double.tryParse(json['obtainedMarks'].toString())
                : null),
      teacherRemarks:
          json['teacher_remarks']?.toString() ??
          json['teacherRemarks']?.toString(),
      submissionAttachments: parsedAttachments,
    );
  }
}

class TeacherAssignmentsResponseModel {
  final List<TeacherHomeworkModel> assignments;
  final List<TeacherAssignmentOptionModel> options;

  const TeacherAssignmentsResponseModel({
    this.assignments = const [],
    this.options = const [],
  });

  factory TeacherAssignmentsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawAssignments = json['assignments'] as List? ?? [];
    final rawOptions = json['options'] as List? ?? [];

    return TeacherAssignmentsResponseModel(
      assignments: rawAssignments
          .map(
            (item) =>
                TeacherHomeworkModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      options: rawOptions
          .map(
            (item) => TeacherAssignmentOptionModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'assignments': assignments.map((a) => a.toJson()).toList(),
    'options': options.map((o) => o.toJson()).toList(),
  };
}

// Backwards compatibility alias
typedef HomeworkModel = TeacherHomeworkModel;
