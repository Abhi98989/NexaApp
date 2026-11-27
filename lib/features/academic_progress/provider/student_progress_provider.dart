import 'package:material_ui/material_ui.dart';
import '../model/student_progress_model.dart';
import '../repo/student_progress_repo.dart';

class StudentProgressProvider extends ChangeNotifier {
  final StudentProgressRepo _repo;

  StudentProgressProvider({StudentProgressRepo? repo})
    : _repo = repo ?? StudentProgressRepo();

  bool _isLoading = false;
  String? _error;
  StudentProgressDataModel? _data;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  String? get error => _error;
  StudentProgressDataModel? get data => _data;
  String get searchQuery => _searchQuery;

  List<MySubjectModel> get filteredSubjects {
    if (_data == null) return [];
    if (_searchQuery.trim().isEmpty) return _data!.mySubjects;
    final q = _searchQuery.toLowerCase().trim();
    return _data!.mySubjects
        .where((s) => s.name.toLowerCase().contains(q))
        .toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchProgress() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _data = await _repo.getStudentProgress();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
