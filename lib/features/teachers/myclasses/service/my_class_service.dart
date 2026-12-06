import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/lesson_plan_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/my_class_model.dart';

class MyClassService {
  final THttpHelper _httpHelper;

  MyClassService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetches the teacher's assigned classes and weekly period schedules
  Future<List<MyClassModel>> fetchTeacherClasses() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.teacherClasses);
      if (kDebugMode) {
        debugPrint('📥 Teacher Classes Response: ${response.data}');
      }

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map<String, dynamic>) {
          final classesList = resData['classes'];
          if (classesList is List) {
            return classesList
                .whereType<Map>()
                .map((c) => MyClassModel.fromJson(Map<String, dynamic>.from(c)))
                .toList();
          }
        }
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching teacher classes: $e');
      }
      rethrow;
    }
  }

  /// Fetches full syllabus & lesson plan details for a specific class assignment
  Future<ClassLessonPlanResponse> fetchClassLessonPlan(
    String assignmentId,
  ) async {
    try {
      final endpoint = ApiEndpoints.teacherClassLessonPlan(assignmentId);
      final response = await _httpHelper.get(endpoint);
      if (kDebugMode) {
        debugPrint('📥 Class Lesson Plan Response: ${response.data}');
      }

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map<String, dynamic>) {
          return ClassLessonPlanResponse.fromJson(resData);
        }
      }

      return const ClassLessonPlanResponse();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching class lesson plan: $e');
      }
      rethrow;
    }
  }

  /// Adds a new chapter to the class lesson plan
  Future<LessonPlanChapterModel?> addChapter(
    String assignmentId, {
    required String title,
    String? description,
    String? startDate,
    String? endDate,
    int? allocatedPeriods,
  }) async {
    try {
      final endpoint = ApiEndpoints.teacherClassLessonPlan(assignmentId);
      final Map<String, dynamic> body = {'title': title};
      if (description != null) body['description'] = description;
      if (startDate != null) body['start_date'] = startDate;
      if (endDate != null) body['end_date'] = endDate;
      if (allocatedPeriods != null) body['allocated_periods'] = allocatedPeriods;

      final response = await _httpHelper.post(endpoint, data: body);
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map<String, dynamic>) {
          final chapterMap = resData['chapter'] ??
              resData['data'] ??
              (resData.containsKey('id') ? resData : null);
          if (chapterMap is Map<String, dynamic>) {
            return LessonPlanChapterModel.fromJson(chapterMap);
          }
        }
        return LessonPlanChapterModel(id: '', lessonPlanId: '', title: title);
      }

      throw Exception(response.error ?? 'Failed to add chapter');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error adding chapter: $e');
      }
      rethrow;
    }
  }

  /// Adds a new topic to a chapter
  Future<LessonPlanTopicModel?> addTopic({
    required String chapterId,
    required String title,
    String? description,
    String? plannedDate,
    String? actualDate,
    int? allocatedPeriods,
  }) async {
    try {
      final endpoint = ApiEndpoints.teacherAddTopic;
      final Map<String, dynamic> body = {
        'chapterId': chapterId,
        'title': title,
      };
      if (description != null) body['description'] = description;
      if (plannedDate != null) body['planned_date'] = plannedDate;
      if (actualDate != null) body['actual_date'] = actualDate;
      if (allocatedPeriods != null) {
        body['allocated_periods'] = allocatedPeriods;
      }

      final response = await _httpHelper.post(endpoint, data: body);
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map<String, dynamic>) {
          final topicMap = resData['topic'] ??
              resData['data'] ??
              (resData.containsKey('id') ? resData : null);
          if (topicMap is Map<String, dynamic>) {
            return LessonPlanTopicModel.fromJson(topicMap);
          }
        }
        return LessonPlanTopicModel(id: '', chapterId: chapterId, title: title);
      }

      throw Exception(response.error ?? 'Failed to add topic');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error adding topic: $e');
      }
      rethrow;
    }
  }

  /// Updates chapter or topic details / toggles completion status
  Future<bool> updateChapterOrTopic(
    String assignmentId, {
    required String type, // 'chapter' or 'topic'
    required String itemId,
    String? title,
    String? description,
    String? status, // 'completed', 'in_progress', 'pending'
    String? startDate,
    String? endDate,
    String? plannedDate,
    String? actualDate,
    int? allocatedPeriods,
  }) async {
    try {
      final endpoint = ApiEndpoints.teacherClassLessonPlan(assignmentId);
      final Map<String, dynamic> body = {
        'type': type,
        'itemId': itemId,
      };
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (status != null) body['status'] = status;
      if (startDate != null) body['start_date'] = startDate;
      if (endDate != null) body['end_date'] = endDate;
      if (plannedDate != null) body['planned_date'] = plannedDate;
      if (actualDate != null) body['actual_date'] = actualDate;
      if (allocatedPeriods != null) body['allocated_periods'] = allocatedPeriods;

      final response = await _httpHelper.put(endpoint, data: body);
      if (response.isSuccess) return true;

      throw Exception(response.error ?? 'Failed to update $type');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error updating $type: $e');
      }
      rethrow;
    }
  }

  /// Deletes a chapter or topic from the lesson plan
  Future<bool> deleteChapterOrTopic(
    String assignmentId, {
    required String type, // 'chapter' or 'topic'
    required String itemId,
  }) async {
    try {
      final endpoint =
          '${ApiEndpoints.teacherClassLessonPlan(assignmentId)}?type=$type&itemId=$itemId';
      final response = await _httpHelper.delete(endpoint);
      if (response.isSuccess) return true;

      throw Exception(response.error ?? 'Failed to delete $type');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error deleting $type: $e');
      }
      rethrow;
    }
  }
}
