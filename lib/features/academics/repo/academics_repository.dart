import '../model/lesson_plan_model.dart';
import '../model/syllabus_model.dart';

class AcademicsRepository {
  Future<List<LessonPlanModel>> fetchLessonPlans(String classId) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock delay
    return [
      LessonPlanModel(
        id: '1',
        classId: classId,
        subject: 'Mathematics',
        topic: 'Algebra - Linear Equations',
        date: '2026-06-25',
        description: 'Introduction to linear equations in one variable.',
        isCompleted: false,
      ),
      LessonPlanModel(
        id: '2',
        classId: classId,
        subject: 'Science',
        topic: 'Photosynthesis',
        date: '2026-06-24',
        description: 'Understanding the process of photosynthesis in plants.',
        isCompleted: true,
      ),
    ];
  }

  Future<bool> createLessonPlan(LessonPlanModel plan) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock backend call
    return true;
  }

  Future<List<SyllabusModel>> fetchSyllabusProgress(String classId) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock delay
    return [
      SyllabusModel(
        id: '1',
        subject: 'Mathematics',
        totalTopics: '20',
        completedTopics: '12',
        completionPercentage: 0.6, // 60%
      ),
      SyllabusModel(
        id: '2',
        subject: 'Science',
        totalTopics: '15',
        completedTopics: '15',
        completionPercentage: 1.0, // 100%
      ),
      SyllabusModel(
        id: '3',
        subject: 'English',
        totalTopics: '10',
        completedTopics: '2',
        completionPercentage: 0.2, // 20%
      ),
    ];
  }
}
