import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../model/homework_model.dart';
import '../service/homework_service.dart';
import '../service/teacher_homework_storage_service.dart';
import '../service/teacher_homework_sync_service.dart';

class HomeworkProvider extends ChangeNotifier {
  final HomeworkService _service;
  final TeacherHomeworkStorageService _storage;
  final TeacherHomeworkSyncService _syncService;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _connectivityDebounce;
  DateTime? _lastSyncTime;

  HomeworkProvider({
    HomeworkService? service,
    TeacherHomeworkStorageService? storage,
    TeacherHomeworkSyncService? syncService,
  }) : _service = service ?? HomeworkService(),
       _storage = storage ?? TeacherHomeworkStorageService(),
       _syncService = syncService ?? TeacherHomeworkSyncService() {
    _loadInitialCache();
    _initConnectivityListener();
  }

  List<TeacherHomeworkModel> _assignments = [];
  List<TeacherAssignmentOptionModel> _options = [];
  List<TeacherSubmissionModel> _submissions = [];
  String? _selectedHomeworkId;

  String? _filterClass;
  String? _filterSubject;
  String _filterStatus = 'ALL'; // ALL, PUBLISHED, DRAFT, CLOSED
  String _searchQuery = '';

  bool _loading = false;
  bool _saving = false;
  bool _isSyncing = false;
  bool _isOfflineMode = false;
  int _pendingOfflineCount = 0;
  bool _loadingSubmissions = false;
  String? _error;
  String? _successMessage;

  // Getters
  List<TeacherHomeworkModel> get assignments => _assignments;
  List<TeacherAssignmentOptionModel> get options => _options;
  List<TeacherSubmissionModel> get submissions => _submissions;
  String? get selectedHomeworkId => _selectedHomeworkId;
  String? get filterClass => _filterClass;
  String? get filterSubject => _filterSubject;
  String get filterStatus => _filterStatus;
  String get searchQuery => _searchQuery;
  bool get loading => _loading;
  bool get saving => _saving;
  bool get isSyncing => _isSyncing;
  bool get isOfflineMode => _isOfflineMode;
  int get pendingOfflineCount => _pendingOfflineCount;
  bool get loadingSubmissions => _loadingSubmissions;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // Filtered List
  List<TeacherHomeworkModel> get filteredAssignments {
    return _assignments.where((item) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.subjectName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.className.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus =
          _filterStatus == 'ALL' ||
          item.status.toUpperCase() == _filterStatus.toUpperCase();

      final matchesClass =
          _filterClass == null ||
          _filterClass!.isEmpty ||
          item.className == _filterClass;

      final matchesSubject =
          _filterSubject == null ||
          _filterSubject!.isEmpty ||
          item.subjectName == _filterSubject;

      return matchesSearch && matchesStatus && matchesClass && matchesSubject;
    }).toList();
  }

  // Summary Metrics
  int get totalAssignmentsCount => _assignments.length;
  int get activeCount =>
      _assignments.where((a) => a.status.toUpperCase() == 'PUBLISHED').length;
  int get draftCount =>
      _assignments.where((a) => a.status.toUpperCase() == 'DRAFT').length;
  int get dueSoonCount => _assignments
      .where((a) => a.isDueSoon && a.status.toUpperCase() == 'PUBLISHED')
      .length;
  int get totalSubmissionsCount =>
      _assignments.fold(0, (sum, a) => sum + a.submittedCount);
  int get totalStudentsCount =>
      _assignments.fold(0, (sum, a) => sum + a.totalStudents);

  // Setters & Filters
  void setFilterStatus(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setFilterClass(String? className) {
    _filterClass = className;
    notifyListeners();
  }

  void setFilterSubject(String? subjectName) {
    _filterSubject = subjectName;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> _loadInitialCache() async {
    try {
      final cached = await _storage.getCachedTeacherData();
      _pendingOfflineCount = await _storage.getPendingCreationsCount();

      if (cached != null && _assignments.isEmpty) {
        _assignments = cached.assignments;
        _options = cached.options;
        _isOfflineMode = true;
        notifyListeners();
      }
    } catch (_) {}
  }

  void _initConnectivityListener() {
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
        final isOnline = results.any((r) => r != ConnectivityResult.none);
        if (isOnline) {
          _connectivityDebounce?.cancel();
          _connectivityDebounce = Timer(
            const Duration(milliseconds: 500),
            () async {
              final count = await _storage.getPendingCreationsCount();
              _pendingOfflineCount = count;
              if (count > 0 && !_isSyncing) {
                final canSync =
                    _lastSyncTime == null ||
                    DateTime.now().difference(_lastSyncTime!).inSeconds >= 5;
                if (canSync) {
                  debugPrint(
                    '📶 [HomeworkProvider] Internet connection restored! Auto-syncing $count pending homework creations...',
                  );
                  syncOfflineCreations();
                }
              }
            },
          );
        }
      });
    } catch (e) {
      debugPrint(
        '⚠️ [HomeworkProvider] Could not initialize connectivity listener: $e',
      );
    }
  }

  /// Fetch Teacher Assignments & Options
  Future<bool> fetchAssignments({bool silent = false}) async {
    final hasData = _assignments.isNotEmpty;
    if (!silent && !hasData) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final res = await _service.fetchAssignmentsAndOptions();
      _assignments = res.assignments;
      _options = res.options;
      _isOfflineMode = false;
      _error = null;

      // Cache locally
      await _storage.cacheTeacherData(res);
      _pendingOfflineCount = await _storage.getPendingCreationsCount();
      return true;
    } catch (e) {
      debugPrint('⚠️ [HomeworkProvider] Network fetch failed: $e');
      final cached = await _storage.getCachedTeacherData();
      if (cached != null) {
        _assignments = cached.assignments;
        _options = cached.options;
        _isOfflineMode = true;
        _error = null;
      } else {
        _error = e.toString().replaceAll('Exception: ', '');
      }
      return false;
    } finally {
      if (!silent || !hasData) {
        _loading = false;
      }
      notifyListeners();
    }
  }

  /// Create Homework (Supports Online & Offline Queue)
  Future<bool> createAssignment(Map<String, dynamic> payload) async {
    _saving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    bool createdOnline = false;
    try {
      await _processPayloadAttachments(payload);
      final created = await _service.createAssignment(payload);
      createdOnline = true;
      _assignments.insert(0, created);
      _successMessage = 'Assignment created successfully!';
    } catch (e) {
      final errLower = e.toString().toLowerCase();
      final isNetworkErr =
          errLower.contains('socketexception') ||
          errLower.contains('connection') ||
          errLower.contains('timeout') ||
          errLower.contains('network') ||
          errLower.contains('no internet') ||
          errLower.contains('failed host lookup');

      if (!isNetworkErr) {
        _error = e.toString().replaceAll('Exception: ', '');
        return false;
      }

      debugPrint(
        '⚠️ [HomeworkProvider] Online creation failed ($e). Saving to offline queue.',
      );

      final tempId = 'offline_${DateTime.now().millisecondsSinceEpoch}';
      final creation = OfflineTeacherHomeworkCreationModel(
        tempId: tempId,
        payload: payload,
        createdAt: DateTime.now(),
      );

      await _storage.enqueueCreation(creation);
      _pendingOfflineCount = await _storage.getPendingCreationsCount();
      _isOfflineMode = true;

      // Optimistically add to list as draft/offline pending
      final title = (payload['title'] ?? 'New Homework').toString();
      final className =
          (payload['className'] ?? payload['class_name'] ?? 'Class').toString();
      final subjectName =
          (payload['subjectName'] ?? payload['subject_name'] ?? 'Subject')
              .toString();

      final optimisticItem = TeacherHomeworkModel(
        id: tempId,
        title: title,
        description: (payload['description'] ?? '').toString(),
        dueDate:
            payload['dueDate']?.toString() ?? payload['due_date']?.toString(),
        status: 'DRAFT',
        className: className,
        subjectName: subjectName,
        isOfflinePending: true,
      );

      _assignments.insert(0, optimisticItem);
      _successMessage =
          '💾 Saved to offline queue ($_pendingOfflineCount pending). Will auto-sync when online.';
      return true;
    } finally {
      _saving = false;
      notifyListeners();
    }

    if (createdOnline) {
      try {
        await fetchAssignments(silent: true);
      } catch (_) {}
    }
    return true;
  }

  /// Trigger sync for pending offline homework creations
  Future<int> syncOfflineCreations() async {
    if (_isSyncing) return 0;
    if (_lastSyncTime != null &&
        DateTime.now().difference(_lastSyncTime!).inSeconds < 5) {
      return 0;
    }
    _isSyncing = true;
    _lastSyncTime = DateTime.now();
    notifyListeners();

    try {
      final count = await _syncService.syncPendingCreations();
      _pendingOfflineCount = await _storage.getPendingCreationsCount();
      if (count > 0) {
        _assignments.removeWhere((a) => a.isOfflinePending);
        _successMessage =
            '✅ Synced $count offline homework creation${count > 1 ? 's' : ''}!';
        await fetchAssignments(silent: true);
      }
      return count;
    } catch (e) {
      debugPrint('⚠️ [HomeworkProvider] Sync error: $e');
      return 0;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Update Homework
  Future<bool> updateAssignment(String id, Map<String, dynamic> payload) async {
    _saving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _processPayloadAttachments(payload);
      await _service.updateAssignment(id, payload);
      await fetchAssignments();
      _successMessage = 'Assignment updated successfully!';
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<void> _processPayloadAttachments(Map<String, dynamic> payload) async {
    if (payload['attachments'] != null) {
      final attachments = payload['attachments'] as List;
      final List<Map<String, dynamic>> processedAttachments = [];

      for (int i = 0; i < attachments.length; i++) {
        final attachment = attachments[i] as Map<String, dynamic>;
        final path = attachment['path'] as String?;
        final fileUrl = attachment['fileUrl'] as String?;

        if (fileUrl != null && fileUrl.isNotEmpty) {
          processedAttachments.add(attachment);
        } else if (path != null &&
            path.isNotEmpty &&
            !path.startsWith('http')) {
          try {
            final uploadedData = await _service.uploadFile(path);
            processedAttachments.add(uploadedData);
          } catch (_) {
            processedAttachments.add(attachment);
          }
        } else if (path != null && path.startsWith('http')) {
          processedAttachments.add(attachment);
        }
      }

      payload['attachments'] = processedAttachments;
    }
  }

  /// Archive / Delete Homework
  Future<bool> archiveAssignment(String id) async {
    _saving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _service.archiveAssignment(id);
      _assignments.removeWhere((a) => a.id == id);
      _successMessage = 'Assignment archived successfully!';
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Permanently delete Homework (online or offline-pending)
  Future<bool> deleteAssignment(String id) async {
    _saving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      // If offline-pending, just remove from local queue
      final isOffline = id.startsWith('offline_');
      if (isOffline) {
        await _storage.removePendingCreation(id);
        _pendingOfflineCount = await _storage.getPendingCreationsCount();
        _assignments.removeWhere((a) => a.id == id);
        _successMessage = 'Offline assignment removed.';
        return true;
      }

      await _service.deleteAssignment(id);
      _assignments.removeWhere((a) => a.id == id);
      _successMessage = 'Assignment deleted permanently!';
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Fetch Submissions for Homework
  Future<bool> fetchSubmissions(String homeworkId) async {
    _selectedHomeworkId = homeworkId;
    _loadingSubmissions = true;
    _error = null;
    notifyListeners();

    try {
      _submissions = await _service.fetchSubmissions(homeworkId);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _loadingSubmissions = false;
      notifyListeners();
    }
  }

  /// Grade a submission
  Future<bool> gradeSubmission(
    String homeworkId,
    String submissionId, {
    double? obtainedMarks,
    String? remarks,
  }) async {
    _saving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final success = await _service.gradeSubmission(
        homeworkId,
        submissionId,
        obtainedMarks: obtainedMarks,
        remarks: remarks,
      );
      if (success) {
        await fetchSubmissions(homeworkId);
        _successMessage = 'Submission graded successfully!';
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _connectivityDebounce?.cancel();
    _connectivitySub?.cancel();
    super.dispose();
  }
}
