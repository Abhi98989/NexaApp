class TeacherTimetablePeriodModel {
  final String id;
  final int dayOfWeek; // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
  final int periodNumber;
  final String startTime;
  final String endTime;
  final String? room;
  final String periodStatus;
  final String teacherAssignmentId;
  final String assignmentType;
  final String? programId;
  final String? programName;
  final String classId;
  final String className;
  final String? sectionId;
  final String? sectionName;
  final String? subjectId;
  final String? subjectName;

  const TeacherTimetablePeriodModel({
    required this.id,
    required this.dayOfWeek,
    required this.periodNumber,
    required this.startTime,
    required this.endTime,
    this.room,
    this.periodStatus = 'ACTIVE',
    required this.teacherAssignmentId,
    this.assignmentType = 'SUBJECT_TEACHER',
    this.programId,
    this.programName,
    required this.classId,
    required this.className,
    this.sectionId,
    this.sectionName,
    this.subjectId,
    this.subjectName,
  });

  String get fullClassName {
    if (sectionName != null && sectionName!.isNotEmpty) {
      return '$className - $sectionName';
    }
    return className;
  }

  String get displaySubject => subjectName ?? 'General Subject';

  String get displayRoom => room != null && room!.isNotEmpty ? room! : 'Room N/A';

  String get formattedTimeRange {
    return '${_formatTime(startTime)} - ${_formatTime(endTime)}';
  }

  static String _formatTime(String timeStr) {
    if (timeStr.isEmpty) return '';
    try {
      final parts = timeStr.split(':');
      if (parts.isNotEmpty) {
        int hour = int.tryParse(parts[0]) ?? 0;
        final minute = parts.length > 1 ? parts[1].padLeft(2, '0') : '00';
        final ampm = hour >= 12 ? 'PM' : 'AM';
        if (hour > 12) hour -= 12;
        if (hour == 0) hour = 12;
        return '$hour:$minute $ampm';
      }
    } catch (_) {}
    return timeStr;
  }

  int get startTimeInMinutes {
    if (startTime.isEmpty) return 0;
    try {
      final parts = startTime.split(':');
      if (parts.isNotEmpty) {
        final h = int.tryParse(parts[0]) ?? 0;
        final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
        return h * 60 + m;
      }
    } catch (_) {}
    return 0;
  }

  int get endTimeInMinutes {
    if (endTime.isEmpty) return 0;
    try {
      final parts = endTime.split(':');
      if (parts.isNotEmpty) {
        final h = int.tryParse(parts[0]) ?? 0;
        final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
        return h * 60 + m;
      }
    } catch (_) {}
    return 0;
  }

  bool isCurrent(DateTime now) {
    final currentDay = now.weekday % 7; // Sunday is 0 in backend
    if (dayOfWeek != currentDay) return false;
    final nowMinutes = now.hour * 60 + now.minute;
    return nowMinutes >= startTimeInMinutes && nowMinutes < endTimeInMinutes;
  }

  factory TeacherTimetablePeriodModel.fromJson(Map<String, dynamic> json) {
    return TeacherTimetablePeriodModel(
      id: (json['id'] ?? '').toString(),
      dayOfWeek: json['day_of_week'] is int
          ? json['day_of_week'] as int
          : int.tryParse(json['day_of_week']?.toString() ?? '0') ?? 0,
      periodNumber: json['period_number'] is int
          ? json['period_number'] as int
          : int.tryParse(json['period_number']?.toString() ?? '1') ?? 1,
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      room: json['room']?.toString(),
      periodStatus: (json['period_status'] ?? json['status'] ?? 'ACTIVE').toString(),
      teacherAssignmentId: (json['teacher_assignment_id'] ?? '').toString(),
      assignmentType: (json['assignment_type'] ?? 'SUBJECT_TEACHER').toString(),
      programId: json['program_id']?.toString(),
      programName: json['program_name']?.toString(),
      classId: (json['class_id'] ?? '').toString(),
      className: (json['class_name'] ?? 'Class').toString(),
      sectionId: json['section_id']?.toString(),
      sectionName: json['section_name']?.toString(),
      subjectId: json['subject_id']?.toString(),
      subjectName: json['subject_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day_of_week': dayOfWeek,
        'period_number': periodNumber,
        'start_time': startTime,
        'end_time': endTime,
        'room': room,
        'period_status': periodStatus,
        'teacher_assignment_id': teacherAssignmentId,
        'assignment_type': assignmentType,
        'program_id': programId,
        'program_name': programName,
        'class_id': classId,
        'class_name': className,
        'section_id': sectionId,
        'section_name': sectionName,
        'subject_id': subjectId,
        'subject_name': subjectName,
      };
}

class TeacherSubstitutionModel {
  final String substitutionId;
  final String substitutionDate;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String? room;
  final String substitutionStatus;
  final String? notes;
  final String classId;
  final String className;
  final String? sectionId;
  final String? sectionName;
  final String? subjectId;
  final String? subjectName;
  final String originalTeacherName;
  final String originalTeacherId;
  final String proxyTeacherName;
  final String proxyTeacherId;
  final bool isProxyForMe;

  const TeacherSubstitutionModel({
    required this.substitutionId,
    required this.substitutionDate,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
    required this.substitutionStatus,
    this.notes,
    required this.classId,
    required this.className,
    this.sectionId,
    this.sectionName,
    this.subjectId,
    this.subjectName,
    required this.originalTeacherName,
    required this.originalTeacherId,
    required this.proxyTeacherName,
    required this.proxyTeacherId,
    required this.isProxyForMe,
  });

  String get fullClassName {
    if (sectionName != null && sectionName!.isNotEmpty) {
      return '$className - $sectionName';
    }
    return className;
  }

  factory TeacherSubstitutionModel.fromJson(Map<String, dynamic> json) {
    return TeacherSubstitutionModel(
      substitutionId: (json['substitution_id'] ?? '').toString(),
      substitutionDate: (json['substitution_date'] ?? '').toString(),
      dayOfWeek: (json['day_of_week'] ?? '').toString(),
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      room: json['room']?.toString(),
      substitutionStatus: (json['substitution_status'] ?? 'ASSIGNED').toString(),
      notes: json['notes']?.toString(),
      classId: (json['class_id'] ?? '').toString(),
      className: (json['class_name'] ?? 'Class').toString(),
      sectionId: json['section_id']?.toString(),
      sectionName: json['section_name']?.toString(),
      subjectId: json['subject_id']?.toString(),
      subjectName: json['subject_name']?.toString(),
      originalTeacherName: (json['original_teacher_name'] ?? 'Teacher').toString(),
      originalTeacherId: (json['original_teacher_id'] ?? '').toString(),
      proxyTeacherName: (json['proxy_teacher_name'] ?? 'Teacher').toString(),
      proxyTeacherId: (json['proxy_teacher_id'] ?? '').toString(),
      isProxyForMe: json['is_proxy_for_me'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'substitution_id': substitutionId,
        'substitution_date': substitutionDate,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'room': room,
        'substitution_status': substitutionStatus,
        'notes': notes,
        'class_id': classId,
        'class_name': className,
        'section_id': sectionId,
        'section_name': sectionName,
        'subject_id': subjectId,
        'subject_name': subjectName,
        'original_teacher_name': originalTeacherName,
        'original_teacher_id': originalTeacherId,
        'proxy_teacher_name': proxyTeacherName,
        'proxy_teacher_id': proxyTeacherId,
        'is_proxy_for_me': isProxyForMe,
      };
}
