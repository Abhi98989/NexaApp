import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/exam_models.dart';

class TeacherExamService {
  final THttpHelper _httpHelper;

  TeacherExamService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetches teacher exam overview data, routines, duties, and registers.
  /// If [examId] is provided, also retrieves student mark entries for that register.
  Future<TeacherExamPayloadModel> fetchTeacherExams({String? examId}) async {
    try {
      final endpoint = examId != null && examId.isNotEmpty
          ? ApiEndpoints.teacherExamMarksEntry(examId)
          : ApiEndpoints.teacherExams;

      final response = await _httpHelper.get(endpoint);
      if (kDebugMode) {
        debugPrint('📥 Teacher Exams Response: ${response.data}');
      }

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map) {
          final map = Map<String, dynamic>.from(resData);
          final rawData = map['data'] ?? map;
          if (rawData is Map) {
            return TeacherExamPayloadModel.fromJson(
              Map<String, dynamic>.from(rawData),
            );
          }
        }
      }

      return const TeacherExamPayloadModel();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching teacher exams: $e');
      }
      rethrow;
    }
  }

  /// Saves draft marks or submits marks for administrative review.
  Future<bool> saveMarks({
    required String examId,
    required List<Map<String, dynamic>> marks,
    bool submit = false,
  }) async {
    try {
      final payload = {
        'action': submit ? 'submit_marks' : 'save_marks',
        'examId': examId,
        'marks': marks,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.teacherExams,
        data: payload,
      );

      if (kDebugMode) {
        debugPrint('📥 Save Marks Response: ${response.data}');
      }
      return response.isSuccess;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error saving teacher exam marks: $e');
      }
      rethrow;
    }
  }

  /// Marks invigilation duty completed.
  Future<bool> completeGuardDuty(String dutyId) async {
    try {
      final payload = {'action': 'complete_guard', 'dutyId': dutyId};

      final response = await _httpHelper.post(
        ApiEndpoints.teacherExams,
        data: payload,
      );

      if (kDebugMode) {
        debugPrint('📥 Complete Duty Response: ${response.data}');
      }
      return response.isSuccess;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error completing invigilation duty: $e');
      }
      rethrow;
    }
  }
}
