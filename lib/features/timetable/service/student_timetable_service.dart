import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/student_timetable_model.dart';

class StudentTimetableService {
  final THttpHelper _httpHelper;

  StudentTimetableService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  Future<StudentTimetableDataModel> fetchStudentTimetable() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentTimetable);
      if (!response.isSuccess) {
        throw NetworkException(
          response.error ?? 'Failed to fetch timetable',
          statusCode: response.statusCode,
        );
      }

      if (response.data != null && response.data is Map) {
        final map = Map<String, dynamic>.from(response.data as Map);
        final rawData = (map.containsKey('data') && map['data'] is Map)
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;

        try {
          LocalStorage().saveData(
            'cached_student_timetable',
            jsonEncode(rawData),
          );
        } catch (_) {}

        return StudentTimetableDataModel.fromJson(rawData);
      }
      return const StudentTimetableDataModel();
    } catch (e) {
      debugPrint('Error fetching student timetable: $e.');
      if (NetworkException.isConnectivityError(e)) {
        final cachedStr = LocalStorage().getDataSync(
          'cached_student_timetable',
        );
        if (cachedStr is String && cachedStr.isNotEmpty) {
          try {
            final decoded = jsonDecode(cachedStr) as Map<String, dynamic>;
            return StudentTimetableDataModel.fromJson(decoded);
          } catch (_) {}
        }
      }
      rethrow;
    }
  }
}
