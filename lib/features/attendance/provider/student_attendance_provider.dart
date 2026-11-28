import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import '../model/student_attendance_model.dart';
import '../repo/student_attendance_repo.dart';
import '../repo/student_attendance_repo_impl.dart';

class StudentAttendanceProvider with ChangeNotifier {
  final StudentAttendanceRepo _repo;

  StudentAttendanceProvider({StudentAttendanceRepo? repo})
      : _repo = repo ?? StudentAttendanceRepoImpl() {
    _loadInitialCache();
  }

  bool _loading = false;
  bool get loading => _loading;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  StudentAttendanceDataModel? _data;
  StudentAttendanceDataModel? get data => _data;

  StudentAttendanceSummaryModel get summary =>
      _data?.summary ?? const StudentAttendanceSummaryModel();
  List<StudentAttendanceHistoryItemModel> get history => _data?.history ?? [];

  Future<void> _loadInitialCache() async {
    final repo = _repo;
    if (repo is StudentAttendanceRepoImpl) {
      try {
        final cached = await repo.getCachedAttendance();
        if (cached != null && _data == null) {
          _data = cached;
          _isOffline = true;
          notifyListeners();
        }
      } catch (_) {}
    }
  }

  bool _isFetching = false;

  Future<void> fetchAttendance({bool silent = false}) async {
    if (_isFetching) return;
    _isFetching = true;
    final hasData = _data != null;
    if (!silent && !hasData) {
      _loading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _data = await _repo.getStudentAttendance();
      _isOffline = false;
      _errorMessage = null;
    } catch (e) {
      if (_data != null && NetworkException.isConnectivityError(e)) {
        _isOffline = true;
        _errorMessage = null; // Suppress disruptive error when we have cached data to show
      } else {
        _isOffline = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      _loading = false;
      _isFetching = false;
      notifyListeners();
    }
  }
}
