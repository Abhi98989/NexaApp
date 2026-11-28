import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';
import 'package:sikshya_nexa/core/services/location_service.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/attendance_assignment_model.dart';
import '../model/attendance_record_model.dart';
import '../model/teacher_checkin_model.dart';
import '../repo/attendance_repo.dart';
import '../repo/attendance_repo_impl.dart';
import '../service/attendance_sync_service.dart';

class AttendanceProvider with ChangeNotifier {
  final AttendanceRepo _repo;
  final AttendanceSyncService _syncService;
  final AppDatabase _db;
  final LocalStorage _storage = LocalStorage();
  StreamSubscription? _queueSub;
  StreamSubscription? _connectivitySub;
  Timer? _connectivityDebounce;
  DateTime? _lastSyncTime;
  bool _fetchingAssignments = false;
  bool _fetchingStudents = false;

  AttendanceProvider({
    AttendanceRepo? repo,
    AttendanceSyncService? syncService,
    AppDatabase? db,
  })  : _repo = repo ?? AttendanceRepoImpl(),
        _db = db ?? AppDatabase.instance,
        _syncService = syncService ?? AttendanceSyncService(db: db) {
    _initQueueWatcher();
    _initConnectivityListener();
    _loadInitialCache();
  }

  Future<void> _loadInitialCache() async {
    try {
      final count = await _db.getPendingSubmissionsCount();
      _pendingOfflineCount = count;
      if (count == 0) {
        _isOfflineMode = false;
      }

      final cached = await _db.getCachedAssignments();
      if (cached.isNotEmpty && _classAssignments.isEmpty && _subjectAssignments.isEmpty) {
        final classList = <AttendanceAssignmentModel>[];
        final subjectList = <AttendanceAssignmentModel>[];

        for (final row in cached) {
          final model = AttendanceAssignmentModel(
            assignmentId: row.id,
            assignmentType: row.assignmentType == 'CLASS' ? 'CLASS_TEACHER' : 'SUBJECT_TEACHER',
            classId: row.classId,
            className: row.className,
            sectionId: row.sectionId,
            sectionName: row.sectionName,
            subjectId: row.subjectId,
            subjectName: row.subjectName,
            canEdit: row.canTakeDailyAttendance,
          );
          if (row.assignmentType == 'CLASS') {
            classList.add(model);
          } else {
            subjectList.add(model);
          }
        }

        _classAssignments = classList;
        _subjectAssignments = subjectList;
        if (classList.isNotEmpty) {
          _selectedType = 'DAILY';
          _selectedAssignmentId = classList.first.assignmentId;
        } else if (subjectList.isNotEmpty) {
          _selectedType = 'SUBJECT';
          _selectedAssignmentId = subjectList.first.assignmentId;
        }

        // Try to restore today's attendance snapshot for instant 0ms display on Teacher Dashboard
        final todayIso = _formatDateIso(DateTime.now());
        try {
          final rawSnapshot = await _storage.getData('last_attendance_snapshot');
          if (rawSnapshot is String && rawSnapshot.isNotEmpty) {
            final decoded = jsonDecode(rawSnapshot) as Map<String, dynamic>;
            final snapDate = decoded['date']?.toString();
            if (snapDate == todayIso && decoded['records'] is List) {
              final recordsList = (decoded['records'] as List)
                  .map((e) => AttendanceRecordModel.fromJson(e as Map<String, dynamic>))
                  .toList();
              if (recordsList.isNotEmpty) {
                _students = recordsList;
              }
            }
          }
        } catch (_) {}

        // If no today snapshot, pre-fill students roster from local Drift SQLite cache
        final active = selectedAssignment;
        if (active != null && _students.isEmpty) {
          final cachedStudents = await _db.getStudentsForClass(
            classId: active.classId,
            sectionId: active.sectionId,
          );
          if (cachedStudents.isNotEmpty) {
            _students = cachedStudents.map((cs) => AttendanceRecordModel(
              studentId: cs.studentId,
              userId: cs.userId,
              fullName: cs.fullName,
              rollNumber: cs.rollNumber,
              avatarUrl: cs.avatarUrl,
              status: AttendanceStatus.unmarked,
            )).toList();
          }
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("⚠️ [AttendanceProvider] Error loading initial cache: $e");
    }
  }

  void _initQueueWatcher() {
    _queueSub = _db.watchPendingAttendanceSubmissions().listen((pending) {
      final newCount = pending.length;
      if (_pendingOfflineCount != newCount) {
        _pendingOfflineCount = newCount;
        if (newCount == 0) {
          _isOfflineMode = false;
        }
        notifyListeners();
      }
      if (newCount > 0 && !_isSyncingQueue) {
        _triggerAutoSyncIfOnline();
      }
    });
  }

  void _initConnectivityListener() {
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
        final isOnline = results.any((r) => r != ConnectivityResult.none);
        if (isOnline) {
          _connectivityDebounce?.cancel();
          _connectivityDebounce = Timer(const Duration(milliseconds: 500), () async {
            final count = await _db.getPendingSubmissionsCount();
            _pendingOfflineCount = count;
            if (count > 0 && !_isSyncingQueue) {
              final canSync = _lastSyncTime == null ||
                  DateTime.now().difference(_lastSyncTime!).inSeconds >= 5;
              if (canSync) {
                debugPrint(
                  "📶 [AttendanceProvider] Internet connection restored! Auto-syncing $count pending attendance records...",
                );
                syncOfflineQueue();
              }
            }
          });
        }
      });
    } catch (e) {
      debugPrint("⚠️ [AttendanceProvider] Error initializing connectivity listener: $e");
    }
  }

  Future<void> _triggerAutoSyncIfOnline() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      final isOnline = connectivity.any((r) => r != ConnectivityResult.none);
      final canSync = _lastSyncTime == null ||
          DateTime.now().difference(_lastSyncTime!).inSeconds >= 5;
      if (isOnline && _pendingOfflineCount > 0 && !_isSyncingQueue && canSync) {
        debugPrint(
          "🚀 [AttendanceProvider] Auto-syncing $_pendingOfflineCount pending attendance records...",
        );
        await syncOfflineQueue();
      }
    } catch (_) {}
  }

  // Loading States
  bool _loadingAssignments = false;
  bool _loadingStudents = false;
  bool _saving = false;
  bool _loadingCheckIn = false;
  bool _isSyncingQueue = false;
  bool _isOfflineMode = false;

  bool get loadingAssignments => _loadingAssignments;
  bool get loadingStudents => _loadingStudents;
  bool get saving => _saving;
  bool get loadingCheckIn => _loadingCheckIn;
  bool get isSyncingQueue => _isSyncingQueue;
  bool get isOfflineMode => _isOfflineMode;

  int _pendingOfflineCount = 0;
  int get pendingOfflineCount => _pendingOfflineCount;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _lastSaveResult;
  String? get lastSaveResult => _lastSaveResult;

  // Assignments
  List<AttendanceAssignmentModel> _classAssignments = [];
  List<AttendanceAssignmentModel> _subjectAssignments = [];

  List<AttendanceAssignmentModel> get classAssignments => _classAssignments;
  List<AttendanceAssignmentModel> get subjectAssignments => _subjectAssignments;
  List<AttendanceAssignmentModel> get activeAssignments =>
      _selectedType == 'DAILY' ? _classAssignments : _subjectAssignments;

  // Mode Selection: 'DAILY', 'SUBJECT', or 'MY_ATTENDANCE'
  String _selectedType = 'DAILY';
  String get selectedType => _selectedType;

  String _selectedAssignmentId = '';
  String get selectedAssignmentId => _selectedAssignmentId;

  AttendanceAssignmentModel? get selectedAssignment {
    if (activeAssignments.isNotEmpty) {
      try {
        return activeAssignments.firstWhere(
          (a) => a.assignmentId == _selectedAssignmentId,
        );
      } catch (_) {
        return activeAssignments.first;
      }
    }
    if (_classAssignments.isNotEmpty) return _classAssignments.first;
    if (_subjectAssignments.isNotEmpty) return _subjectAssignments.first;
    return null;
  }

  // Date formatted as 'YYYY-MM-DD'
  String _selectedDate = _formatDateIso(DateTime.now());
  String get selectedDate => _selectedDate;

  bool _isCollege = false;
  bool get isCollege => _isCollege;

  bool get isReadOnlyBySubject {
    final assignment = selectedAssignment;
    if (assignment != null) {
      final isHigherLevel = assignment.classGradeNumber > 10 || _isCollege;
      if (assignment.isSubjectTeacher && !isHigherLevel) {
        return true;
      }
    }
    return false;
  }

  bool get isReadOnlyByDate {
    final parsed = DateTime.tryParse(_selectedDate);
    if (parsed == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cutoff = today.subtract(const Duration(days: 7));
    final checkDate = DateTime(parsed.year, parsed.month, parsed.day);
    return checkDate.isBefore(cutoff);
  }

  bool get isReadOnly =>
      (selectedAssignment?.canEdit == false) ||
      isReadOnlyBySubject ||
      isReadOnlyByDate;

  // Student Attendance Records
  List<AttendanceRecordModel> _students = [];
  List<AttendanceRecordModel> get students => _students;

  String? _currentSessionId;
  String? get currentSessionId => _currentSessionId;

  // Stats computed from current student records
  int get totalCount => _students.length;
  int get presentCount =>
      _students.where((s) => s.status == AttendanceStatus.present).length;
  int get absentCount =>
      _students.where((s) => s.status == AttendanceStatus.absent).length;
  int get lateCount =>
      _students.where((s) => s.status == AttendanceStatus.late).length;
  int get leaveCount =>
      _students.where((s) => s.status == AttendanceStatus.leave).length;
  int get unmarkedCount =>
      _students.where((s) => s.status == AttendanceStatus.unmarked).length;

  // Teacher Check-in Data
  TeacherCheckInDataModel? _checkInData;
  TeacherCheckInDataModel? get checkInData => _checkInData;

  static String _formatDateIso(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  /// Initial load of teacher assignments, taking into account School vs College setting
  Future<void> fetchAssignments({bool isCollege = false, bool silent = false}) async {
    if (_fetchingAssignments) return;
    _fetchingAssignments = true;
    _isCollege = isCollege;
    final hasData = _classAssignments.isNotEmpty || _subjectAssignments.isNotEmpty;
    if (!silent && !hasData) {
      _loadingAssignments = true;
      _errorMessage = null;
      notifyListeners();
    }

    // Auto-sync any pending offline sessions in background if online
    _triggerAutoSyncIfOnline();

    try {
      final res = await _repo.getTeacherAssignments();
      _classAssignments = res['classAssignments'] ?? [];
      _subjectAssignments = res['subjectAssignments'] ?? [];

      if (_isCollege && _subjectAssignments.isNotEmpty) {
        _selectedType = 'SUBJECT';
      } else if (_classAssignments.isNotEmpty) {
        _selectedType = 'DAILY';
      } else if (_subjectAssignments.isNotEmpty) {
        _selectedType = 'SUBJECT';
      }

      // Auto select first valid assignment if current selection is invalid
      if (activeAssignments.isNotEmpty) {
        if (!activeAssignments.any((a) => a.assignmentId == _selectedAssignmentId)) {
          _selectedAssignmentId = activeAssignments.first.assignmentId;
        }
      } else {
        _selectedAssignmentId = '';
        _students = [];
      }

      // Unblock UI immediately: assignments are ready!
      _loadingAssignments = false;
      notifyListeners();

      if (activeAssignments.isNotEmpty) {
        await fetchStudentsForSelectedAssignment(silent: silent || hasData);
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loadingAssignments = false;
      _fetchingAssignments = false;
      notifyListeners();
    }
  }

  /// Switch mode between Daily Attendance, Subject Attendance, or Self Attendance
  void setSelectedType(String type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _errorMessage = null;

    if (type == 'MY_ATTENDANCE') {
      fetchCheckInStatus();
    } else {
      if (activeAssignments.isNotEmpty) {
        _selectedAssignmentId = activeAssignments.first.assignmentId;
        fetchStudentsForSelectedAssignment();
      } else {
        _selectedAssignmentId = '';
        _students = [];
      }
    }
    notifyListeners();
  }

  /// Select class or subject assignment dropdown
  void setSelectedAssignmentId(String assignmentId) {
    if (_selectedAssignmentId == assignmentId) return;
    _selectedAssignmentId = assignmentId;
    fetchStudentsForSelectedAssignment();
    notifyListeners();
  }

  /// Change date filter and refetch
  void setSelectedDate(String date) {
    if (_selectedDate == date) return;
    _selectedDate = date;
    if (_selectedType != 'MY_ATTENDANCE') {
      fetchStudentsForSelectedAssignment();
    }
    notifyListeners();
  }

  /// Alias for refreshing students
  Future<void> fetchStudents() => fetchStudentsForSelectedAssignment();

  bool _pendingFetchStudents = false;

  /// Fetch students and their marked attendance records for currently selected class/date
  Future<void> fetchStudentsForSelectedAssignment({bool silent = false}) async {
    if (_fetchingStudents) {
      _pendingFetchStudents = true;
      return;
    }
    _fetchingStudents = true;
    final assignment = selectedAssignment;
    if (assignment == null) {
      _students = [];
      _fetchingStudents = false;
      notifyListeners();
      return;
    }

    final hasData = _students.isNotEmpty;
    if (!silent && !hasData) {
      _loadingStudents = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final res = await _repo.getAttendanceRecords(
        classId: assignment.classId,
        sectionId: assignment.sectionId,
        subjectId: _selectedType == 'SUBJECT' ? assignment.subjectId : null,
        date: _selectedDate,
        type: _selectedType,
      );

      _students = res['students'] as List<AttendanceRecordModel>? ?? [];
      _isOfflineMode = res['isOffline'] == true;
      final session = res['session'] as Map<String, dynamic>?;
      _currentSessionId = session?['id']?.toString() ?? res['sessionId']?.toString();

      // Cache snapshot of today's attendance so Teacher Dashboard displays instantly on app restart
      final todayIso = _formatDateIso(DateTime.now());
      if (_students.isNotEmpty && _selectedDate == todayIso) {
        try {
          final snapshot = jsonEncode({
            'assignmentId': _selectedAssignmentId,
            'date': _selectedDate,
            'type': _selectedType,
            'records': _students.map((s) => s.toJson()).toList(),
          });
          _storage.saveData('last_attendance_snapshot', snapshot);
        } catch (_) {}
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      if (!hasData) {
        _students = [];
      }
    } finally {
      _loadingStudents = false;
      _fetchingStudents = false;
      notifyListeners();
      if (_pendingFetchStudents) {
        _pendingFetchStudents = false;
        unawaited(fetchStudentsForSelectedAssignment(silent: silent));
      }
    }
  }

  /// Toggle or update attendance status for a single student
  void updateStudentStatus(String studentId, AttendanceStatus newStatus) {
    if (isReadOnly) return;
    final index = _students.indexWhere((s) => s.studentId == studentId);
    if (index != -1) {
      _students[index] = _students[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  /// Update remark / reason for an individual student
  void updateStudentReason(String studentId, String reason) {
    if (isReadOnly) return;
    final index = _students.indexWhere((s) => s.studentId == studentId);
    if (index != -1) {
      _students[index] = _students[index].copyWith(reason: reason);
      notifyListeners();
    }
  }

  /// Bulk mark all students (e.g. Present, Absent, Clear)
  void markAll(AttendanceStatus status) {
    if (isReadOnly) return;
    _students = _students.map((s) => s.copyWith(status: status)).toList();
    notifyListeners();
  }

  /// Save attendance records (Online or Offline Queue)
  Future<bool> saveAttendance() async {
    if (isReadOnly) {
      if (selectedAssignment?.canEdit == false) {
        _errorMessage = 'You have read-only access for this class attendance.';
      } else if (isReadOnlyByDate) {
        _errorMessage =
            'Attendance records older than 7 days are locked and read-only.';
      } else {
        _errorMessage =
            'Subject teachers can only take attendance for college / higher classes.';
      }
      notifyListeners();
      return false;
    }
    final assignment = selectedAssignment;
    if (assignment == null || _students.isEmpty) return false;

    // Check if any student is still unmarked
    final hasUnmarked = _students.any(
      (s) => s.status == AttendanceStatus.unmarked,
    );
    if (hasUnmarked) {
      _errorMessage = 'Please mark attendance for all students before saving.';
      notifyListeners();
      return false;
    }

    _saving = true;
    _errorMessage = null;
    _lastSaveResult = null;
    notifyListeners();

    try {
      final saveResult = await _repo.saveAttendanceRecords(
        classId: assignment.classId,
        sectionId: assignment.sectionId,
        subjectId: _selectedType == 'SUBJECT' ? assignment.subjectId : null,
        date: _selectedDate,
        type: _selectedType,
        records: _students,
      );

      _lastSaveResult = saveResult;
      if (saveResult == 'OFFLINE_SAVED') {
        _isOfflineMode = true;
      } else if (saveResult != null && saveResult.isNotEmpty) {
        _currentSessionId = saveResult;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Trigger sync for offline attendance queue
  Future<int> syncOfflineQueue({bool force = false}) async {
    if (_isSyncingQueue) return 0;
    if (!force &&
        _lastSyncTime != null &&
        DateTime.now().difference(_lastSyncTime!).inSeconds < 5) {
      return 0;
    }
    _isSyncingQueue = true;
    _lastSyncTime = DateTime.now();
    notifyListeners();

    try {
      final synced = await _syncService.syncPendingQueue();
      _pendingOfflineCount = await _db.getPendingSubmissionsCount();
      if (_pendingOfflineCount == 0) {
        _isOfflineMode = false;
      }
      notifyListeners();

      if (synced > 0) {
        await fetchStudentsForSelectedAssignment(silent: true);
      }
      return synced;
    } catch (e) {
      debugPrint("⚠️ [AttendanceProvider] Sync error: $e");
      return 0;
    } finally {
      _isSyncingQueue = false;
      _pendingOfflineCount = await _db.getPendingSubmissionsCount();
      if (_pendingOfflineCount == 0) {
        _isOfflineMode = false;
      }
      notifyListeners();
    }
  }

  String? get lastSyncError => _syncService.lastSyncError;

  Future<void> clearPendingOfflineQueue() async {
    await _syncService.clearQueue();
    _pendingOfflineCount = await _db.getPendingSubmissionsCount();
    if (_pendingOfflineCount == 0) {
      _isOfflineMode = false;
    }
    notifyListeners();
  }

  Future<void> discardSubmission(String id) async {
    await _syncService.discardSubmission(id);
    _pendingOfflineCount = await _db.getPendingSubmissionsCount();
    if (_pendingOfflineCount == 0) {
      _isOfflineMode = false;
    }
    notifyListeners();
  }

  Future<List<OfflineAttendanceQueueData>> getPendingQueueSubmissions() {
    return _db.getAllQueueSubmissions();
  }

  /// Fetch Teacher Self Check-in data & 30-day logs
  Future<void> fetchCheckInStatus({bool silent = false}) async {
    final hasData = _checkInData != null;
    if (!silent && !hasData) {
      _loadingCheckIn = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _checkInData = await _repo.getTeacherCheckIn();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loadingCheckIn = false;
      notifyListeners();
    }
  }

  /// Submit Teacher Punch In
  Future<String> submitCheckIn({double? latitude, double? longitude}) async {
    _saving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      double? lat = latitude;
      double? lng = longitude;

      // If coordinates not passed explicitly, attempt to determine current device GPS position
      if (lat == null || lng == null) {
        try {
          final pos = await LocationService.determinePosition();
          lat = pos.latitude;
          lng = pos.longitude;
        } catch (locErr) {
          debugPrint('Could not acquire location for check-in: $locErr');
        }
      }

      final res = await _repo.submitTeacherCheckIn(
        action: 'CHECK_IN',
        latitude: lat,
        longitude: lng,
      );
      await fetchCheckInStatus();
      return res['message']?.toString() ?? 'Checked in successfully!';
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Submit Teacher Punch Out
  Future<String> submitCheckOut({double? latitude, double? longitude}) async {
    _saving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      double? lat = latitude;
      double? lng = longitude;

      // If coordinates not passed explicitly, attempt to determine current device GPS position
      if (lat == null || lng == null) {
        try {
          final pos = await LocationService.determinePosition();
          lat = pos.latitude;
          lng = pos.longitude;
        } catch (locErr) {
          debugPrint('Could not acquire location for check-out: $locErr');
        }
      }

      final res = await _repo.submitTeacherCheckIn(
        action: 'CHECK_OUT',
        latitude: lat,
        longitude: lng,
      );
      await fetchCheckInStatus();
      return res['message']?.toString() ?? 'Checked out successfully!';
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivityDebounce?.cancel();
    _queueSub?.cancel();
    _connectivitySub?.cancel();
    super.dispose();
  }
}
