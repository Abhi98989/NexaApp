import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../model/admin_attendance_model.dart';

class AdminAttendanceProvider extends ChangeNotifier {
  final THttpHelper _http;
  bool _disposed = false;

  AdminAttendanceProvider({THttpHelper? httpHelper})
    : _http = httpHelper ?? THttpHelper();

  DateTime _selectedDate = DateTime.now();

  // Teacher daily attendance state
  AdminTeacherAttendanceSummary _teacherSummary =
      const AdminTeacherAttendanceSummary();
  List<AdminTeacherAttendanceItem> _teachers = [];
  String _teacherStatusFilter = 'ALL';
  String _teacherSearch = '';
  bool _loadingTeachers = false;
  bool _submittingTeacher = false;
  String? _teacherError;

  // Student daily attendance state
  List<AdminStudentAttendanceRecord> _studentRecords = [];
  List<AdminAttendanceClassOption> _classes = [];
  String? _selectedClassId;
  String _studentStatusFilter = 'ALL';
  String _studentSearch = '';
  bool _loadingStudents = false;
  String? _studentError;

  DateTime get selectedDate => _selectedDate;
  String get formattedDateParam => DateFormat('yyyy-MM-dd').format(_selectedDate);

  AdminTeacherAttendanceSummary get teacherSummary => _teacherSummary;
  List<AdminTeacherAttendanceItem> get teachers => _teachers;
  String get teacherStatusFilter => _teacherStatusFilter;
  bool get loadingTeachers => _loadingTeachers;
  bool get submittingTeacher => _submittingTeacher;
  String? get teacherError => _teacherError;

  List<AdminStudentAttendanceRecord> get studentRecords => _studentRecords;
  List<AdminAttendanceClassOption> get classes => _classes;
  String? get selectedClassId => _selectedClassId;
  String get studentStatusFilter => _studentStatusFilter;
  bool get loadingStudents => _loadingStudents;
  String? get studentError => _studentError;

  List<AdminTeacherAttendanceItem> get filteredTeachers {
    return _teachers.where((t) {
      if (_teacherStatusFilter != 'ALL' && t.status != _teacherStatusFilter) {
        return false;
      }
      if (_teacherSearch.trim().isNotEmpty) {
        final q = _teacherSearch.trim().toLowerCase();
        return t.fullName.toLowerCase().contains(q) ||
            t.department.toLowerCase().contains(q) ||
            t.designation.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  List<AdminStudentAttendanceRecord> get filteredStudentRecords {
    return _studentRecords.where((r) {
      if (_studentStatusFilter != 'ALL' && r.status != _studentStatusFilter) {
        return false;
      }
      if (_studentSearch.trim().isNotEmpty) {
        final q = _studentSearch.trim().toLowerCase();
        return r.studentName.toLowerCase().contains(q) ||
            (r.rollNumber?.toLowerCase().contains(q) ?? false) ||
            (r.className?.toLowerCase().contains(q) ?? false);
      }
      return true;
    }).toList();
  }

  int studentCountByStatus(String status) =>
      _studentRecords.where((r) => r.status == status).length;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  void setTeacherStatusFilter(String status) {
    _teacherStatusFilter = status;
    notifyListeners();
  }

  void setTeacherSearch(String query) {
    _teacherSearch = query;
    notifyListeners();
  }

  void setStudentStatusFilter(String status) {
    _studentStatusFilter = status;
    notifyListeners();
  }

  void setStudentSearch(String query) {
    _studentSearch = query;
    notifyListeners();
  }

  Future<void> setDate(DateTime date) async {
    _selectedDate = date;
    notifyListeners();
    await Future.wait([fetchTeacherAttendance(), fetchStudentAttendance()]);
  }

  Future<void> setSelectedClass(String? classId) async {
    _selectedClassId = classId;
    notifyListeners();
    await fetchStudentAttendance();
  }

  Future<void> fetchTeacherAttendance() async {
    _loadingTeachers = true;
    _teacherError = null;
    notifyListeners();

    try {
      final response = await _http.get(
        '${ApiEndpoints.adminTeacherAttendance}?date=$formattedDateParam',
      );
      if (response.isSuccess && response.data is Map) {
        final root = response.data as Map;
        final data = root['data'] is Map
            ? Map<String, dynamic>.from(root['data'] as Map)
            : Map<String, dynamic>.from(root);

        if (data['summary'] is Map) {
          _teacherSummary = AdminTeacherAttendanceSummary.fromJson(
            Map<String, dynamic>.from(data['summary'] as Map),
          );
        }
        final list = data['teachers'] is List
            ? data['teachers'] as List
            : const [];
        _teachers = list
            .map(
              (e) => AdminTeacherAttendanceItem.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList();
      } else {
        _teacherError =
            response.error ?? 'Failed to load teacher attendance.';
      }
    } catch (e) {
      _teacherError = UiHelpers.formatErrorMessage(
        e,
        fallback: 'Unable to load teacher attendance.',
      );
    } finally {
      _loadingTeachers = false;
      notifyListeners();
    }
  }

  Future<bool> markTeacherAttendance({
    required String teacherMembershipId,
    required String status,
    String? remarks,
  }) async {
    _submittingTeacher = true;
    notifyListeners();

    try {
      final response = await _http.post(
        ApiEndpoints.adminTeacherAttendance,
        data: {
          'teacherMembershipId': teacherMembershipId,
          'date': formattedDateParam,
          'status': status,
          if (remarks != null && remarks.trim().isNotEmpty)
            'remarks': remarks.trim(),
        },
      );
      if (response.isSuccess) {
        await fetchTeacherAttendance();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      _submittingTeacher = false;
      notifyListeners();
    }
  }

  Future<void> fetchStudentAttendance() async {
    _loadingStudents = true;
    _studentError = null;
    notifyListeners();

    try {
      final params = <String>['date=$formattedDateParam'];
      if (_selectedClassId != null && _selectedClassId!.isNotEmpty) {
        params.add('classId=$_selectedClassId');
      }
      final response = await _http.get(
        '${ApiEndpoints.adminAttendance}?${params.join('&')}',
      );
      if (response.isSuccess && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        final rawRecords = data['records'] is List
            ? data['records'] as List
            : const [];
        final rawClasses = data['classes'] is List
            ? data['classes'] as List
            : const [];

        _studentRecords = rawRecords
            .map(
              (e) => AdminStudentAttendanceRecord.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList();
        if (rawClasses.isNotEmpty) {
          _classes = rawClasses
              .map(
                (e) => AdminAttendanceClassOption.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList();
        }
      } else {
        _studentError =
            response.error ?? 'Failed to load student attendance register.';
      }
    } catch (e) {
      _studentError = UiHelpers.formatErrorMessage(
        e,
        fallback: 'Unable to load student attendance.',
      );
    } finally {
      _loadingStudents = false;
      notifyListeners();
    }
  }
}
