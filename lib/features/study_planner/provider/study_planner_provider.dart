import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../model/study_planner_models.dart';
import '../service/study_planner_service.dart';

class StudyPlannerProvider extends ChangeNotifier {
  final StudyPlannerService _service;

  StudyPlannerProvider({StudyPlannerService? service})
    : _service = service ?? StudyPlannerService();

  String _userId = 'default';
  bool _isLoading = false;

  List<StudyTaskModel> _tasks = [];
  List<StudyNoteModel> _notes = [];
  List<FocusSessionModel> _sessions = [];

  // Focus Timer state
  int _focusTotalSeconds = 25 * 60;
  int _focusRemainingSeconds = 25 * 60;
  bool _isTimerRunning = false;
  bool _isTimerPaused = false;
  String? _activeFocusSubject;
  Timer? _ticker;

  // Getters
  bool get isLoading => _isLoading;
  List<StudyTaskModel> get tasks => _tasks;
  List<StudyNoteModel> get notes => _notes;
  List<FocusSessionModel> get sessions => _sessions;

  int get focusTotalSeconds => _focusTotalSeconds;
  int get focusRemainingSeconds => _focusRemainingSeconds;
  bool get isTimerRunning => _isTimerRunning;
  bool get isTimerPaused => _isTimerPaused;
  String? get activeFocusSubject => _activeFocusSubject;

  double get timerProgress => _focusTotalSeconds > 0
      ? (_focusTotalSeconds - _focusRemainingSeconds) / _focusTotalSeconds
      : 0.0;

  String get formattedRemainingTime {
    final mins = (_focusRemainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_focusRemainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  List<StudyTaskModel> get activeTasks =>
      _tasks.where((t) => !t.isCompleted).toList();

  List<StudyTaskModel> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  List<StudyTaskModel> get overdueTasks =>
      _tasks.where((t) => t.isOverdue).toList();

  int get todayStudyMinutes {
    final now = DateTime.now();
    int mins = 0;
    for (final s in _sessions) {
      if (s.completedAt.year == now.year &&
          s.completedAt.month == now.month &&
          s.completedAt.day == now.day) {
        mins += s.durationMinutes;
      }
    }
    return mins;
  }

  List<String> get availableSubjects {
    final Set<String> subjects = {};
    for (final t in _tasks) {
      if (t.subject != null && t.subject!.trim().isNotEmpty) {
        subjects.add(t.subject!.trim());
      }
    }
    for (final n in _notes) {
      if (n.subject != null && n.subject!.trim().isNotEmpty) {
        subjects.add(n.subject!.trim());
      }
    }
    if (subjects.isEmpty) {
      return [
        'Mathematics',
        'Science',
        'English',
        'Nepali',
        'Social Studies',
        'Computer',
      ];
    }
    return subjects.toList();
  }

  // -------------------------------------------------------------
  // INITIALIZATION
  // -------------------------------------------------------------
  bool _disposed = false;

  Future<void> init(String userId) async {
    if (_userId == userId && (_tasks.isNotEmpty || _notes.isNotEmpty)) return;
    _userId = userId;
    _isLoading = true;
    if (!_disposed) notifyListeners();

    _tasks = await _service.loadTasks(_userId);
    _notes = await _service.loadNotes(_userId);
    _sessions = await _service.loadSessions(_userId);

    _isLoading = false;
    if (!_disposed) notifyListeners();
  }

  // -------------------------------------------------------------
  // TASKS ACTIONS
  // -------------------------------------------------------------
  Future<void> addTask({
    required String title,
    String description = '',
    String? subject,
    required DateTime startDate,
    required DateTime targetFinishDate,
    String priority = 'medium',
  }) async {
    final task = StudyTaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      subject: subject,
      startDate: startDate,
      targetFinishDate: targetFinishDate,
      priority: priority,
    );

    _tasks.insert(0, task);
    notifyListeners();
    await _service.saveTasks(_userId, _tasks);
  }

  Future<void> updateTask(StudyTaskModel updated) async {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tasks[index] = updated;
      notifyListeners();
      await _service.saveTasks(_userId, _tasks);
    }
  }

  Future<void> toggleTaskCompleted(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final t = _tasks[index];
      _tasks[index] = t.copyWith(isCompleted: !t.isCompleted);
      notifyListeners();
      await _service.saveTasks(_userId, _tasks);
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
    await _service.saveTasks(_userId, _tasks);
  }

  // -------------------------------------------------------------
  // NOTES ACTIONS
  // -------------------------------------------------------------
  Future<void> addNote({
    required String title,
    required String content,
    String? subject,
    int colorHex = 0xFF064E3B,
  }) async {
    final note = StudyNoteModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      subject: subject,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      colorHex: colorHex,
    );

    _notes.insert(0, note);
    notifyListeners();
    await _service.saveNotes(_userId, _notes);
  }

  Future<void> updateNote(StudyNoteModel updated) async {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index != -1) {
      _notes[index] = updated.copyWith(updatedAt: DateTime.now());
      notifyListeners();
      await _service.saveNotes(_userId, _notes);
    }
  }

  Future<void> deleteNote(String noteId) async {
    _notes.removeWhere((n) => n.id == noteId);
    notifyListeners();
    await _service.saveNotes(_userId, _notes);
  }

  // -------------------------------------------------------------
  // FOCUS TIMER ACTIONS
  // -------------------------------------------------------------
  void setFocusDuration(int minutes, {String? subject}) {
    _ticker?.cancel();
    _focusTotalSeconds = minutes * 60;
    _focusRemainingSeconds = _focusTotalSeconds;
    _isTimerRunning = false;
    _isTimerPaused = false;
    _activeFocusSubject = subject;
    notifyListeners();
  }

  void startFocusTimer(int minutes, {String? subject}) {
    _ticker?.cancel();
    _focusTotalSeconds = minutes * 60;
    _focusRemainingSeconds = _focusTotalSeconds;
    _isTimerRunning = true;
    _isTimerPaused = false;
    _activeFocusSubject = subject;
    notifyListeners();

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_focusRemainingSeconds > 0) {
        _focusRemainingSeconds--;
        notifyListeners();
      } else {
        _onFocusComplete();
      }
    });
  }

  void pauseFocusTimer() {
    _ticker?.cancel();
    _isTimerRunning = false;
    _isTimerPaused = true;
    notifyListeners();
  }

  void resumeFocusTimer() {
    if (_isTimerRunning || _focusRemainingSeconds <= 0) return;
    _ticker?.cancel();
    _isTimerRunning = true;
    _isTimerPaused = false;
    if (!_disposed) notifyListeners();

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      if (_focusRemainingSeconds > 0) {
        _focusRemainingSeconds--;
        notifyListeners();
      } else {
        _onFocusComplete();
      }
    });
  }

  void resetFocusTimer() {
    _ticker?.cancel();
    _isTimerRunning = false;
    _isTimerPaused = false;
    _focusRemainingSeconds = _focusTotalSeconds;
    notifyListeners();
  }

  Future<void> _onFocusComplete() async {
    _ticker?.cancel();
    _isTimerRunning = false;
    _isTimerPaused = false;
    _focusRemainingSeconds =
        _focusTotalSeconds; // reset so next run works cleanly
    final completedDuration = _focusTotalSeconds ~/ 60;

    final session = FocusSessionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: _activeFocusSubject,
      durationMinutes: completedDuration > 0 ? completedDuration : 1,
      completedAt: DateTime.now(),
    );

    _sessions.insert(0, session);
    notifyListeners();

    await _service.saveSessions(_userId, _sessions);
    await _service.triggerFocusCompleteAlarm(
      durationMinutes: completedDuration,
      subject: _activeFocusSubject,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}
