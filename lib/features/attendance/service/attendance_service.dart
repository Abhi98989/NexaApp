import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/attendance_assignment_model.dart';
import '../model/attendance_record_model.dart';
import '../model/teacher_checkin_model.dart';

class AttendanceService {
  final THttpHelper _httpHelper;

  AttendanceService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetch teacher assigned classes and subjects
  Future<Map<String, List<AttendanceAssignmentModel>>>
  fetchTeacherAssignments() async {
    final response = await _httpHelper.get(
      ApiEndpoints.teacherAttendanceAssignments,
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      Map<String, dynamic> data = {};
      if (resData is Map<String, dynamic>) {
        data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
      }

      final classList = data['classAssignments'] is List
          ? (data['classAssignments'] as List)
                .map(
                  (e) => AttendanceAssignmentModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList()
          : <AttendanceAssignmentModel>[];

      final readOnlyList = data['readOnlyClassAssignments'] is List
          ? (data['readOnlyClassAssignments'] as List)
                .map(
                  (e) {
                    final map = Map<String, dynamic>.from(e as Map);
                    map['canEdit'] = false;
                    return AttendanceAssignmentModel.fromJson(map);
                  },
                )
                .toList()
          : <AttendanceAssignmentModel>[];

      classList.addAll(readOnlyList);

      final subjectList = data['subjectAssignments'] is List
          ? (data['subjectAssignments'] as List)
                .map(
                  (e) => AttendanceAssignmentModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList()
          : <AttendanceAssignmentModel>[];

      return {'classAssignments': classList, 'subjectAssignments': subjectList};
    } else {
      throw Exception(response.error ?? 'Failed to load teacher assignments.');
    }
  }

  /// Fetch student attendance records for a class/section/subject and date
  Future<Map<String, dynamic>> fetchAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type, // 'DAILY' or 'SUBJECT'
  }) async {
    final params = <String>['classId=$classId', 'date=$date', 'type=$type'];
    if (sectionId != null &&
        sectionId.isNotEmpty &&
        sectionId.toLowerCase() != 'null' &&
        sectionId.toLowerCase() != 'none' &&
        sectionId.toLowerCase() != 'all' &&
        sectionId.toLowerCase() != 'undefined') {
      params.add('sectionId=$sectionId');
    }
    if (type == 'SUBJECT' &&
        subjectId != null &&
        subjectId.isNotEmpty &&
        subjectId.toLowerCase() != 'null' &&
        subjectId.toLowerCase() != 'none' &&
        subjectId.toLowerCase() != 'undefined') {
      params.add('subjectId=$subjectId');
    }

    final url = '${ApiEndpoints.teacherAttendanceRecords}?${params.join('&')}';
    final response = await _httpHelper.get(url);

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      Map<String, dynamic> data = {};
      if (resData is Map<String, dynamic>) {
        data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
      }

      final studentList = data['students'] is List
          ? (data['students'] as List)
                .map(
                  (e) =>
                      AttendanceRecordModel.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : <AttendanceRecordModel>[];

      return {
        'sessionId': data['sessionId']?.toString(),
        'students': studentList,
      };
    } else {
      throw Exception(response.error ?? 'Failed to load attendance records.');
    }
  }

  /// Save student attendance session records
  Future<String?> saveAttendanceRecords({
    required String classId,
    String? sectionId,
    String? subjectId,
    required String date,
    required String type, // 'DAILY' or 'SUBJECT'
    required List<AttendanceRecordModel> records,
  }) async {
    final cleanSectionId = (sectionId != null &&
            sectionId.isNotEmpty &&
            sectionId.toLowerCase() != 'null' &&
            sectionId.toLowerCase() != 'none' &&
            sectionId.toLowerCase() != 'all' &&
            sectionId.toLowerCase() != 'undefined')
        ? sectionId
        : null;
    final cleanSubjectId = (subjectId != null &&
            subjectId.isNotEmpty &&
            subjectId.toLowerCase() != 'null' &&
            subjectId.toLowerCase() != 'none' &&
            subjectId.toLowerCase() != 'undefined')
        ? subjectId
        : null;

    final payload = {
      'classId': classId,
      'sectionId': ?cleanSectionId,
      if (type == 'SUBJECT' && cleanSubjectId != null) 'subjectId': cleanSubjectId,
      'date': date,
      'type': type,
      'records': records.map((r) => r.toJson()).toList(),
    };

    final response = await _httpHelper.post(
      ApiEndpoints.teacherAttendanceRecords,
      data: payload,
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData['sessionId']?.toString();
      }
      return null;
    } else {
      throw Exception(response.error ?? 'Failed to save attendance records.');
    }
  }

  /// Fetch teacher self check-in status, summary, and history
  Future<TeacherCheckInDataModel> fetchTeacherCheckIn() async {
    final response = await _httpHelper.get(
      ApiEndpoints.teacherAttendanceCheckIn,
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      Map<String, dynamic> data = {};
      if (resData is Map<String, dynamic>) {
        data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
      }
      return TeacherCheckInDataModel.fromJson(data);
    } else {
      throw Exception(response.error ?? 'Failed to fetch check-in status.');
    }
  }

  /// Submit teacher punch in / out
  Future<Map<String, dynamic>> submitTeacherCheckIn({
    required String action, // 'CHECK_IN' or 'CHECK_OUT'
    double? latitude,
    double? longitude,
  }) async {
    final payload = <String, dynamic>{'action': action};
    if (latitude != null) payload['latitude'] = latitude;
    if (longitude != null) payload['longitude'] = longitude;

    final response = await _httpHelper.post(
      ApiEndpoints.teacherAttendanceCheckIn,
      data: payload,
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData;
      }
      return {'success': true};
    } else {
      throw Exception(response.error ?? 'Failed to submit $action.');
    }
  }
}
