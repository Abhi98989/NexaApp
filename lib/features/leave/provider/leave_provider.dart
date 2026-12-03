import 'package:material_ui/material_ui.dart';
import '../model/leave_model.dart';
import '../repo/leave_repository.dart';

class LeaveProvider with ChangeNotifier {
  final LeaveRepository _repository = LeaveRepository();

  List<LeaveModel> _leaves = [];
  List<LeaveModel> get leaves => _leaves;

  List<LeaveModel> _classStudentLeaves = [];
  List<LeaveModel> get classStudentLeaves => _classStudentLeaves;

  List<LeaveModel> _adminLeaves = [];
  List<LeaveModel> get adminLeaves => _adminLeaves;

  Map<String, int> _adminStats = const {
    'staffPending': 0,
    'studentPending': 0,
    'totalPending': 0,
    'totalApproved': 0,
    'totalRejected': 0,
    'urgentPending': 0,
  };
  Map<String, int> get adminStats => _adminStats;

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

  bool _isLoadingAdminLeaves = false;
  bool get isLoadingAdminLeaves => _isLoadingAdminLeaves;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading =>
      _isLoadingLeaves || _isLoadingClassStudents || _isLoadingAdminLeaves;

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
  Future<void> loadPendingCounts({bool isAdmin = false}) async {
    try {
      if (isAdmin) {
        final res = await _repository.fetchAdminLeaves(status: 'PENDING');
        final stats = res['stats'] as Map<String, dynamic>? ?? {};
        _adminStats = _parseStats(stats);
        _pendingClassCount = _adminStats['totalPending'] ?? 0;
        notifyListeners();
        return;
      }
      final data = await _repository.fetchPendingLeaveCounts();
      _pendingClassCount =
          int.tryParse((data['pendingStudentsCount'] ?? 0).toString()) ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching pending count: $e");
    }
  }

  // Load All School Leaves (For School Admin)
  Future<void> loadAdminLeaves({
    String type = 'all',
    String status = 'ALL',
    bool showLoading = true,
  }) async {
    if (showLoading) {
      _isLoadingAdminLeaves = true;
      notifyListeners();
    }
    try {
      final res = await _repository.fetchAdminLeaves(
        type: type,
        status: status,
      );
      _adminLeaves = res['leaves'] as List<LeaveModel>;
      final stats = res['stats'] as Map<String, dynamic>? ?? {};
      _adminStats = _parseStats(stats);
      _pendingClassCount = _adminStats['totalPending'] ?? 0;
    } catch (e) {
      debugPrint("Error fetching admin leaves: $e");
    } finally {
      _isLoadingAdminLeaves = false;
      notifyListeners();
    }
  }

  // School Admin Reviews Staff or Student Leave
  Future<bool> reviewAdminLeave({
    required String leaveId,
    required String status,
    String? remarks,
    String currentType = 'all',
  }) async {
    try {
      final success = await _repository.reviewAdminLeave(
        leaveId: leaveId,
        status: status,
        remarks: remarks,
      );
      if (success) {
        await loadAdminLeaves(type: currentType, showLoading: false);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error reviewing admin leave: $e");
      return false;
    }
  }

  Map<String, int> _parseStats(Map<String, dynamic> raw) {
    int toInt(dynamic v) => int.tryParse((v ?? 0).toString()) ?? 0;
    return {
      'staffPending': toInt(raw['staffPending']),
      'studentPending': toInt(raw['studentPending']),
      'totalPending': toInt(raw['totalPending']),
      'totalApproved': toInt(raw['totalApproved']),
      'totalRejected': toInt(raw['totalRejected']),
      'urgentPending': toInt(raw['urgentPending']),
    };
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
