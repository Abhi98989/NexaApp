import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/student_progress_model.dart';

class StudentProgressService {
  final THttpHelper _httpHelper;

  StudentProgressService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  Future<StudentProgressDataModel> fetchStudentProgress() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentProgress);
      if (kDebugMode) {
        debugPrint('📥 Student Progress Response: ${response.data}');
      }

      if (response.data != null && response.data is Map) {
        final map = Map<String, dynamic>.from(response.data as Map);
        if (map.containsKey('data') && map['data'] is Map) {
          return StudentProgressDataModel.fromJson(
            Map<String, dynamic>.from(map['data'] as Map),
          );
        }
        return StudentProgressDataModel.fromJson(map);
      }

      return const StudentProgressDataModel(
        studentName: 'Student',
        overallProgress: 0,
        completedTopics: 0,
        inProgressTopics: 0,
        upcomingTopics: 0,
        subjectProgress: [],
        todaySchedule: [],
        mySubjects: [],
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching student progress: $e');
      }
      rethrow;
    }
  }
}
