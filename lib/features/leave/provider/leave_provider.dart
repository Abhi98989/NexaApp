import 'package:material_ui/material_ui.dart';
import '../model/leave_model.dart';
import '../repo/leave_repository.dart';

class LeaveProvider with ChangeNotifier {
  final LeaveRepository _repository = LeaveRepository();

  List<LeaveModel> _leaves = [];
  List<LeaveModel> get leaves => _leaves;

  List<LeaveModel> _classStudentLeaves = [];
  List<LeaveModel> get classStudentLeaves => _classStudentLeaves;

  List<String> _categories = [];
  List<String> get categories => _categories;

  bool _isClassTeacher = false;
  bool get isClassTeacher => _isClassTeacher;

  int _pendingClassCount = 0;
  int get pendingClassCount => _pendingClassCount;

  bool _isLoadingLeaves = false;
  bool get isLoadingLeaves => _isLoadingLeaves;

  bool _isLoadingClassStudents = false;
  bool get isLoadingClassStudents => _isLoadingClassStudents;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _isLoadingLeaves || _isLoadingClassStudents;

  // Load User's Own Leaves
  Future<void> loadLeaves(bool isStudent, {bool showLoading = true}) async {
    if (showLoading) {
      _isLoadingLeaves = true;
      notifyListeners();
    }

    try {
      if (isStudent) {
        _leaves = await _repository.fetchStudentLeaves();
      } else {
        _leaves = await _repository.fetchTeacherOwnLeaves();
      }
    } catch (e) {
      debugPrint("Error fetching leaves: $e");
    } finally {
      _isLoadingLeaves = false;
      notifyListeners();
    }
  }

  // Load Class Students' Leaves (For Class Teacher)
  Future<void> loadClassStudentLeaves({bool showLoading = true}) async {
    if (showLoading) {
      _isLoadingClassStudents = true;
      notifyListeners();
    }

    try {
      final res = await _repository.fetchClassStudentLeaves();
      _isClassTeacher = res['isClassTeacher'] == true;
      _classStudentLeaves = res['leaves'] as List<LeaveModel>;
      _pendingClassCount = _classStudentLeaves
          .where((l) => l.status == 'PENDING')
          .length;
    } catch (e) {
      debugPrint("Error fetching class student leaves: $e");
    } finally {
      _isLoadingClassStudents = false;
      notifyListeners();
    }
  }

  // Load Leave Categories
  Future<void> loadCategories(bool isStudent) async {
    try {
      _categories = await _repository.fetchLeaveCategories(isStudent);
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading categories: $e");
    }
  }

  // Check Urgent Pending Count for Dashboard Popups
  Future<void> loadPendingCounts() async {
    try {
      final data = await _repository.fetchPendingLeaveCounts();
      _pendingClassCount =
          int.tryParse((data['pendingStudentsCount'] ?? 0).toString()) ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching pending count: $e");
    }
  }

  // Apply for Leave
  Future<bool> applyLeave(LeaveModel newLeave, bool isStudent) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final (success, message) = isStudent
          ? await _repository.applyStudentLeave(newLeave)
          : await _repository.applyTeacherLeave(newLeave);

      if (success) {
        await loadLeaves(isStudent, showLoading: false);
        return true;
      }
      _errorMessage = message;
      return false;
    } catch (e) {
      debugPrint("Error applying for leave: $e");
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // Class Teacher Reviews Student Leave
  Future<bool> reviewStudentLeave({
    required String leaveId,
    required String status,
    String? remarks,
  }) async {
    try {
      final success = await _repository.reviewStudentLeave(
        leaveId: leaveId,
        status: status,
        remarks: remarks,
      );

      if (success) {
        await loadClassStudentLeaves(showLoading: false);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error reviewing student leave: $e");
      return false;
    }
  }

  // Update Pending Leave
  Future<bool> updateLeave(LeaveModel leave, bool isStudent) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final (success, message) = await _repository.updateLeave(
        leave,
        isStudent,
      );
      if (success) {
        final index = _leaves.indexWhere((l) => l.id == leave.id);
        if (index != -1) {
          _leaves[index] = leave;
        }
        await loadLeaves(isStudent, showLoading: false);
        return true;
      }
      _errorMessage = message;
      return false;
    } catch (e) {
      debugPrint("Error updating leave: $e");
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // Cancel / Delete Pending Leave
  Future<bool> cancelLeave(String leaveId, [bool isStudent = true]) async {
    try {
      final success = await _repository.cancelLeave(leaveId, isStudent);
      if (success) {
        _leaves.removeWhere((l) => l.id == leaveId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error cancelling leave: $e");
      return false;
    }
  }
}
