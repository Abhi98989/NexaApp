import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../model/lesson_plan_model.dart';
import '../model/my_class_model.dart';
import '../repo/my_class_repo.dart';

class MyClassProvider extends ChangeNotifier {
  final MyClassRepository _repo = MyClassRepository();
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  DateTime _selectedDate = DateTime.now();
  String _searchQuery = '';
  String? _filterStatus;
  List<MyClassModel> _classes = [];
  bool _isLoading = false;
  String? _error;

  // Lesson Plan state
  ClassLessonPlanResponse? _currentLessonPlan;
  bool _isLoadingLessonPlan = false;
  String? _lessonPlanError;
  final Map<String, ClassLessonPlanResponse> _lessonPlansCache = {};
  String? _selectedClassId;

  MyClassProvider() {
    _hydrateFromCache();
  }

  void _hydrateFromCache() {
    try {
      final cachedStr = LocalStorage().getDataSync('cached_teacher_classes');
      if (cachedStr is String && cachedStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStr) as List<dynamic>;
        _classes = decoded
            .map((item) => MyClassModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
  }

  DateTime get selectedDate => _selectedDate;
  String get searchQuery => _searchQuery;
  String? get filterStatus => _filterStatus;
  List<MyClassModel> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ClassLessonPlanResponse? get currentLessonPlan => _currentLessonPlan;
  bool get isLoadingLessonPlan => _isLoadingLessonPlan;
  String? get lessonPlanError => _lessonPlanError;
  Map<String, ClassLessonPlanResponse> get lessonPlansCache =>
      _lessonPlansCache;
  String? get selectedClassId => _selectedClassId;

  void setSelectedClassId(String? classId) {
    if (_selectedClassId == classId) return;
    _selectedClassId = classId;
    if (classId != null && classId.isNotEmpty) {
      if (_lessonPlansCache.containsKey(classId)) {
        _currentLessonPlan = _lessonPlansCache[classId];
        notifyListeners();
      } else {
        loadLessonPlan(classId);
      }
    } else {
      notifyListeners();
    }
  }

  Future<void> loadClasses({bool silent = false}) async {
    final hasData = _classes.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      _classes = await _repo.getTeacherClasses();
      try {
        final jsonStr = jsonEncode(_classes.map((c) => c.toJson()).toList());
        LocalStorage().saveData('cached_teacher_classes', jsonStr);
      } catch (_) {}
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedDate(DateTime date) {
    if (_selectedDate.year != date.year ||
        _selectedDate.month != date.month ||
        _selectedDate.day != date.day) {
      _selectedDate = date;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterStatus(String? status) {
    _filterStatus = status;
    notifyListeners();
  }

  /// Returns classes scheduled for the selected date's day of week, or all assigned classes
  List<MyClassModel> get classesForSelectedDay {
    final weekday = _selectedDate.weekday; // 1 = Mon, 7 = Sun
    final dayClasses = _classes.where((c) {
      if (c.periods.isEmpty) return true;
      return c.periods.any((p) => p.dayOfWeek == weekday);
    }).toList();

    return dayClasses.isNotEmpty ? dayClasses : _classes;
  }

  List<MyClassModel> get filteredClasses {
    final baseList = classesForSelectedDay;

    return baseList.where((item) {
      // 1. Status Filter
      if (_filterStatus != null && item.status != _filterStatus) {
        return false;
      }

      // 2. Search Query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle = item.title.toLowerCase().contains(query);
        final matchesClass = item.className.toLowerCase().contains(query);
        final matchesSubject = item.subject.toLowerCase().contains(query);
        if (!matchesTitle && !matchesClass && !matchesSubject) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  int get totalClassesCount => _classes.length;
  int get completedClassesCount =>
      _classes.where((c) => c.status == 'Completed').length;
  int get totalStudentsCount =>
      _classes.fold(0, (sum, item) => sum + item.studentCount);

  // ============ LESSON PLAN METHODS ============

  Future<void> loadLessonPlan(
    String assignmentId, {
    bool force = false,
    bool silent = false,
  }) async {
    _selectedClassId = assignmentId;
    if (!force && _lessonPlansCache.containsKey(assignmentId)) {
      _currentLessonPlan = _lessonPlansCache[assignmentId];
      notifyListeners();
      return;
    }
    if (!silent) {
      _isLoadingLessonPlan = true;
      _lessonPlanError = null;
      notifyListeners();
    }

    try {
      final plan = await _repo.getClassLessonPlan(assignmentId);
      _currentLessonPlan = plan;
      _lessonPlansCache[assignmentId] = plan;
    } catch (e) {
      _lessonPlanError = e.toString();
    } finally {
      _isLoadingLessonPlan = false;
      notifyListeners();
    }
  }

  Future<bool> toggleTopicCompletion(
    String assignmentId,
    String topicId,
    bool currentStatus,
  ) async {
    final newStatus = currentStatus ? 'pending' : 'completed';

    // Optimistic UI update
    if (_currentLessonPlan != null) {
      final updatedChapters = _currentLessonPlan!.chapters.map((ch) {
        final updatedTopics = ch.topics.map((t) {
          if (t.id == topicId) {
            return t.copyWith(status: newStatus);
          }
          return t;
        }).toList();
        return LessonPlanChapterModel(
          id: ch.id,
          lessonPlanId: ch.lessonPlanId,
          title: ch.title,
          description: ch.description,
          orderIndex: ch.orderIndex,
          startDate: ch.startDate,
          endDate: ch.endDate,
          allocatedPeriods: ch.allocatedPeriods,
          status: ch.status,
          topics: updatedTopics,
        );
      }).toList();

      _currentLessonPlan = ClassLessonPlanResponse(
        classInfo: _currentLessonPlan!.classInfo,
        chapters: updatedChapters,
        otherSubjects: _currentLessonPlan!.otherSubjects,
        todaysPlan: _currentLessonPlan!.todaysPlan,
      );
      _lessonPlansCache[assignmentId] = _currentLessonPlan!;
      notifyListeners();
    }

    try {
      final success = await _repo.updateChapterOrTopic(
        assignmentId,
        type: 'topic',
        itemId: topicId,
        status: newStatus,
      );
      if (!success) {
        // Revert on failure
        await loadLessonPlan(assignmentId, force: true);
      }
      return success;
    } catch (e) {
      await loadLessonPlan(assignmentId, force: true);
      return false;
    }
  }

  Future<bool> addChapter(
    String assignmentId, {
    required String title,
    String? description,
    String? startDate,
    String? endDate,
    int? allocatedPeriods,
  }) async {
    try {
      final newChapter = await _repo.addChapter(
        assignmentId,
        title: title,
        description: description,
        startDate: startDate,
        endDate: endDate,
        allocatedPeriods: allocatedPeriods,
      );

      if (newChapter != null) {
        await loadLessonPlan(assignmentId, force: true);
        return true;
      }
      return false;
    } catch (e) {
      _lessonPlanError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addTopic(
    String assignmentId, {
    required String chapterId,
    required String title,
    String? description,
    String? plannedDate,
    String? actualDate,
    int? allocatedPeriods,
  }) async {
    try {
      final newTopic = await _repo.addTopic(
        chapterId: chapterId,
        title: title,
        description: description,
        plannedDate: plannedDate,
        actualDate: actualDate,
        allocatedPeriods: allocatedPeriods,
      );

      if (newTopic != null) {
        await loadLessonPlan(assignmentId, force: true);
        return true;
      }
      return false;
    } catch (e) {
      _lessonPlanError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateChapter(
    String assignmentId, {
    required String chapterId,
    String? title,
    String? description,
    String? status,
    String? startDate,
    String? endDate,
    int? allocatedPeriods,
  }) async {
    try {
      final success = await _repo.updateChapterOrTopic(
        assignmentId,
        type: 'chapter',
        itemId: chapterId,
        title: title,
        description: description,
        status: status,
        startDate: startDate,
        endDate: endDate,
        allocatedPeriods: allocatedPeriods,
      );
      if (success) {
        await loadLessonPlan(assignmentId, force: true);
      }
      return success;
    } catch (e) {
      _lessonPlanError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTopic(
    String assignmentId, {
    required String topicId,
    String? title,
    String? description,
    String? status,
    String? plannedDate,
    String? actualDate,
    int? allocatedPeriods,
  }) async {
    try {
      final success = await _repo.updateChapterOrTopic(
        assignmentId,
        type: 'topic',
        itemId: topicId,
        title: title,
        description: description,
        status: status,
        plannedDate: plannedDate,
        actualDate: actualDate,
        allocatedPeriods: allocatedPeriods,
      );
      if (success) {
        await loadLessonPlan(assignmentId, force: true);
      }
      return success;
    } catch (e) {
      _lessonPlanError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteChapter(String assignmentId, String chapterId) async {
    try {
      final success = await _repo.deleteChapterOrTopic(
        assignmentId,
        type: 'chapter',
        itemId: chapterId,
      );
      if (success) {
        await loadLessonPlan(assignmentId, force: true);
      }
      return success;
    } catch (e) {
      _lessonPlanError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTopic(String assignmentId, String topicId) async {
    try {
      final success = await _repo.deleteChapterOrTopic(
        assignmentId,
        type: 'topic',
        itemId: topicId,
      );
      if (success) {
        await loadLessonPlan(assignmentId, force: true);
      }
      return success;
    } catch (e) {
      _lessonPlanError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
