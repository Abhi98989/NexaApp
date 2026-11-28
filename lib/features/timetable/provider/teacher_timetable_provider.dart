import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../core/storage/local_storage_service.dart';
import '../model/teacher_timetable_model.dart';
import '../repo/teacher_timetable_repo.dart';

class TeacherTimetableProvider extends ChangeNotifier {
  final TeacherTimetableRepository _repo;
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

  TeacherTimetableProvider({TeacherTimetableRepository? repo})
    : _repo = repo ?? TeacherTimetableRepository() {
    _selectedDay = DateTime.now().weekday % 7; // 0 = Sun, 1 = Mon ...
    _hydrateFromCache();
  }

  void _hydrateFromCache() {
    try {
      final cachedPeriodsStr = LocalStorage().getDataSync(
        'cached_teacher_periods',
      );
      if (cachedPeriodsStr is String && cachedPeriodsStr.isNotEmpty) {
        final decoded = jsonDecode(cachedPeriodsStr) as List<dynamic>;
        _periods = decoded
            .map(
              (item) => TeacherTimetablePeriodModel.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList();
      }

      final cachedSubsStr = LocalStorage().getDataSync(
        'cached_teacher_substitutions',
      );
      if (cachedSubsStr is String && cachedSubsStr.isNotEmpty) {
        final decoded = jsonDecode(cachedSubsStr) as List<dynamic>;
        _substitutions = decoded
            .map(
              (item) => TeacherSubstitutionModel.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList();
      }
    } catch (_) {}
  }

  List<TeacherTimetablePeriodModel> _periods = [];
  List<TeacherSubstitutionModel> _substitutions = [];
  bool _isLoading = false;
  String? _error;

  int _selectedDay = 0; // 0..6
  String _selectedProgram = 'All Programs';
  String _selectedClass = 'All Classes';
  String _selectedSection = 'All Sections';

  // Getters
  List<TeacherTimetablePeriodModel> get allPeriods => _periods;
  List<TeacherSubstitutionModel> get allSubstitutions => _substitutions;
  List<TeacherSubstitutionModel> get myProxyDuties =>
      _substitutions.where((s) => s.isProxyForMe).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get selectedDay => _selectedDay;
  String get selectedProgram => _selectedProgram;
  String get selectedClass => _selectedClass;
  String get selectedSection => _selectedSection;

  int get currentDayIndex => DateTime.now().weekday % 7;

  // Filtered periods
  List<TeacherTimetablePeriodModel> get filteredPeriods {
    return _periods.where((p) {
      if (_selectedProgram != 'All Programs' &&
          p.programName != _selectedProgram) {
        return false;
      }
      if (_selectedClass != 'All Classes' && p.className != _selectedClass) {
        return false;
      }
      if (_selectedSection != 'All Sections' &&
          p.sectionName != _selectedSection) {
        return false;
      }
      return true;
    }).toList();
  }

  // Periods for currently selected day tab
  List<TeacherTimetablePeriodModel> get selectedDayPeriods {
    final list = filteredPeriods
        .where((p) => p.dayOfWeek == _selectedDay)
        .toList();
    list.sort((a, b) => a.startTimeInMinutes.compareTo(b.startTimeInMinutes));
    return list;
  }

  // Today's periods
  List<TeacherTimetablePeriodModel> get todaysPeriods {
    final list = filteredPeriods
        .where((p) => p.dayOfWeek == currentDayIndex)
        .toList();
    list.sort((a, b) => a.startTimeInMinutes.compareTo(b.startTimeInMinutes));
    return list;
  }

  // Statistics
  int get weeklyTotalPeriods => filteredPeriods.length;

  int get uniqueSubjectsCount {
    return filteredPeriods
        .map((p) => p.subjectId ?? p.subjectName)
        .where((s) => s != null && s.isNotEmpty)
        .toSet()
        .length;
  }

  int get freePeriodsCount {
    // 7 days * 8 slots - scheduled periods
    final totalSlots = 7 * 8;
    final diff = totalSlots - filteredPeriods.length;
    return diff > 0 ? diff : 0;
  }

  TeacherTimetablePeriodModel? get currentClass {
    final now = DateTime.now();
    for (final p in filteredPeriods) {
      if (p.isCurrent(now)) return p;
    }
    return null;
  }

  // Next class calculation (strictly upcoming period)
  TeacherTimetablePeriodModel? get nextClass {
    if (filteredPeriods.isEmpty) return null;
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final curDay = currentDayIndex;

    final upcoming = filteredPeriods.where((p) {
      final dayOffset = (p.dayOfWeek - curDay + 7) % 7;
      if (dayOffset == 0) {
        return p.startTimeInMinutes > currentMinutes;
      }
      return true;
    }).toList();

    if (upcoming.isEmpty) {
      final sorted = List<TeacherTimetablePeriodModel>.from(filteredPeriods);
      sorted.sort((a, b) {
        final dayDiff = a.dayOfWeek.compareTo(b.dayOfWeek);
        if (dayDiff != 0) return dayDiff;
        return a.startTimeInMinutes.compareTo(b.startTimeInMinutes);
      });
      return sorted.first;
    }

    upcoming.sort((a, b) {
      final dayOffsetA = (a.dayOfWeek - curDay + 7) % 7;
      final dayOffsetB = (b.dayOfWeek - curDay + 7) % 7;
      if (dayOffsetA != dayOffsetB) {
        return dayOffsetA.compareTo(dayOffsetB);
      }
      return a.startTimeInMinutes.compareTo(b.startTimeInMinutes);
    });

    return upcoming.first;
  }

  // Filter dropdown choices
  List<String> get uniquePrograms {
    final list = _periods
        .map((p) => p.programName)
        .where((n) => n != null && n.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();
    list.sort();
    return ['All Programs', ...list];
  }

  List<String> get uniqueClasses {
    final list = _periods
        .where(
          (p) =>
              _selectedProgram == 'All Programs' ||
              p.programName == _selectedProgram,
        )
        .map((p) => p.className)
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList();
    list.sort();
    return ['All Classes', ...list];
  }

  List<String> get uniqueSections {
    final list = _periods
        .where((p) => p.className == _selectedClass)
        .map((p) => p.sectionName)
        .where((n) => n != null && n.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();
    list.sort();
    return ['All Sections', ...list];
  }

  // Mutators
  void selectDay(int day) {
    if (_selectedDay != day) {
      _selectedDay = day;
      notifyListeners();
    }
  }

  void setProgram(String program) {
    _selectedProgram = program;
    _selectedClass = 'All Classes';
    _selectedSection = 'All Sections';
    notifyListeners();
  }

  void setClass(String cls) {
    _selectedClass = cls;
    _selectedSection = 'All Sections';
    notifyListeners();
  }

  void setSection(String section) {
    _selectedSection = section;
    notifyListeners();
  }

  Future<void> fetchTimetable({bool silent = false}) async {
    final hasData = _periods.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final res = await _repo.getTimetable();
      _periods = res.periods;
      _substitutions = res.substitutions;
      try {
        final periodsJson = jsonEncode(
          _periods.map((p) => p.toJson()).toList(),
        );
        final subsJson = jsonEncode(
          _substitutions.map((s) => s.toJson()).toList(),
        );
        LocalStorage().saveData('cached_teacher_periods', periodsJson);
        LocalStorage().saveData('cached_teacher_substitutions', subsJson);
      } catch (_) {}
    } catch (e) {
      _error = e.toString();
    } finally {
      if (!silent || !hasData) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }
}
