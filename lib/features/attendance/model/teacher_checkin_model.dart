import 'package:sikshya_nexa/core/utils/date_formatter.dart';

class TeacherCheckInRecordModel {
  final String? id;
  final String? attendanceDate;
  final String? checkInFormatted;
  final String? checkOutFormatted;
  final String? checkInTime;
  final String? checkOutTime;
  final String status;
  final String? remarks;

  const TeacherCheckInRecordModel({
    this.id,
    this.attendanceDate,
    this.checkInFormatted,
    this.checkOutFormatted,
    this.checkInTime,
    this.checkOutTime,
    this.status = 'PRESENT',
    this.remarks,
  });

  bool get hasCheckedIn =>
      checkInFormatted != null && checkInFormatted!.isNotEmpty;
  bool get hasCheckedOut =>
      checkOutFormatted != null && checkOutFormatted!.isNotEmpty;

  factory TeacherCheckInRecordModel.fromJson(Map<String, dynamic> json) {
    return TeacherCheckInRecordModel(
      id: json['id']?.toString(),
      attendanceDate: (json['attendance_date'] ?? json['date'])?.toString(),
      checkInFormatted: (json['check_in_formatted'] ?? json['check_in_time'])
          ?.toString(),
      checkOutFormatted: (json['check_out_formatted'] ?? json['check_out_time'])
          ?.toString(),
      checkInTime: json['check_in_time']?.toString(),
      checkOutTime: json['check_out_time']?.toString(),
      status: (json['status'] ?? 'PRESENT').toString(),
      remarks: json['remarks']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'attendance_date': attendanceDate,
    'check_in_formatted': checkInFormatted,
    'check_out_formatted': checkOutFormatted,
    'check_in_time': checkInTime,
    'check_out_time': checkOutTime,
    'status': status,
    'remarks': remarks,
  };
}

class TeacherAttendanceAggregateItemModel {
  final String label;
  final String startDate;
  final String? endDate;
  final int totalDays;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;
  final double attendancePercentage;

  const TeacherAttendanceAggregateItemModel({
    required this.label,
    this.startDate = '',
    this.endDate,
    this.totalDays = 0,
    this.presentCount = 0,
    this.lateCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.attendancePercentage = 100.0,
  });

  factory TeacherAttendanceAggregateItemModel.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceAggregateItemModel(
      label: (json['label'] ?? '').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: json['endDate']?.toString(),
      totalDays: json['totalDays'] is int
          ? json['totalDays'] as int
          : int.tryParse(json['totalDays']?.toString() ?? '0') ?? 0,
      presentCount: json['presentCount'] is int
          ? json['presentCount'] as int
          : int.tryParse(json['presentCount']?.toString() ?? '0') ?? 0,
      lateCount: json['lateCount'] is int
          ? json['lateCount'] as int
          : int.tryParse(json['lateCount']?.toString() ?? '0') ?? 0,
      absentCount: json['absentCount'] is int
          ? json['absentCount'] as int
          : int.tryParse(json['absentCount']?.toString() ?? '0') ?? 0,
      leaveCount: json['leaveCount'] is int
          ? json['leaveCount'] as int
          : int.tryParse(json['leaveCount']?.toString() ?? '0') ?? 0,
      attendancePercentage: json['attendancePercentage'] is num
          ? (json['attendancePercentage'] as num).toDouble()
          : double.tryParse(json['attendancePercentage']?.toString() ?? '100') ?? 100.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'startDate': startDate,
    'endDate': endDate,
    'totalDays': totalDays,
    'presentCount': presentCount,
    'lateCount': lateCount,
    'absentCount': absentCount,
    'leaveCount': leaveCount,
    'attendancePercentage': attendancePercentage,
  };
}

class TeacherAttendanceSummaryModel {
  final int totalDays;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;
  final double attendancePercentage;
  final List<TeacherAttendanceAggregateItemModel> weeklyAggregates;
  final List<TeacherAttendanceAggregateItemModel> monthlyAggregates;
  final List<TeacherAttendanceAggregateItemModel> yearlyAggregates;

  const TeacherAttendanceSummaryModel({
    this.totalDays = 0,
    this.presentCount = 0,
    this.lateCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.attendancePercentage = 100.0,
    this.weeklyAggregates = const [],
    this.monthlyAggregates = const [],
    this.yearlyAggregates = const [],
  });

  factory TeacherAttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceSummaryModel(
      totalDays: json['totalDays'] is int
          ? json['totalDays'] as int
          : int.tryParse(json['totalDays']?.toString() ?? '0') ?? 0,
      presentCount: json['presentCount'] is int
          ? json['presentCount'] as int
          : int.tryParse(json['presentCount']?.toString() ?? '0') ?? 0,
      lateCount: json['lateCount'] is int
          ? json['lateCount'] as int
          : int.tryParse(json['lateCount']?.toString() ?? '0') ?? 0,
      absentCount: json['absentCount'] is int
          ? json['absentCount'] as int
          : int.tryParse(json['absentCount']?.toString() ?? '0') ?? 0,
      leaveCount: json['leaveCount'] is int
          ? json['leaveCount'] as int
          : int.tryParse(json['leaveCount']?.toString() ?? '0') ?? 0,
      attendancePercentage: json['attendancePercentage'] is num
          ? (json['attendancePercentage'] as num).toDouble()
          : double.tryParse(
                  json['attendancePercentage']?.toString() ?? '100',
                ) ??
                100.0,
      weeklyAggregates: json['weeklyAggregates'] is List
          ? (json['weeklyAggregates'] as List)
              .map((e) => TeacherAttendanceAggregateItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      monthlyAggregates: json['monthlyAggregates'] is List
          ? (json['monthlyAggregates'] as List)
              .map((e) => TeacherAttendanceAggregateItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      yearlyAggregates: json['yearlyAggregates'] is List
          ? (json['yearlyAggregates'] as List)
              .map((e) => TeacherAttendanceAggregateItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'totalDays': totalDays,
    'presentCount': presentCount,
    'lateCount': lateCount,
    'absentCount': absentCount,
    'leaveCount': leaveCount,
    'attendancePercentage': attendancePercentage,
    'weeklyAggregates': weeklyAggregates.map((a) => a.toJson()).toList(),
    'monthlyAggregates': monthlyAggregates.map((a) => a.toJson()).toList(),
    'yearlyAggregates': yearlyAggregates.map((a) => a.toJson()).toList(),
  };
}

class TeacherAttendanceHistoryItemModel {
  final String? id;
  final String date;
  final String dateFormatted;
  final String? checkInTime;
  final String? checkOutTime;
  final String status;
  final String? remarks;

  const TeacherAttendanceHistoryItemModel({
    this.id,
    required this.date,
    required this.dateFormatted,
    this.checkInTime,
    this.checkOutTime,
    this.status = 'PRESENT',
    this.remarks,
  });

  String get bsDateFormatted {
    try {
      final parsed = DateTime.tryParse(date);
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

  factory TeacherAttendanceHistoryItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeacherAttendanceHistoryItemModel(
      id: json['id']?.toString(),
      date: (json['date'] ?? json['attendance_date'] ?? '').toString(),
      dateFormatted: (json['date_formatted'] ?? json['date'] ?? '').toString(),
      checkInTime: json['check_in_time']?.toString(),
      checkOutTime: json['check_out_time']?.toString(),
      status: (json['status'] ?? 'PRESENT').toString(),
      remarks: json['remarks']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'date_formatted': dateFormatted,
    'check_in_time': checkInTime,
    'check_out_time': checkOutTime,
    'status': status,
    'remarks': remarks,
  };
}

class TeacherCheckInDataModel {
  final TeacherCheckInRecordModel? todayRecord;
  final TeacherAttendanceSummaryModel summary;
  final List<TeacherAttendanceHistoryItemModel> history;

  const TeacherCheckInDataModel({
    this.todayRecord,
    this.summary = const TeacherAttendanceSummaryModel(),
    this.history = const [],
  });

  factory TeacherCheckInDataModel.fromJson(Map<String, dynamic> json) {
    return TeacherCheckInDataModel(
      todayRecord: json['todayRecord'] is Map<String, dynamic>
          ? TeacherCheckInRecordModel.fromJson(
              json['todayRecord'] as Map<String, dynamic>,
            )
          : null,
      summary: json['summary'] is Map<String, dynamic>
          ? TeacherAttendanceSummaryModel.fromJson(
              json['summary'] as Map<String, dynamic>,
            )
          : const TeacherAttendanceSummaryModel(),
      history: json['history'] is List
          ? (json['history'] as List)
                .whereType<Map>()
                .map(
                  (e) => TeacherAttendanceHistoryItemModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'todayRecord': todayRecord?.toJson(),
    'summary': summary.toJson(),
    'history': history.map((h) => h.toJson()).toList(),
  };
}
