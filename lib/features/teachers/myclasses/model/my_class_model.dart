class PeriodModel {
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String? room;

  const PeriodModel({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
  });

  String get timeFormatted {
    return '$startTime - $endTime';
  }

  factory PeriodModel.fromJson(Map<String, dynamic> json) {
    return PeriodModel(
      dayOfWeek: json['day_of_week'] is int
          ? json['day_of_week'] as int
          : int.tryParse(json['day_of_week']?.toString() ?? '1') ?? 1,
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      room: json['room']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'room': room,
      };
}

class MyClassModel {
  final String id;
  final String title;
  final String subject;
  final String className;
  final String? sectionName;
  final String assignmentType;
  final String timeSlot;
  final String room;
  final int studentCount;
  final double attendanceRate;
  final String status;
  final String iconType;
  final String type;
  final List<PeriodModel> periods;

  const MyClassModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.className,
    this.sectionName,
    this.assignmentType = 'SUBJECT_TEACHER',
    this.timeSlot = '',
    this.room = '',
    this.studentCount = 0,
    this.attendanceRate = 0.0,
    this.status = 'Upcoming',
    this.iconType = 'physics',
    this.type = 'class',
    this.periods = const [],
  });

  String get fullClassName {
    if (sectionName != null && sectionName!.isNotEmpty) {
      return '$className - Sec $sectionName';
    }
    return className;
  }

  factory MyClassModel.fromJson(Map<String, dynamic> json) {
    final subName = (json['subject_name'] ?? json['subject'] ?? json['title'] ?? 'General').toString();
    final cName = (json['class_name'] ?? json['className'] ?? '').toString();
    final secName = json['section_name']?.toString() ?? json['sectionName']?.toString();

    // Parse periods
    List<PeriodModel> parsedPeriods = [];
    final rawPeriods = json['periods'];
    if (rawPeriods is List) {
      parsedPeriods = rawPeriods
          .whereType<Map>()
          .map((p) => PeriodModel.fromJson(Map<String, dynamic>.from(p)))
          .toList();
    }

    String computedTimeSlot = (json['timeSlot'] ?? json['time_slot'] ?? '').toString();
    String computedRoom = (json['room'] ?? '').toString();

    if (computedTimeSlot.isEmpty && parsedPeriods.isNotEmpty) {
      computedTimeSlot = parsedPeriods.first.timeFormatted;
      computedRoom = parsedPeriods.first.room ?? '';
    }

    // Determine icon type by subject
    final lowerSub = subName.toLowerCase();
    String icon = 'physics';
    if (lowerSub.contains('math') || lowerSub.contains('algebra') || lowerSub.contains('geom')) {
      icon = 'math';
    } else if (lowerSub.contains('bio') || lowerSub.contains('health') || lowerSub.contains('env')) {
      icon = 'biology';
    } else if (lowerSub.contains('chem')) {
      icon = 'chemistry';
    } else if (lowerSub.contains('eng') || lowerSub.contains('nepali') || lowerSub.contains('lang')) {
      icon = 'language';
    }

    return MyClassModel(
      id: (json['id'] ?? '').toString(),
      title: subName,
      subject: subName,
      className: cName.isNotEmpty ? cName : 'Class',
      sectionName: secName,
      assignmentType: (json['assignment_type'] ?? 'SUBJECT_TEACHER').toString(),
      timeSlot: computedTimeSlot,
      room: computedRoom,
      studentCount: () {
        final raw = json['studentCount'] ??
            json['student_count'] ??
            json['total_students'] ??
            json['students_count'] ??
            json['totalStudents'] ??
            json['enrolled_count'] ??
            json['students'];
        if (raw is int) return raw;
        if (raw is num) return raw.toInt();
        if (raw is List) return raw.length;
        if (raw is String) return int.tryParse(raw) ?? 0;
        return 0;
      }(),
      attendanceRate: json['attendanceRate'] is num
          ? (json['attendanceRate'] as num).toDouble()
          : (json['attendance_rate'] is num
              ? (json['attendance_rate'] as num).toDouble()
              : double.tryParse(json['attendance_rate']?.toString() ?? '0.0') ?? 0.0),
      status: (json['status'] ?? 'Upcoming').toString(),
      iconType: icon,
      type: (json['type'] ?? 'class').toString(),
      periods: parsedPeriods,
    );
  }

  MyClassModel copyWith({
    String? id,
    String? title,
    String? subject,
    String? className,
    String? sectionName,
    String? assignmentType,
    String? timeSlot,
    String? room,
    int? studentCount,
    double? attendanceRate,
    String? status,
    String? iconType,
    String? type,
    List<PeriodModel>? periods,
  }) {
    return MyClassModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      className: className ?? this.className,
      sectionName: sectionName ?? this.sectionName,
      assignmentType: assignmentType ?? this.assignmentType,
      timeSlot: timeSlot ?? this.timeSlot,
      room: room ?? this.room,
      studentCount: studentCount ?? this.studentCount,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      status: status ?? this.status,
      iconType: iconType ?? this.iconType,
      type: type ?? this.type,
      periods: periods ?? this.periods,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'className': className,
        'sectionName': sectionName,
        'assignment_type': assignmentType,
        'timeSlot': timeSlot,
        'room': room,
        'studentCount': studentCount,
        'attendanceRate': attendanceRate,
        'status': status,
        'type': type,
        'periods': periods.map((p) => p.toJson()).toList(),
      };
}
