import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../model/student_model.dart';
import '../repo/student_repo.dart';

class StudentProvider extends ChangeNotifier {
  final StudentRepo _studentRepo;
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
  List<TeacherStudentModel> _students = [];
  List<AssignedClassModel> _assignedClasses = [];
  List<AssignedSectionModel> _assignedSections = [];

  String _selectedClassId = 'ALL';
  String _selectedSectionId = 'ALL';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  StudentProvider({StudentRepo? studentRepo})
    : _studentRepo = studentRepo ?? StudentRepo();

  List<TeacherStudentModel> get students => _students;
  List<AssignedClassModel> get assignedClasses => _assignedClasses;
  List<AssignedSectionModel> get assignedSections => _assignedSections;

  String get selectedClassId => _selectedClassId;
  String get selectedSectionId => _selectedSectionId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Selected class display name
  String get selectedClassDisplay {
    if (_selectedClassId == 'ALL') return 'All Assigned Classes';
    final found = _assignedClasses.where((c) => c.id == _selectedClassId);
    return found.isNotEmpty ? found.first.name : 'All Classes';
  }

  // Backwards compatibility getter returning class names
  List<String> get assignedClassNames {
    final names = _assignedClasses.map((c) => c.name).toList();
    if (!names.contains('All Classes')) {
      return ['All Classes', ...names];
    }
    return names;
  }

  String get selectedClass => selectedClassDisplay;

  Future<void> fetchTeacherStudents({
    String? classId,
    String? sectionId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    if (classId != null) _selectedClassId = classId;
    if (sectionId != null) _selectedSectionId = sectionId;
    notifyListeners();

    try {
      final res = await _studentRepo.fetchTeacherStudents(
        classId: _selectedClassId == 'ALL' ? null : _selectedClassId,
        sectionId: _selectedSectionId == 'ALL' ? null : _selectedSectionId,
      );

      if (res.classes.isNotEmpty) _assignedClasses = res.classes;
      if (res.sections.isNotEmpty) _assignedSections = res.sections;
      _students = res.students;
    } catch (e) {
      _errorMessage = UiHelpers.formatErrorMessage(
        e,
        fallback:
            'Unable to load assigned students. Please check your connection and try again.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Compatibility helper
  Future<void> fetchStudents(String className) async {
    if (className == 'All Classes' || className == 'All') {
      await fetchTeacherStudents(classId: 'ALL');
      return;
    }
    final found = _assignedClasses.where(
      (c) => c.name.toLowerCase() == className.toLowerCase(),
    );
    if (found.isNotEmpty) {
      await fetchTeacherStudents(classId: found.first.id);
    } else {
      await fetchTeacherStudents();
    }
  }

  void setSelectedClassId(String classId) {
    if (_selectedClassId == classId) return;
    _selectedClassId = classId;
    _selectedSectionId = 'ALL';
    fetchTeacherStudents(
      classId: _selectedClassId,
      sectionId: _selectedSectionId,
    );
  }

  void setSelectedSectionId(String sectionId) {
    if (_selectedSectionId == sectionId) return;
    _selectedSectionId = sectionId;
    fetchTeacherStudents(
      classId: _selectedClassId,
      sectionId: _selectedSectionId,
    );
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<TeacherStudentModel> get filteredStudents {
    if (_searchQuery.isEmpty) return _students;
    final q = _searchQuery.toLowerCase().trim();
    return _students.where((student) {
      final nameMatch = student.name.toLowerCase().contains(q);
      final rollMatch = student.rollNumber.toLowerCase().contains(q);
      final admMatch = student.admissionNumber.toLowerCase().contains(q);
      final classMatch = student.className.toLowerCase().contains(q);
      return nameMatch || rollMatch || admMatch || classMatch;
    }).toList();
  }
}
