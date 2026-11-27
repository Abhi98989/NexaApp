import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../../../app.dart';
import '../../../shared/enums/user_role.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/services/fcm_topic_manager.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/app_bootstrapper_service.dart';
import '../../../core/database/app_database.dart';
import '../../notification/provider/notification_provider.dart';
import '../model/user_model.dart';
import '../repo/auth_repo.dart';
import '../repo/auth_repo_impl.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepo _authRepo;

  AuthProvider({AuthRepo? authRepo})
      : _authRepo = authRepo ?? AuthRepoImpl();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  String? get currentUserId => _currentUser?.id;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Role & Institution Shortcuts for UI navigation
  String? get roleCode => _currentUser?.institution?.roleCode ?? _currentUser?.accountType;
  UserRole get userRole => UserRole.fromString(roleCode);
  String? get roleName => _currentUser?.institution?.roleName ?? _currentUser?.accountType;
  String? get institutionId => _currentUser?.institution?.institutionId;
  String? get institutionName => _currentUser?.institution?.institutionName;

  /// User Login
  Future<bool> login({required String identifier, required String password}) async {
    _setLoading(true);
    _clearMessages();

    try {
      final user = await _authRepo.login(identifier: identifier, password: password);
      _currentUser = user;

      final rCode = user.institution?.roleCode ?? user.accountType;
      await LocalStorage().saveData('roleCode', rCode);
      await LocalStorage().saveData('username', user.username);
      await LocalStorage().saveData('userId', user.id);
      await LocalStorage().saveData('fullName', user.fullName ?? user.username);
      try {
        await LocalStorage().saveData('cached_user_profile', jsonEncode(user.toJson()));
      } catch (_) {}

      // Subscribe to appropriate FCM topics for this user's role
      FCMTopicManager.subscribeUserTopics(
        userId: user.id,
        institutionId: user.institution?.institutionId,
        role: rCode,
      );

      // Register device FCM token with backend
      FCMService.registerTokenWithBackend();

      // Load and refresh user-specific 30-day notifications
      final navContext = appNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        try {
          Provider.of<NotificationProvider>(navContext, listen: false).initForUser(user.id);
        } catch (_) {}
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  /// Auto-login on app initialization - instant resolution from cached session
  Future<void> tryAutoLogin() async {
    _setLoading(true);
    try {
      final secureStorage = SecureStorageService();
      var token = secureStorage.read('token') ??
          secureStorage.read('nexa_access_token') ??
          secureStorage.read('nexa_session') ??
          secureStorage.read('saved_cookies');
      if (token == null || token.isEmpty) {
        final results = await Future.wait([
          secureStorage.readAsync('token'),
          secureStorage.readAsync('nexa_access_token'),
          secureStorage.readAsync('nexa_session'),
          secureStorage.readAsync('saved_cookies'),
        ]);
        token = results.firstWhere(
          (v) => v != null && v.isNotEmpty,
          orElse: () => null,
        );
      }

      if (token == null || token.toString().isEmpty) {
        _currentUser = null;
        return;
      }

      // 1. Immediately hydrate from cached full profile if available
      final cachedProfileStr = LocalStorage().getDataSync('cached_user_profile') ??
          await LocalStorage().getData('cached_user_profile');
      if (cachedProfileStr is String && cachedProfileStr.isNotEmpty) {
        try {
          final decoded = jsonDecode(cachedProfileStr) as Map<String, dynamic>;
          _currentUser = UserModel.fromJson(decoded);
        } catch (_) {}
      }

      // 2. Cross-check against stored authoritative roleCode to prevent role downgrade
      final storedRoleCode = LocalStorage().getDataSync('roleCode') ?? await LocalStorage().getData('roleCode');
      final storedUsername = LocalStorage().getDataSync('username') ?? 'User';
      final storedUserId = LocalStorage().getDataSync('userId');
      final storedFullName = LocalStorage().getDataSync('fullName');
      final storedInstId = LocalStorage().getDataSync('institutionId');
      final storedInstName = LocalStorage().getDataSync('institutionName');

      if (storedRoleCode != null && storedRoleCode.toString().isNotEmpty) {
        final parsedStoredRole = UserRole.fromString(storedRoleCode);
        if (_currentUser == null || (_currentUser!.role == UserRole.student && parsedStoredRole != UserRole.student)) {
          _currentUser = UserModel(
            id: _currentUser?.id.isNotEmpty == true ? _currentUser!.id : (storedUserId?.toString() ?? '1'),
            username: _currentUser?.username.isNotEmpty == true ? _currentUser!.username : storedUsername.toString(),
            fullName: _currentUser?.fullName ?? storedFullName?.toString() ?? storedUsername.toString(),
            email: _currentUser?.email,
            accountType: storedRoleCode.toString(),
            phone: _currentUser?.phone,
            avatarUrl: _currentUser?.avatarUrl,
            status: _currentUser?.status ?? 'ACTIVE',
            institution: InstitutionModel(
              institutionId: _currentUser?.institution?.institutionId ?? storedInstId?.toString(),
              institutionName: _currentUser?.institution?.institutionName ?? storedInstName?.toString(),
              roleCode: storedRoleCode.toString(),
              roleName: storedRoleCode.toString() == 'TEACHER'
                  ? 'Teacher'
                  : (storedRoleCode.toString() == 'LIBRARIAN'
                      ? 'Librarian'
                      : (storedRoleCode.toString().contains('ADMIN')
                          ? 'School Admin'
                          : 'Student')),
            ),
          );
        }
      }

      // 2. Refresh profile in background if cached user exists, or await quickly only if cold start without cache
      if (_currentUser != null) {
        // Cached user is ready - refresh silently in background so splash never blocks
        _refreshProfileInBackground();
      } else {
        // First login/cold start without cache: await with short 2s timeout
        try {
          final user = await _authRepo.fetchProfile().timeout(const Duration(milliseconds: 2000));
          if (user != null) {
            _currentUser = user;
            final rCode = user.institution?.roleCode ?? user.accountType;
            LocalStorage().saveData('roleCode', rCode);
            LocalStorage().saveData('username', user.username);
            LocalStorage().saveData('userId', user.id);
            LocalStorage().saveData('fullName', user.fullName ?? user.username);
            LocalStorage().saveData('cached_user_profile', jsonEncode(user.toJson()));
          }
        } catch (networkErr) {
          debugPrint(
            "ℹ️ [AuthProvider] Cold start profile fetch timeout/error ($networkErr).",
          );
        }
      }

      // 3. Non-blocking background FCM topic subscription
      if (_currentUser != null) {
        final rCode = _currentUser!.institution?.roleCode ?? _currentUser!.accountType;
        if (_currentUser!.id.isNotEmpty) {
          FCMTopicManager.subscribeUserTopics(
            userId: _currentUser!.id,
            institutionId: _currentUser!.institution?.institutionId,
            role: rCode,
          ).catchError((_) {});
        }

        FCMService.registerTokenWithBackend().catchError((_) {});

        final navContext = appNavigatorKey.currentContext;
        if (navContext != null && navContext.mounted) {
          try {
            Provider.of<NotificationProvider>(navContext, listen: false).initForUser(_currentUser!.id);
          } catch (_) {}
        }
      }
    } catch (e) {
      debugPrint("⚠️ [AuthProvider] Error in tryAutoLogin: $e");
    } finally {
      _setLoading(false);
    }
  }

  void _refreshProfileInBackground() {
    _authRepo.fetchProfile().timeout(const Duration(seconds: 4)).then((user) async {
      if (user != null) {
        _currentUser = user;
        final rCode = user.institution?.roleCode ?? user.accountType;
        LocalStorage().saveData('roleCode', rCode);
        LocalStorage().saveData('username', user.username);
        LocalStorage().saveData('userId', user.id);
        LocalStorage().saveData('fullName', user.fullName ?? user.username);
        LocalStorage().saveData('cached_user_profile', jsonEncode(user.toJson()));
        notifyListeners();
      }
    }).catchError((networkErr) {
      debugPrint("ℹ️ [AuthProvider] Background profile refresh non-fatal: $networkErr");
    });
  }

  /// Change Password
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async {
    _setLoading(true);
    _clearMessages();

    try {
      final success = await _authRepo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (success) {
        _successMessage = 'Password changed successfully.';
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  /// Forgot Password Request
  Future<String> forgotPassword(String identifier) async {
    _setLoading(true);
    _clearMessages();

    try {
      final message = await _authRepo.forgotPassword(identifier);
      _successMessage = message;
      _setLoading(false);
      return message;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      rethrow;
    }
  }

  /// Logout
  Future<void> logout() async {
    _setLoading(true);
    try {
      // 1. Unsubscribe from all active FCM topics
      await FCMTopicManager.unsubscribeAllTopics();
      // 2. Perform backend logout
      await _authRepo.logout();
      // 3. Clear cached rosters & assignments in Drift SQLite
      try {
        await AppDatabase.instance.clearAssignments();
        await AppDatabase.instance.clearStudents();
        await AppDatabase.instance.clearAllPendingAttendanceSubmissions();
      } catch (e) {
        debugPrint("⚠️ [Auth] Error clearing cached SQLite data: $e");
      }
      // 4. Clear cached in-app notifications & bootstrapper state
      AppBootstrapperService.reset();
      await LocalStorage().removeData('cached_user_profile');
      await LocalStorage().removeData('cached_student_profile');
      final navContext = appNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        try {
          Provider.of<NotificationProvider>(navContext, listen: false).clear();
        } catch (_) {}
      }
    } finally {
      _currentUser = null;
      _clearMessages();
      _setLoading(false);
    }
  }

  /// State Helper Utilities
  void _safeNotifyListeners() {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks ||
        scheduler.schedulerPhase == SchedulerPhase.midFrameMicrotasks) {
      scheduler.addPostFrameCallback((_) {
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    _safeNotifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  void clearError() {
    _errorMessage = null;
    _safeNotifyListeners();
  }
}
