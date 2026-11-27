class StudentInfoModel {
  final String name;
  final String className;
  final String sectionName;
  final String rollNumber;
  final String academicYear;

  const StudentInfoModel({
    required this.name,
    required this.className,
    required this.sectionName,
    required this.rollNumber,
    required this.academicYear,
  });

  String get fullClassName {
    if (sectionName.isNotEmpty) {
      return '$className - $sectionName';
    }
    return className;
  }

  factory StudentInfoModel.fromJson(Map<String, dynamic> json) {
    return StudentInfoModel(
      name: (json['name'] ?? '').toString(),
      className: (json['className'] ?? json['class_name'] ?? '').toString(),
      sectionName: (json['sectionName'] ?? json['section_name'] ?? '').toString(),
      rollNumber: (json['rollNumber'] ?? json['roll_number'] ?? 'N/A').toString(),
      academicYear: (json['academicYear'] ?? json['academic_year'] ?? '2025').toString(),
    );
  }
}

class ClassTeacherModel {
  final String name;
  final String? phone;
  final String? email;
  final String? className;
  final String? sectionName;
  final String? source;

  const ClassTeacherModel({
    required this.name,
    this.phone,
    this.email,
    this.className,
    this.sectionName,
    this.source,
  });

  String get roleSubtitle {
    final classLabel = (className != null && className!.isNotEmpty)
        ? 'Class $className${sectionName != null && sectionName!.isNotEmpty ? ' $sectionName' : ''}'
        : '';

    if (source == 'TIMETABLE_TEACHER') {
      return classLabel.isNotEmpty ? 'Timetable Teacher - $classLabel' : 'Timetable Teacher';
    }
    return classLabel.isNotEmpty ? 'Class Teacher - $classLabel' : 'Class Teacher';
  }

  factory ClassTeacherModel.fromJson(Map<String, dynamic> json) {
    return ClassTeacherModel(
      name: (json['name'] ?? '').toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      className: json['class_name']?.toString() ?? json['className']?.toString(),
      sectionName: json['section_name']?.toString() ?? json['sectionName']?.toString(),
      source: json['source']?.toString(),
    );
  }
}

class StudentAssignmentItemModel {
  final String id;
  final String title;
  final String? dueDate;
  final String? subjectName;

  const StudentAssignmentItemModel({
    required this.id,
    required this.title,
    this.dueDate,
    this.subjectName,
  });

  factory StudentAssignmentItemModel.fromJson(Map<String, dynamic> json) {
    return StudentAssignmentItemModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      dueDate: json['due_date']?.toString(),
      subjectName: json['subject_name']?.toString(),
    );
  }
}

class StudentTimetablePeriodModel {
  final String id;
  final int dayOfWeek; // 0 = Sunday, 1 = Monday, ..., 6 = Saturday
  final int periodNumber;
  final String startTime;
  final String endTime;
  final String? room;
  final String periodStatus;
  final String assignmentType;
  final String? subjectName;
  final String? teacherName;

  const StudentTimetablePeriodModel({
    required this.id,
    required this.dayOfWeek,
    required this.periodNumber,
    required this.startTime,
    required this.endTime,
    this.room,
    this.periodStatus = 'ACTIVE',
    this.assignmentType = 'SUBJECT_TEACHER',
    this.subjectName,
    this.teacherName,
  });

  String get displaySubject => subjectName ?? 'General Subject';
  String get displayTeacher => teacherName ?? 'Assigned Teacher';
  String get displayRoom => (room != null && room!.isNotEmpty) ? room! : 'Room N/A';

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
    final currentDay = now.weekday % 7; // Sunday = 0
    if (dayOfWeek != currentDay) return false;
    final nowMinutes = now.hour * 60 + now.minute;
    return nowMinutes >= startTimeInMinutes && nowMinutes < endTimeInMinutes;
  }

  bool isUpcoming(DateTime now) {
    final currentDay = now.weekday % 7;
    if (dayOfWeek != currentDay) return false;
    final nowMinutes = now.hour * 60 + now.minute;
    return nowMinutes < startTimeInMinutes;
  }

  factory StudentTimetablePeriodModel.fromJson(Map<String, dynamic> json) {
    int parsedDay = 1;
    if (json['day_of_week'] is int) {
      parsedDay = json['day_of_week'] as int;
    } else if (json['day_of_week'] != null) {
      parsedDay = int.tryParse(json['day_of_week'].toString()) ?? 1;
    }

    int parsedPeriodNumber = 1;
    if (json['period_number'] is int) {
      parsedPeriodNumber = json['period_number'] as int;
    } else if (json['period_number'] != null) {
      parsedPeriodNumber = int.tryParse(json['period_number'].toString()) ?? 1;
    }

    return StudentTimetablePeriodModel(
      id: (json['id'] ?? '').toString(),
      dayOfWeek: parsedDay,
      periodNumber: parsedPeriodNumber,
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      room: json['room']?.toString(),
      periodStatus: (json['period_status'] ?? 'ACTIVE').toString(),
      assignmentType: (json['assignment_type'] ?? 'SUBJECT_TEACHER').toString(),
      subjectName: json['subject_name']?.toString(),
      teacherName: json['teacher_name']?.toString(),
    );
  }
}

class StudentTimetableDataModel {
  final StudentInfoModel? studentInfo;
  final ClassTeacherModel? classTeacher;
  final List<StudentAssignmentItemModel> assignments;
  final List<StudentTimetablePeriodModel> periods;

  const StudentTimetableDataModel({
    this.studentInfo,
    this.classTeacher,
    this.assignments = const [],
    this.periods = const [],
  });

  factory StudentTimetableDataModel.fromJson(Map<String, dynamic> json) {
    StudentInfoModel? parsedStudentInfo;
    if (json['studentInfo'] is Map) {
      parsedStudentInfo = StudentInfoModel.fromJson(
        Map<String, dynamic>.from(json['studentInfo'] as Map),
      );
    }

    ClassTeacherModel? parsedClassTeacher;
    if (json['classTeacher'] is Map) {
      parsedClassTeacher = ClassTeacherModel.fromJson(
        Map<String, dynamic>.from(json['classTeacher'] as Map),
      );
    }

    List<StudentAssignmentItemModel> parsedAssignments = [];
    if (json['assignments'] is List) {
      for (final a in (json['assignments'] as List)) {
        if (a is Map) {
          parsedAssignments.add(
            StudentAssignmentItemModel.fromJson(Map<String, dynamic>.from(a)),
          );
        }
      }
    }

    List<StudentTimetablePeriodModel> parsedPeriods = [];
    if (json['periods'] is List) {
      for (final p in (json['periods'] as List)) {
        if (p is Map) {
          parsedPeriods.add(
            StudentTimetablePeriodModel.fromJson(Map<String, dynamic>.from(p)),
          );
        }
      }
    }

    return StudentTimetableDataModel(
      studentInfo: parsedStudentInfo,
      classTeacher: parsedClassTeacher,
      assignments: parsedAssignments,
      periods: parsedPeriods,
    );
  }
}
