import 'package:material_ui/material_ui.dart';
import '../model/lesson_plan_model.dart';
import '../model/syllabus_model.dart';
import '../repo/academics_repository.dart';

class AcademicsProvider with ChangeNotifier {
  final AcademicsRepository _repository = AcademicsRepository();

  List<LessonPlanModel> _lessonPlans = [];
  List<LessonPlanModel> get lessonPlans => _lessonPlans;

  List<SyllabusModel> _syllabusList = [];
  List<SyllabusModel> get syllabusList => _syllabusList;

  bool _isLoadingLessons = false;
  bool get isLoadingLessons => _isLoadingLessons;

  bool _isLoadingSyllabus = false;
  bool get isLoadingSyllabus => _isLoadingSyllabus;

  Future<void> loadLessonPlans(String classId) async {
    _isLoadingLessons = true;
    notifyListeners();

    try {
      _lessonPlans = await _repository.fetchLessonPlans(classId);
    } catch (e) {
      debugPrint("Error loading lesson plans: \$e");
    } finally {
      _isLoadingLessons = false;
      notifyListeners();
    }
  }

  Future<bool> addLessonPlan(LessonPlanModel plan) async {
    _isLoadingLessons = true;
    notifyListeners();

    try {
      bool success = await _repository.createLessonPlan(plan);
      if (success) {
        _lessonPlans.add(plan);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error creating lesson plan: \$e");
      return false;
    } finally {
      _isLoadingLessons = false;
      notifyListeners();
    }
  }

  Future<void> loadSyllabusProgress(String classId) async {
    _isLoadingSyllabus = true;
    notifyListeners();

    try {
      _syllabusList = await _repository.fetchSyllabusProgress(classId);
    } catch (e) {
      debugPrint("Error loading syllabus: \$e");
    } finally {
      _isLoadingSyllabus = false;
      notifyListeners();
    }
  }
}
