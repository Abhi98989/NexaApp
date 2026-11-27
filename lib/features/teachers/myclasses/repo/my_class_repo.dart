import '../model/lesson_plan_model.dart';
import '../model/my_class_model.dart';
import '../service/my_class_service.dart';

class MyClassRepository {
  final MyClassService _service;

  MyClassRepository({MyClassService? service})
      : _service = service ?? MyClassService();

  Future<List<MyClassModel>> getTeacherClasses() async {
    return await _service.fetchTeacherClasses();
  }

  Future<ClassLessonPlanResponse> getClassLessonPlan(String assignmentId) async {
    return await _service.fetchClassLessonPlan(assignmentId);
  }

  Future<LessonPlanChapterModel?> addChapter(
    String assignmentId, {
    required String title,
    String? description,
    String? startDate,
    String? endDate,
    int? allocatedPeriods,
  }) async {
    return await _service.addChapter(
      assignmentId,
      title: title,
      description: description,
      startDate: startDate,
      endDate: endDate,
      allocatedPeriods: allocatedPeriods,
    );
  }

  Future<LessonPlanTopicModel?> addTopic({
    required String chapterId,
    required String title,
    String? description,
    String? plannedDate,
    String? actualDate,
    int? allocatedPeriods,
  }) async {
    return await _service.addTopic(
      chapterId: chapterId,
      title: title,
      description: description,
      plannedDate: plannedDate,
      actualDate: actualDate,
      allocatedPeriods: allocatedPeriods,
    );
  }

  Future<bool> updateChapterOrTopic(
    String assignmentId, {
    required String type,
    required String itemId,
    String? title,
    String? description,
    String? status,
    String? startDate,
    String? endDate,
    String? plannedDate,
    String? actualDate,
    int? allocatedPeriods,
  }) async {
    return await _service.updateChapterOrTopic(
      assignmentId,
      type: type,
      itemId: itemId,
      title: title,
      description: description,
      status: status,
      startDate: startDate,
      endDate: endDate,
      plannedDate: plannedDate,
      actualDate: actualDate,
      allocatedPeriods: allocatedPeriods,
    );
  }

  Future<bool> deleteChapterOrTopic(
    String assignmentId, {
    required String type,
    required String itemId,
  }) async {
    return await _service.deleteChapterOrTopic(
      assignmentId,
      type: type,
      itemId: itemId,
    );
  }
}
