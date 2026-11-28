import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../model/teacher_directory_model.dart';
import '../service/student_teacher_service.dart';

class StudentTeacherProvider extends ChangeNotifier {
  final StudentTeacherService _service;
  bool _disposed = false;
  List<TeacherDirectoryItem> _myTeachers = [];

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
  List<TeacherDirectoryItem> _otherStaff = [];
  int _activeTab = 0; // 0: My Teachers, 1: Other Staff
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  StudentTeacherProvider({StudentTeacherService? service})
    : _service = service ?? StudentTeacherService();

  List<TeacherDirectoryItem> get myTeachers => _myTeachers;
  List<TeacherDirectoryItem> get otherStaff => _otherStaff;
  int get activeTab => _activeTab;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TeacherDirectoryItem> get classTeachers =>
      _myTeachers.where((t) => t.isClassTeacher).toList();

  List<TeacherDirectoryItem> get subjectTeachers =>
      _myTeachers.where((t) => !t.isClassTeacher).toList();

  Future<void> fetchTeachers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _service.fetchStudentTeachers();
      _myTeachers = res.myTeachers;
      _otherStaff = res.otherStaff;
    } catch (e) {
      _errorMessage = UiHelpers.formatErrorMessage(
        e,
        fallback:
            'Unable to load teacher directory. Please check your connection and try again.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setActiveTab(int index) {
    if (_activeTab == index) return;
    _activeTab = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<TeacherDirectoryItem> get filteredMyTeachers {
    if (_searchQuery.isEmpty) return _myTeachers;
    final q = _searchQuery.toLowerCase().trim();
    return _myTeachers.where((t) {
      final nameMatch = t.fullName.toLowerCase().contains(q);
      final subMatch = t.subjectName.toLowerCase().contains(q);
      final roleMatch = t.roleDisplay.toLowerCase().contains(q);
      return nameMatch || subMatch || roleMatch;
    }).toList();
  }

  List<TeacherDirectoryItem> get filteredOtherStaff {
    if (_searchQuery.isEmpty) return _otherStaff;
    final q = _searchQuery.toLowerCase().trim();
    return _otherStaff.where((s) {
      final nameMatch = s.fullName.toLowerCase().contains(q);
      final roleMatch = s.roleName.toLowerCase().contains(q);
      return nameMatch || roleMatch;
    }).toList();
  }
}
