import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/student_timetable_model.dart';
import '../repo/student_timetable_repo.dart';

class StudentTimetableProvider extends ChangeNotifier {
  final StudentTimetableRepository _repo;

  StudentTimetableProvider({StudentTimetableRepository? repo})
    : _repo = repo ?? StudentTimetableRepository() {
    final now = DateTime.now();
    _selectedDay = now.weekday % 7; // Sunday is 0
    _hydrateFromCache();
  }

  void _hydrateFromCache() {
    try {
      final cachedStr = LocalStorage().getDataSync('cached_student_timetable');
      if (cachedStr is String && cachedStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStr) as Map<String, dynamic>;
        _data = StudentTimetableDataModel.fromJson(decoded);
      }
    } catch (_) {}
  }

  StudentTimetableDataModel _data = const StudentTimetableDataModel();
  bool _isLoading = false;
  String? _errorMessage;
  int _selectedDay = 1; // Default Monday (1)

  // Getters
  StudentTimetableDataModel get data => _data;
  List<StudentTimetablePeriodModel> get allPeriods => _data.periods;
  StudentInfoModel? get studentInfo => _data.studentInfo;
  ClassTeacherModel? get classTeacher => _data.classTeacher;
  List<StudentAssignmentItemModel> get assignments => _data.assignments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedDay => _selectedDay;

  List<StudentTimetablePeriodModel> get selectedDayPeriods {
    final list = _data.periods
        .where((p) => p.dayOfWeek == _selectedDay)
        .toList();
    list.sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
    return list;
  }

  List<StudentTimetablePeriodModel> get todaysPeriods {
    final today = DateTime.now().weekday % 7;
    final list = _data.periods.where((p) => p.dayOfWeek == today).toList();
    list.sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
    return list;
  }

  StudentTimetablePeriodModel? get currentClass {
    final now = DateTime.now();
    final today = now.weekday % 7;
    final periods = _data.periods.where((p) => p.dayOfWeek == today).toList();
    for (final p in periods) {
      if (p.isCurrent(now)) return p;
    }
    return null;
  }

  StudentTimetablePeriodModel? get nextClass {
    final now = DateTime.now();
    final today = now.weekday % 7;
    final periods = _data.periods.where((p) => p.dayOfWeek == today).toList();
    periods.sort(
      (a, b) => a.startTimeInMinutes.compareTo(b.startTimeInMinutes),
    );

    for (final p in periods) {
      if (p.isUpcoming(now)) return p;
    }
    return null;
  }

  int get distinctPeriodCount {
    if (_data.periods.isEmpty) return 8;
    int maxP = 0;
    for (final p in _data.periods) {
      if (p.periodNumber > maxP) maxP = p.periodNumber;
    }
    return maxP < 6 ? 6 : maxP;
  }

  void setSelectedDay(int day) {
    if (_selectedDay != day) {
      _selectedDay = day;
      notifyListeners();
    }
  }

  Future<void> fetchTimetable({bool silent = false}) async {
    final hasData = _data.periods.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _data = await _repo.getStudentTimetable();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      if (!silent || !hasData) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }
}
