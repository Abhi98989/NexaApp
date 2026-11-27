import 'package:sikshya_nexa/core/utils/date_formatter.dart';

class StudentSubjectAttendanceModel {
  final String name;
  final int total;
  final int present;
  final int absent;
  final int late;
  final int leave;
  final double percentage;

  const StudentSubjectAttendanceModel({
    required this.name,
    this.total = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.leave = 0,
    this.percentage = 0.0,
  });

  factory StudentSubjectAttendanceModel.fromJson(Map<String, dynamic> json) {
    return StudentSubjectAttendanceModel(
      name: (json ['name'] ?? 'Subject').toString(),
      total: json['total'] is int
          ? json['total'] as int
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      present: json['present'] is int
          ? json['present'] as int
          : int.tryParse(json['present']?.toString() ?? '0') ?? 0,
      absent: json['absent'] is int
          ? json['absent'] as int
          : int.tryParse(json['absent']?.toString() ?? '0') ?? 0,
      late: json['late'] is int
          ? json['late'] as int
          : int.tryParse(json['late']?.toString() ?? '0') ?? 0,
      leave: json['leave'] is int
          ? json['leave'] as int
          : int.tryParse(json['leave']?.toString() ?? '0') ?? 0,
      percentage: json['percentage'] is num
          ? (json['percentage'] as num).toDouble()
          : double.tryParse(json['percentage']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'total': total,
    'present': present,
    'absent': absent,
    'late': late,
    'leave': leave,
    'percentage': percentage,
  };
}

class AttendanceAggregateItemModel {
  final String label;
  final String startDate;
  final String? endDate;
  final int total;
  final int present;
  final int absent;
  final int late;
  final int leave;
  final double percentage;

  const AttendanceAggregateItemModel({
    required this.label,
    this.startDate = '',
    this.endDate,
    this.total = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.leave = 0,
    this.percentage = 0.0,
  });

  int get lateCount => late;
  int get leaveCount => leave;

  factory AttendanceAggregateItemModel.fromJson(Map<String, dynamic> json) {
    return AttendanceAggregateItemModel(
      label: (json['label'] ?? '').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: json['endDate']?.toString(),
      total: json['total'] is int
          ? json['total'] as int
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      present: json['present'] is int
          ? json['present'] as int
          : int.tryParse(json['present']?.toString() ?? '0') ?? 0,
      absent: json['absent'] is int
          ? json['absent'] as int
          : int.tryParse(json['absent']?.toString() ?? '0') ?? 0,
      late: json['late'] is int
          ? json['late'] as int
          : int.tryParse(json['late']?.toString() ?? '0') ?? 0,
      leave: json['leave'] is int
          ? json['leave'] as int
          : int.tryParse(json['leave']?.toString() ?? '0') ?? 0,
      percentage: json['percentage'] is num
          ? (json['percentage'] as num).toDouble()
          : double.tryParse(json['percentage']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'startDate': startDate,
    'endDate': endDate,
    'total': total,
    'present': present,
    'absent': absent,
    'late': late,
    'leave': leave,
    'percentage': percentage,
  };
}

class StudentAttendanceSummaryModel {
  final int totalClasses;
  final int present;
  final int absent;
  final int late;
  final int leave;
  final double percentage;
  final double weekPercentage;
  final double monthPercentage;
  final List<StudentSubjectAttendanceModel> subjects;
  final List<AttendanceAggregateItemModel> weeklyAggregates;
  final List<AttendanceAggregateItemModel> monthlyAggregates;
  final List<AttendanceAggregateItemModel> yearlyAggregates;

  const StudentAttendanceSummaryModel({
    this.totalClasses = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.leave = 0,
    this.percentage = 0.0,
    this.weekPercentage = 0.0,
    this.monthPercentage = 0.0,
    this.subjects = const [],
    this.weeklyAggregates = const [],
    this.monthlyAggregates = const [],
    this.yearlyAggregates = const [],
  });

  factory StudentAttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    return StudentAttendanceSummaryModel(
      totalClasses: json['totalClasses'] is int
          ? json['totalClasses'] as int
          : int.tryParse(json['totalClasses']?.toString() ?? '0') ?? 0,
      present: json['present'] is int
          ? json['present'] as int
          : int.tryParse(json['present']?.toString() ?? '0') ?? 0,
      absent: json['absent'] is int
          ? json['absent'] as int
          : int.tryParse(json['absent']?.toString() ?? '0') ?? 0,
      late: json['late'] is int
          ? json['late'] as int
          : int.tryParse(json['late']?.toString() ?? '0') ?? 0,
      leave: json['leave'] is int
          ? json['leave'] as int
          : int.tryParse(json['leave']?.toString() ?? '0') ?? 0,
      percentage: json['percentage'] is num
          ? (json['percentage'] as num).toDouble()
          : double.tryParse(json['percentage']?.toString() ?? '0') ?? 0.0,
      weekPercentage: json['weekPercentage'] is num
          ? (json['weekPercentage'] as num).toDouble()
          : double.tryParse(json['weekPercentage']?.toString() ?? '0') ?? 0.0,
      monthPercentage: json['monthPercentage'] is num
          ? (json['monthPercentage'] as num).toDouble()
          : double.tryParse(json['monthPercentage']?.toString() ?? '0') ?? 0.0,
      subjects: json['subjects'] is List
          ? (json['subjects'] as List)
              .map((e) => StudentSubjectAttendanceModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      weeklyAggregates: json['weeklyAggregates'] is List
          ? (json['weeklyAggregates'] as List)
              .map((e) => AttendanceAggregateItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      monthlyAggregates: json['monthlyAggregates'] is List
          ? (json['monthlyAggregates'] as List)
              .map((e) => AttendanceAggregateItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      yearlyAggregates: json['yearlyAggregates'] is List
          ? (json['yearlyAggregates'] as List)
              .map((e) => AttendanceAggregateItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'totalClasses': totalClasses,
    'present': present,
    'absent': absent,
    'late': late,
    'leave': leave,
    'percentage': percentage,
    'weekPercentage': weekPercentage,
    'monthPercentage': monthPercentage,
    'subjects': subjects.map((s) => s.toJson()).toList(),
    'weeklyAggregates': weeklyAggregates.map((a) => a.toJson()).toList(),
    'monthlyAggregates': monthlyAggregates.map((a) => a.toJson()).toList(),
    'yearlyAggregates': yearlyAggregates.map((a) => a.toJson()).toList(),
    'weekly_aggregates': weeklyAggregates.map((a) => a.toJson()).toList(),
    'monthly_aggregates': monthlyAggregates.map((a) => a.toJson()).toList(),
    'yearly_aggregates': yearlyAggregates.map((a) => a.toJson()).toList(),
  };
}

class StudentAttendanceHistoryItemModel {
  final String id;
  final String status;
  final String? reason;
  final String attendanceDate;
  final String? attendanceMode;
  final String? subjectName;

  const StudentAttendanceHistoryItemModel({
    required this.id,
    required this.status,
    this.reason,
    required this.attendanceDate,
    this.attendanceMode,
    this.subjectName,
  });

  DateTime? get parsedDate => DateTime.tryParse(attendanceDate);

  String get dateFormatted {
    try {
      final parsed = DateTime.tryParse(attendanceDate);
      if (parsed == null) return attendanceDate;
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final weekday = weekdays[parsed.weekday - 1];
      final month = months[parsed.month - 1];
      return '$weekday, $month ${parsed.day}, ${parsed.year}';
    } catch (_) {
      return attendanceDate;
    }
  }

  String get bsDateFormatted {
    try {
      final parsed = parsedDate;
      if (parsed == null) return '';
      return NepaliDateHelper.formatBs(parsed);
    } catch (_) {
      return '';
    }
  }

  String get dualDateFormatted {
    final bs = bsDateFormatted;
    return bs.isNotEmpty ? '$dateFormatted • $bs' : dateFormatted;
  }

  factory StudentAttendanceHistoryItemModel.fromJson(Map<String, dynamic> json) {
    return StudentAttendanceHistoryItemModel(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? 'PRESENT').toString(),
      reason: json['reason']?.toString(),
      attendanceDate: (json['attendance_date'] ?? json['date'] ?? '').toString(),
      attendanceMode: json['attendance_mode']?.toString(),
      subjectName: json['subject_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status,
    'reason': reason,
    'attendance_date': attendanceDate,
    'attendance_mode': attendanceMode,
    'subject_name': subjectName,
  };
}

class StudentAttendanceDataModel {
  final StudentAttendanceSummaryModel summary;
  final List<StudentAttendanceHistoryItemModel> history;

  const StudentAttendanceDataModel({
    this.summary = const StudentAttendanceSummaryModel(),
    this.history = const [],
  });

  factory StudentAttendanceDataModel.fromJson(Map<String, dynamic> json) {
    return StudentAttendanceDataModel(
      summary: json['summary'] != null
          ? StudentAttendanceSummaryModel.fromJson(json['summary'] as Map<String, dynamic>)
          : const StudentAttendanceSummaryModel(),
      history: json['history'] is List
          ? (json['history'] as List)
              .map((e) => StudentAttendanceHistoryItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'summary': summary.toJson(),
    'history': history.map((h) => h.toJson()).toList(),
  };
}
