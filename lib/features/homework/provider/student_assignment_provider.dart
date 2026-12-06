import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import '../model/student_assignment_model.dart';
import '../service/student_assignment_service.dart';
import '../service/student_assignment_storage_service.dart';
import '../service/student_assignment_sync_service.dart';

class StudentAssignmentProvider extends ChangeNotifier {
  final StudentAssignmentService _service;
  final StudentAssignmentStorageService _storage;
  final StudentAssignmentSyncService _syncService;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _connectivityDebounce;
  DateTime? _lastSyncTime;

  StudentAssignmentProvider({
    StudentAssignmentService? service,
    StudentAssignmentStorageService? storage,
    StudentAssignmentSyncService? syncService,
  })  : _service = service ?? StudentAssignmentService(),
        _storage = storage ?? StudentAssignmentStorageService(),
        _syncService = syncService ?? StudentAssignmentSyncService() {
    _loadInitialCache();
    _initConnectivityListener();
  }

  List<StudentAssignmentModel> _assignments = [];
  String _filterTab = 'ALL'; // ALL, TODO, SUBMITTED, GRADED
  String _searchQuery = '';

  bool _loading = false;
  bool _submitting = false;
  bool _isSyncing = false;
  bool _isOfflineMode = false;
  int _pendingOfflineCount = 0;
  String? _error;
  String? _successMessage;

  // Getters
  List<StudentAssignmentModel> get assignments => _assignments;
  String get filterTab => _filterTab;
  String get searchQuery => _searchQuery;
  bool get loading => _loading;
  bool get submitting => _submitting;
  bool get isSyncing => _isSyncing;
  bool get isOfflineMode => _isOfflineMode;
  int get pendingOfflineCount => _pendingOfflineCount;
  String? get error => _error;
  String? get successMessage => _successMessage;

  List<StudentAssignmentModel> get filteredAssignments {
    return _assignments.where((item) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.subjectName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.teacherName.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesTab = true;
      if (_filterTab == 'TODO') {
        matchesTab = !item.isSubmitted;
      } else if (_filterTab == 'SUBMITTED') {
        matchesTab = item.isSubmitted && !item.isGraded;
      } else if (_filterTab == 'GRADED') {
        matchesTab = item.isGraded;
      }

      return matchesSearch && matchesTab;
    }).toList();
  }

  int get totalCount => _assignments.length;
  int get todoCount => _assignments.where((a) => !a.isSubmitted).length;
  int get submittedCount =>
      _assignments.where((a) => a.isSubmitted && !a.isGraded).length;
  int get gradedCount => _assignments.where((a) => a.isGraded).length;

  void setFilterTab(String tab) {
    _filterTab = tab;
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
      final cached = await _storage.getCachedAssignments();
      _pendingOfflineCount = await _storage.getPendingSubmissionsCount();

      if (cached.isNotEmpty && _assignments.isEmpty) {
        _assignments = await _enrichWithPendingSubmissions(cached);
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
          _connectivityDebounce = Timer(const Duration(milliseconds: 500), () async {
            final count = await _storage.getPendingSubmissionsCount();
            _pendingOfflineCount = count;
            if (count > 0 && !_isSyncing) {
              final canSync = _lastSyncTime == null ||
                  DateTime.now().difference(_lastSyncTime!).inSeconds >= 5;
              if (canSync) {
                debugPrint(
                  '📶 [StudentAssignmentProvider] Internet connection restored! Auto-syncing $count pending assignment submissions...',
                );
                syncOfflineSubmissions();
              }
            }
          });
        }
      });
    } catch (e) {
      debugPrint('⚠️ [StudentAssignmentProvider] Could not initialize connectivity listener: $e');
    }
  }

  Future<List<StudentAssignmentModel>> _enrichWithPendingSubmissions(
    List<StudentAssignmentModel> list,
  ) async {
    final pending = await _storage.getPendingSubmissions();
    _pendingOfflineCount = pending.length;
    if (pending.isEmpty) return list;

    final pendingMap = {for (var p in pending) p.assignmentId: p};

    return list.map((a) {
      if (pendingMap.containsKey(a.id)) {
        final p = pendingMap[a.id]!;
        return a.copyWith(
          isOfflinePending: true,
          displayStatus: 'Submitted',
          submissionText: p.submissionText,
        );
      }
      return a;
    }).toList();
  }

  /// Fetch all student assignments
  Future<void> fetchAssignments({bool silent = false}) async {
    final hasData = _assignments.isNotEmpty;
    if (!silent && !hasData) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final remoteList = await _service.fetchAssignments();
      remoteList.sort((a, b) {
        final dateA =
            DateTime.tryParse(a.createdAt ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final dateB =
            DateTime.tryParse(b.createdAt ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return dateB.compareTo(dateA);
      });

      // Cache raw remote list for offline availability
      await _storage.cacheAssignments(remoteList);

      // Merge any pending offline submissions so local optimistic state is preserved
      _assignments = await _enrichWithPendingSubmissions(remoteList);
      _isOfflineMode = false;
      _error = null;
    } catch (e) {
      debugPrint('⚠️ [StudentAssignmentProvider] Network fetch failed: $e');
      if (NetworkException.isConnectivityError(e)) {
        final cached = await _storage.getCachedAssignments();
        if (cached.isNotEmpty) {
          _assignments = await _enrichWithPendingSubmissions(cached);
          _isOfflineMode = true;
          _error = null;
          return;
        }
      }
      _isOfflineMode = false;
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Submit or draft assignment (Supports Online & Offline Queue)
  Future<bool> submitAssignment(
    String assignmentId, {
    String submissionText = '',
    bool isFinal = true,
    List<Map<String, dynamic>> attachments = const [],
  }) async {
    _submitting = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final processedAttachments = <Map<String, dynamic>>[];
      for (int i = 0; i < attachments.length; i++) {
        final attachment = attachments[i];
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
          } catch (uploadErr) {
            final msg = uploadErr.toString().toLowerCase();
            final isOfflineErr = msg.contains('no internet') ||
                msg.contains('socketexception') ||
                msg.contains('timeout') ||
                msg.contains('network');
            if (isOfflineErr) {
              // If offline, keep local path for later upload via offline sync queue
              processedAttachments.add(attachment);
            } else {
              rethrow;
            }
          }
        } else if (path != null && path.startsWith('http')) {
          processedAttachments.add(attachment);
        }
      }

      final success = await _service.submitAssignment(
        assignmentId,
        submissionText: submissionText,
        isFinal: isFinal,
        attachments: processedAttachments,
      );

      if (success) {
        _successMessage = isFinal
            ? 'Assignment submitted successfully!'
            : 'Draft saved!';
        // Remove from pending offline queue if it was there
        await _storage.removePendingSubmission(assignmentId);
        _pendingOfflineCount = await _storage.getPendingSubmissionsCount();
        await fetchAssignments(silent: true);
        return true;
      }
      return false;
    } catch (e) {
      if (!NetworkException.isConnectivityError(e)) {
        _error = e.toString().replaceAll('Exception: ', '');
        return false;
      }

      debugPrint(
        '⚠️ [StudentAssignmentProvider] Online submission failed ($e). Enqueuing to Offline Queue.',
      );

      // Save to persistent offline queue
      final offlineSubmission = OfflineStudentSubmissionModel(
        assignmentId: assignmentId,
        submissionText: submissionText,
        isFinal: isFinal,
        attachments: attachments,
        submittedAt: DateTime.now(),
        syncStatus: 'PENDING',
      );

      await _storage.enqueueSubmission(offlineSubmission);
      _pendingOfflineCount = await _storage.getPendingSubmissionsCount();
      _isOfflineMode = true;

      // Optimistically update assignment in-memory
      final idx = _assignments.indexWhere((a) => a.id == assignmentId);
      if (idx != -1) {
        _assignments[idx] = _assignments[idx].copyWith(
          isOfflinePending: true,
          displayStatus: 'Submitted',
          submissionText: submissionText,
        );
      }

      _successMessage =
          'Saved to offline queue ($_pendingOfflineCount pending). Will auto-sync when online.';
      return true;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  /// Trigger sync for pending offline submissions
  Future<int> syncOfflineSubmissions() async {
    if (_isSyncing) return 0;
    if (_lastSyncTime != null &&
        DateTime.now().difference(_lastSyncTime!).inSeconds < 5) {
      return 0;
    }
    _isSyncing = true;
    _lastSyncTime = DateTime.now();
    notifyListeners();

    try {
      final count = await _syncService.syncPendingSubmissions();
      _pendingOfflineCount = await _storage.getPendingSubmissionsCount();
      if (count > 0) {
        _successMessage = 'Synced $count offline assignment submission${count > 1 ? 's' : ''}!';
        await fetchAssignments(silent: true);
      }
      return count;
    } catch (e) {
      debugPrint('⚠️ [StudentAssignmentProvider] Sync error: $e');
      return 0;
    } finally {
      _isSyncing = false;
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
