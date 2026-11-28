import 'package:material_ui/material_ui.dart';
import '../model/exam_models.dart';
import '../repo/teacher_exam_repo.dart';
import '../repo/teacher_exam_repo_impl.dart';

class ExamProvider extends ChangeNotifier {
  final TeacherExamRepo _repo;

  ExamProvider({TeacherExamRepo? repo})
    : _repo = repo ?? TeacherExamRepoImpl() {
    fetchExams();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TeacherExamStatsModel _stats = const TeacherExamStatsModel();
  TeacherExamStatsModel get stats => _stats;

  List<ExamRoutineModel> _examRoutines = [];
  List<InvigilationDutyModel> _duties = [];
  List<AssignedExamModel> _assignedExams = [];
  List<ExamGradeScaleModel> _gradeScales = [];
  List<StudentExamMarkModel> _marksEntryStudents = [];
  String? _currentSelectedExamId;

  String? get currentSelectedExamId => _currentSelectedExamId;

  // Getters for Dashboard
  int get assignedExamsCount =>
      _stats.registers > 0 ? _stats.registers : _assignedExams.length;
  int get pendingExamsCount => _stats.pendingSubmissions > 0
      ? _stats.pendingSubmissions
      : _assignedExams
            .where((e) => e.status != 'Submitted' && e.status != 'Approved')
            .length;
  int get marksSubmittedCount => _assignedExams
      .where(
        (e) =>
            e.submittedCount > 0 ||
            e.status == 'Submitted' ||
            e.status == 'Waiting for Approval' ||
            e.status == 'Approved',
      )
      .length;
  int get invigilationDutyCount =>
      _stats.duties > 0 ? _stats.duties : _duties.length;
  AssignedExamModel? get nextExam =>
      _assignedExams.isNotEmpty ? _assignedExams.first : null;

  // Lists
  List<ExamRoutineModel> get examRoutines => _examRoutines;
  List<InvigilationDutyModel> get duties => _duties;
  List<AssignedExamModel> get assignedExams => _assignedExams;
  List<ExamGradeScaleModel> get gradeScales => _gradeScales;
  List<StudentExamMarkModel> get marksEntryStudents => _marksEntryStudents;

  // Terminals extracted across routines, duties, and registers
  List<TermItem> get terms {
    final map = <String, ({String name, bool locked})>{};
    for (final r in _examRoutines) {
      if (r.examTermId != null && r.examTermId!.isNotEmpty) {
        map[r.examTermId!] = (
          name: r.termName ?? 'Terminal Examination',
          locked: r.marksLocked,
        );
      }
    }
    for (final d in _duties) {
      if (d.examTermId != null && d.examTermId!.isNotEmpty) {
        final existing = map[d.examTermId!];
        map[d.examTermId!] = (
          name: d.examName,
          locked: existing?.locked ?? false,
        );
      }
    }
    for (final r in _assignedExams) {
      if (r.examTermId != null && r.examTermId!.isNotEmpty) {
        final existing = map[r.examTermId!];
        map[r.examTermId!] = (
          name: r.examName,
          locked: existing?.locked ?? r.marksLocked,
        );
      }
    }
    return map.entries
        .map(
          (e) =>
              TermItem(id: e.key, name: e.value.name, isLocked: e.value.locked),
        )
        .toList();
  }

  // Filtering for Duties
  String _dutyTab = 'Upcoming';
  String get dutyTab => _dutyTab;
  void setDutyTab(String tab) {
    _dutyTab = tab;
    notifyListeners();
  }

  List<InvigilationDutyModel> get filteredDuties {
    if (_dutyTab == 'All') return _duties;
    if (_dutyTab == 'Upcoming') {
      return _duties
          .where(
            (d) =>
                d.status.toUpperCase() != 'COMPLETED' &&
                d.status.toUpperCase() != 'CANCELLED',
          )
          .toList();
    }
    if (_dutyTab == 'Completed') {
      return _duties
          .where((d) => d.status.toUpperCase() == 'COMPLETED')
          .toList();
    }
    return _duties
        .where((d) => d.status.toLowerCase() == _dutyTab.toLowerCase())
        .toList();
  }

  // Filtering for Assigned Exams
  String _examTab = 'All';
  String get examTab => _examTab;
  void setExamTab(String tab) {
    _examTab = tab;
    notifyListeners();
  }

  List<AssignedExamModel> get filteredAssignedExams {
    if (_examTab == 'All') return _assignedExams;
    return _assignedExams
        .where((e) => e.status.toLowerCase() == _examTab.toLowerCase())
        .toList();
  }

  /// Fetches all teacher exams, routines, duties, and registers from the backend API.
  Future<void> fetchExams({String? examId, bool silent = false}) async {
    final hasData =
        _assignedExams.isNotEmpty ||
        _duties.isNotEmpty ||
        _examRoutines.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final payload = await _repo.getTeacherExams(examId: examId);
      _stats = payload.stats;
      _examRoutines = payload.routines;
      _duties = payload.duties;
      _assignedExams = payload.registers;
      _gradeScales = payload.gradeScales;

      if (examId != null && payload.students.isNotEmpty) {
        _currentSelectedExamId = examId;
        _marksEntryStudents = payload.students;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ ExamProvider.fetchExams error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads student marks roster for a specific exam register.
  Future<void> loadMarksEntryStudents(String examId) async {
    _currentSelectedExamId = examId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = await _repo.getTeacherExams(examId: examId);
      _marksEntryStudents = payload.students;
      _gradeScales = payload.gradeScales;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ ExamProvider.loadMarksEntryStudents error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates student marks (total or theory/practical) and recalculates grade.
  void updateMark(String studentId, double? mark, {double totalMax = 100}) {
    final index = _marksEntryStudents.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      final current = _marksEntryStudents[index];
      final grade = _calculateGrade(mark, totalMax: totalMax);
      _marksEntryStudents[index] = current.copyWith(
        obtainedMarks: mark,
        isAbsent: false,
        isExempted: false,
        grade: grade,
      );
      notifyListeners();
    }
  }

  /// Updates student theory and practical marks individually.
  void updateTheoryPracticalMark(
    String studentId,
    double? theory,
    double? practical, {
    double totalMax = 100,
  }) {
    final index = _marksEntryStudents.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      final current = _marksEntryStudents[index];
      double? total;
      if (theory != null || practical != null) {
        total = (theory ?? 0) + (practical ?? 0);
      }
      final grade = _calculateGrade(total, totalMax: totalMax);
      _marksEntryStudents[index] = current.copyWith(
        theoryMarks: theory,
        practicalMarks: practical,
        obtainedMarks: total,
        isAbsent: false,
        isExempted: false,
        grade: grade,
      );
      notifyListeners();
    }
  }

  String? _calculateGrade(double? total, {double totalMax = 100}) {
    if (total == null) return null;
    final percentage = (total / (totalMax > 0 ? totalMax : 100)) * 100;

    if (_gradeScales.isEmpty) {
      if (percentage >= 90) return 'A+';
      if (percentage >= 80) return 'A';
      if (percentage >= 70) return 'B+';
      if (percentage >= 60) return 'B';
      if (percentage >= 50) return 'C+';
      if (percentage >= 40) return 'C';
      if (percentage >= 35) return 'D';
      return 'NG';
    }

    for (final scale in _gradeScales) {
      if (percentage >= scale.minPercentage &&
          percentage <= scale.maxPercentage) {
        return scale.grade;
      }
    }
    return null;
  }

  void toggleAbsent(String studentId) {
    final index = _marksEntryStudents.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      final current = _marksEntryStudents[index].isAbsent;
      _marksEntryStudents[index] = _marksEntryStudents[index].copyWith(
        isAbsent: !current,
        isExempted: false,
        nullifyMarks: !current,
        grade: !current
            ? null
            : _calculateGrade(
                _marksEntryStudents[index].obtainedMarks,
                totalMax:
                    _assignedExams
                        .where((e) => e.id == _currentSelectedExamId)
                        .firstOrNull
                        ?.totalMarks
                        .toDouble() ??
                    100.0,
              ),
      );
      notifyListeners();
    }
  }

  void toggleExempted(String studentId) {
    final index = _marksEntryStudents.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      final current = _marksEntryStudents[index].isExempted;
      _marksEntryStudents[index] = _marksEntryStudents[index].copyWith(
        isExempted: !current,
        isAbsent: false,
        nullifyMarks: !current,
        grade: null,
      );
      notifyListeners();
    }
  }

  void updateRemarks(String studentId, String remark) {
    final index = _marksEntryStudents.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      _marksEntryStudents[index] = _marksEntryStudents[index].copyWith(
        remarks: remark,
      );
      notifyListeners();
    }
  }

  // Marks Entry Statistics
  int get totalMarksStudents => _marksEntryStudents.length;
  int get marksEnteredCount => _marksEntryStudents
      .where((s) => s.obtainedMarks != null && !s.isAbsent)
      .length;
  int get marksPendingCount =>
      (totalMarksStudents - marksEnteredCount - absentCount - exemptedCount)
          .clamp(0, totalMarksStudents);
  int get absentCount => _marksEntryStudents.where((s) => s.isAbsent).length;
  int get exemptedCount =>
      _marksEntryStudents.where((s) => s.isExempted).length;

  double get averageScore {
    final entered = _marksEntryStudents
        .where((s) => s.obtainedMarks != null && !s.isAbsent)
        .toList();
    if (entered.isEmpty) return 0.0;
    final total = entered.fold<double>(0, (sum, s) => sum + s.obtainedMarks!);
    return total / entered.length;
  }

  double get highestMarks {
    final entered = _marksEntryStudents
        .where((s) => s.obtainedMarks != null && !s.isAbsent)
        .toList();
    if (entered.isEmpty) return 0.0;
    return entered.map((s) => s.obtainedMarks!).reduce((a, b) => a > b ? a : b);
  }

  double get lowestMarks {
    final entered = _marksEntryStudents
        .where((s) => s.obtainedMarks != null && !s.isAbsent)
        .toList();
    if (entered.isEmpty) return 0.0;
    return entered.map((s) => s.obtainedMarks!).reduce((a, b) => a < b ? a : b);
  }

  double get _currentPassThreshold =>
      _assignedExams
          .where((e) => e.id == _currentSelectedExamId)
          .firstOrNull
          ?.passMarks
          .toDouble() ??
      40.0;

  int get passCount {
    final passThreshold = _currentPassThreshold;
    return _marksEntryStudents
        .where(
          (s) =>
              s.obtainedMarks != null &&
              !s.isAbsent &&
              s.obtainedMarks! >= passThreshold,
        )
        .length;
  }

  int get failCount {
    final passThreshold = _currentPassThreshold;
    return _marksEntryStudents
        .where(
          (s) =>
              s.obtainedMarks != null &&
              !s.isAbsent &&
              s.obtainedMarks! < passThreshold,
        )
        .length;
  }

  double get passPercentage {
    final entered = _marksEntryStudents
        .where((s) => s.obtainedMarks != null && !s.isAbsent)
        .toList();
    if (entered.isEmpty) return 0.0;
    return (passCount / entered.length) * 100;
  }

  /// Saves draft marks or submits final marks to the backend.
  Future<bool> saveMarks({required String examId, bool submit = false}) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final marksJson = _marksEntryStudents.map((s) => s.toJson()).toList();
      final success = await _repo.saveMarks(
        examId: examId,
        marks: marksJson,
        submit: submit,
      );

      if (success) {
        await fetchExams(examId: examId);
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ ExamProvider.saveMarks error: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Marks invigilation guard duty completed.
  Future<bool> completeDuty(String dutyId) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _repo.completeGuardDuty(dutyId);
      if (success) {
        final index = _duties.indexWhere((d) => d.id == dutyId);
        if (index != -1) {
          final old = _duties[index];
          _duties[index] = InvigilationDutyModel(
            id: old.id,
            examTermId: old.examTermId,
            examName: old.examName,
            subjectName: old.subjectName,
            className: old.className,
            sectionName: old.sectionName,
            date: old.date,
            timeRange: old.timeRange,
            room: old.room,
            reportingTime: old.reportingTime,
            status: 'COMPLETED',
            studentCount: old.studentCount,
            dutyInstructions: old.dutyInstructions,
            isDutyConfirmed: true,
            isAttendanceTaken: true,
          );
        }
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('❌ ExamProvider.completeDuty error: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void confirmDuty(String dutyId) {
    completeDuty(dutyId);
  }

  void submitExamAttendance(String dutyId) {
    completeDuty(dutyId);
  }
}
