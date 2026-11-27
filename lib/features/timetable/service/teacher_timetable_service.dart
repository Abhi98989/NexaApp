import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/teacher_timetable_model.dart';

class TeacherTimetableResult {
  final List<TeacherTimetablePeriodModel> periods;
  final List<TeacherSubstitutionModel> substitutions;

  const TeacherTimetableResult({
    required this.periods,
    required this.substitutions,
  });
}

class TeacherTimetableService {
  final THttpHelper _httpHelper;

  TeacherTimetableService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetches all timetable periods and substitutions assigned to the current teacher
  Future<TeacherTimetableResult> fetchTimetable() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.teacherTimetable);
      if (kDebugMode) {
        debugPrint('📥 Teacher Timetable Response: ${response.data}');
      }

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map<String, dynamic>) {
          final dataObj = (resData['data'] is Map<String, dynamic>)
              ? resData['data'] as Map<String, dynamic>
              : resData;
          final periodsList = dataObj['periods'];
          final subsList = dataObj['substitutions'];

          List<TeacherTimetablePeriodModel> periods = [];
          if (periodsList is List) {
            periods = periodsList
                .map((p) => TeacherTimetablePeriodModel.fromJson(
                      p as Map<String, dynamic>,
                    ))
                .toList();
          }

          List<TeacherSubstitutionModel> substitutions = [];
          if (subsList is List) {
            substitutions = subsList
                .map((s) => TeacherSubstitutionModel.fromJson(
                      s as Map<String, dynamic>,
                    ))
                .toList();
          }

          return TeacherTimetableResult(
            periods: periods,
            substitutions: substitutions,
          );
        }
      }

      return const TeacherTimetableResult(periods: [], substitutions: []);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching teacher timetable: $e');
      }
      rethrow;
    }
  }
}
