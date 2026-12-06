import '../model/lesson_plan_model.dart';
import '../model/syllabus_model.dart';

class AcademicsRepository {
  /// Legacy academics endpoint replaced by teacher/classes lesson-plan API.
  /// Returns honest empty lists instead of fabricated mock data.
  Future<List<LessonPlanModel>> fetchLessonPlans(String classId) async {
    return const [];
  }

  Future<bool> createLessonPlan(LessonPlanModel plan) async {
    return false;
  }

  Future<List<SyllabusModel>> fetchSyllabusProgress(String classId) async {
    return const [];
  }
}
