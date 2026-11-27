class StudentAttachmentModel {
  final String fileUrl;
  final String fileName;
  final String fileType;
  final int fileSize;

  const StudentAttachmentModel({
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    this.fileSize = 0,
  });

  factory StudentAttachmentModel.fromJson(Map<String, dynamic> json) {
    return StudentAttachmentModel(
      fileUrl: (json['fileUrl'] ?? json['file_url'] ?? '').toString(),
      fileName: (json['fileName'] ?? json['file_name'] ?? 'File').toString(),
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

class StudentLearningResourceModel {
  final String id;
  final String title;
  final String resourceType;
  final String fileUrl;
  final int fileSize;

  const StudentLearningResourceModel({
    required this.id,
    required this.title,
    required this.resourceType,
    required this.fileUrl,
    this.fileSize = 0,
  });

  factory StudentLearningResourceModel.fromJson(Map<String, dynamic> json) {
    return StudentLearningResourceModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      resourceType:
          (json['resourceType'] ?? json['resource_type'] ?? 'DOCUMENT')
              .toString(),
      fileUrl: (json['fileUrl'] ?? json['file_url'] ?? '').toString(),
      fileSize: json['fileSize'] is int
          ? json['fileSize'] as int
          : int.tryParse(json['fileSize']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'resourceType': resourceType,
    'fileUrl': fileUrl,
    'fileSize': fileSize,
  };
}

class StudentAssignmentModel {
  final String id;
  final String title;
  final String description;
  final String? dueDate;
  final String? createdAt;
  final String assignmentStatus;
  final String displayStatus;
  final int? totalMarks;
  final bool allowLateSubmission;
  final int maxFileSizeMb;
  final List<String> allowedFileTypes;
  final String className;
  final String? sectionName;
  final String subjectName;
  final String teacherName;

  // Student's Personal Submission Info
  final String? submissionId;
  final String? submissionStatus;
  final bool isCompleted;
  final String? submissionText;
  final String? submittedAt;
  final double? obtainedMarks;
  final String? teacherRemarks;
  final int submitCount;

  final List<StudentAttachmentModel> attachments;
  final List<StudentAttachmentModel> submissionAttachments;
  final List<StudentLearningResourceModel> learningResources;

  const StudentAssignmentModel({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.createdAt,
    this.assignmentStatus = 'PUBLISHED',
    required this.displayStatus,
    this.totalMarks,
    this.allowLateSubmission = true,
    this.maxFileSizeMb = 1000,
    this.allowedFileTypes = const ['PDF', 'DOC', 'DOCX', 'JPG', 'PNG'],
    required this.className,
    this.sectionName,
    required this.subjectName,
    required this.teacherName,
    this.submissionId,
    this.submissionStatus,
    this.isCompleted = false,
    this.isOfflinePending = false,
    this.submissionText,
    this.submittedAt,
    this.obtainedMarks,
    this.teacherRemarks,
    this.submitCount = 0,
    this.attachments = const [],
    this.submissionAttachments = const [],
    this.learningResources = const [],
  });

  final bool isOfflinePending;

  bool get isSubmitted =>
      isOfflinePending ||
      displayStatus == 'Submitted' ||
      displayStatus == 'Late' ||
      displayStatus == 'Checked' ||
      displayStatus == 'Graded' ||
      isCompleted ||
      submissionStatus == 'SUBMITTED' ||
      submissionStatus == 'GRADED' ||
      submissionStatus == 'CHECKED';

  bool get isGraded =>
      displayStatus == 'Checked' ||
      displayStatus == 'Graded' ||
      submissionStatus == 'GRADED' ||
      submissionStatus == 'CHECKED';

  bool get isDraft => submissionStatus == 'DRAFT';

  bool get isOverdue {
    if (dueDate == null) return false;
    final due = DateTime.tryParse(dueDate!);
    if (due == null) return false;
    return DateTime.now().isAfter(due) && !isSubmitted;
  }

  factory StudentAssignmentModel.fromJson(Map<String, dynamic> json) {
    var rawAttachments = json['attachments'];
    List<StudentAttachmentModel> parsedAttachments = [];
    if (rawAttachments is List) {
      parsedAttachments = rawAttachments
          .map(
            (a) => StudentAttachmentModel.fromJson(a as Map<String, dynamic>),
          )
          .toList();
    }

    var rawSubAttachments =
        json['submission_attachments'] ?? json['submissionAttachments'];
    List<StudentAttachmentModel> parsedSubAttachments = [];
    if (rawSubAttachments is List) {
      parsedSubAttachments = rawSubAttachments
          .map(
            (a) => StudentAttachmentModel.fromJson(a as Map<String, dynamic>),
          )
          .toList();
    }

    var rawResources = json['learning_resources'] ?? json['learningResources'];
    List<StudentLearningResourceModel> parsedResources = [];
    if (rawResources is List) {
      parsedResources = rawResources
          .map(
            (r) => StudentLearningResourceModel.fromJson(
              r as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    var rawAllowed = json['allowed_file_types'] ?? json['allowedFileTypes'];
    List<String> parsedAllowed = [
      'PDF',
      'DOC',
      'DOCX',
      'JPG',
      'PNG',
      'JPEG',
      'WEBP',
    ];
    if (rawAllowed is List) {
      parsedAllowed = rawAllowed.map((e) => e.toString()).toList();
    }

    return StudentAssignmentModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      dueDate: json['due_date']?.toString() ?? json['dueDate']?.toString(),
      createdAt:
          json['created_at']?.toString() ?? json['createdAt']?.toString(),
      assignmentStatus:
          (json['assignment_status'] ?? json['assignmentStatus'] ?? 'PUBLISHED')
              .toString(),
      displayStatus:
          (json['display_status'] ?? json['displayStatus'] ?? 'Pending')
              .toString(),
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
      maxFileSizeMb: json['max_file_size_mb'] is int
          ? json['max_file_size_mb'] as int
          : int.tryParse(json['max_file_size_mb']?.toString() ?? '1000') ??
                1000,
      allowedFileTypes: parsedAllowed,
      className: (json['class_name'] ?? json['className'] ?? 'Class')
          .toString(),
      sectionName:
          json['section_name']?.toString() ?? json['sectionName']?.toString(),
      subjectName: (json['subject_name'] ?? json['subjectName'] ?? 'Subject')
          .toString(),
      teacherName: (json['teacher_name'] ?? json['teacherName'] ?? 'Teacher')
          .toString(),
      submissionId:
          json['submission_id']?.toString() ?? json['submissionId']?.toString(),
      submissionStatus:
          json['submission_status']?.toString() ??
          json['submissionStatus']?.toString(),
      isCompleted: json['is_completed'] == true || json['is_completed'] == 1,
      submissionText:
          json['submission_text']?.toString() ??
          json['submissionText']?.toString(),
      submittedAt:
          json['submitted_at']?.toString() ?? json['submittedAt']?.toString(),
      obtainedMarks: json['obtained_marks'] != null
          ? double.tryParse(json['obtained_marks'].toString())
          : (json['obtainedMarks'] != null
                ? double.tryParse(json['obtainedMarks'].toString())
                : null),
      teacherRemarks:
          json['teacher_remarks']?.toString() ??
          json['teacherRemarks']?.toString(),
      submitCount: json['submit_count'] is int
          ? json['submit_count'] as int
          : int.tryParse(json['submit_count']?.toString() ?? '0') ?? 0,
      attachments: parsedAttachments,
      submissionAttachments: parsedSubAttachments,
      learningResources: parsedResources,
      isOfflinePending: json['is_offline_pending'] == true || json['isOfflinePending'] == true,
    );
  }

  StudentAssignmentModel copyWith({
    String? id,
    String? title,
    String? description,
    String? dueDate,
    String? createdAt,
    String? assignmentStatus,
    String? displayStatus,
    int? totalMarks,
    bool? allowLateSubmission,
    int? maxFileSizeMb,
    List<String>? allowedFileTypes,
    String? className,
    String? sectionName,
    String? subjectName,
    String? teacherName,
    String? submissionId,
    String? submissionStatus,
    bool? isCompleted,
    bool? isOfflinePending,
    String? submissionText,
    String? submittedAt,
    double? obtainedMarks,
    String? teacherRemarks,
    int? submitCount,
    List<StudentAttachmentModel>? attachments,
    List<StudentAttachmentModel>? submissionAttachments,
    List<StudentLearningResourceModel>? learningResources,
  }) {
    return StudentAssignmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      assignmentStatus: assignmentStatus ?? this.assignmentStatus,
      displayStatus: displayStatus ?? this.displayStatus,
      totalMarks: totalMarks ?? this.totalMarks,
      allowLateSubmission: allowLateSubmission ?? this.allowLateSubmission,
      maxFileSizeMb: maxFileSizeMb ?? this.maxFileSizeMb,
      allowedFileTypes: allowedFileTypes ?? this.allowedFileTypes,
      className: className ?? this.className,
      sectionName: sectionName ?? this.sectionName,
      subjectName: subjectName ?? this.subjectName,
      teacherName: teacherName ?? this.teacherName,
      submissionId: submissionId ?? this.submissionId,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      isCompleted: isCompleted ?? this.isCompleted,
      isOfflinePending: isOfflinePending ?? this.isOfflinePending,
      submissionText: submissionText ?? this.submissionText,
      submittedAt: submittedAt ?? this.submittedAt,
      obtainedMarks: obtainedMarks ?? this.obtainedMarks,
      teacherRemarks: teacherRemarks ?? this.teacherRemarks,
      submitCount: submitCount ?? this.submitCount,
      attachments: attachments ?? this.attachments,
      submissionAttachments: submissionAttachments ?? this.submissionAttachments,
      learningResources: learningResources ?? this.learningResources,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'due_date': dueDate,
    'created_at': createdAt,
    'assignment_status': assignmentStatus,
    'display_status': displayStatus,
    'total_marks': totalMarks,
    'allow_late_submission': allowLateSubmission,
    'max_file_size_mb': maxFileSizeMb,
    'allowed_file_types': allowedFileTypes,
    'class_name': className,
    'section_name': sectionName,
    'subject_name': subjectName,
    'teacher_name': teacherName,
    'submission_id': submissionId,
    'submission_status': submissionStatus,
    'is_completed': isCompleted,
    'is_offline_pending': isOfflinePending,
    'submission_text': submissionText,
    'submitted_at': submittedAt,
    'obtained_marks': obtainedMarks,
    'teacher_remarks': teacherRemarks,
    'submit_count': submitCount,
    'attachments': attachments.map((a) => a.toJson()).toList(),
    'submission_attachments': submissionAttachments.map((a) => a.toJson()).toList(),
    'learning_resources': learningResources.map((r) => r.toJson()).toList(),
  };
}
