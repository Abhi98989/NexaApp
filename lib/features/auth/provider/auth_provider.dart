import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../../../app.dart';
import '../../../core/constants/app_permissions.dart';
import '../../../shared/enums/user_role.dart';
import '../../../core/router/app_router.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/services/app_bootstrapper_service.dart';
import '../../../core/services/fcm_topic_manager.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/session_cleanup_service.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../notification/provider/notification_provider.dart';
import '../model/user_model.dart';
import '../repo/auth_repo.dart';
import '../repo/auth_repo_impl.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepo _authRepo;

  AuthProvider({AuthRepo? authRepo}) : _authRepo = authRepo ?? AuthRepoImpl() {
    SessionCleanupService.onSessionExpired = () {
      _currentUser = null;
      AppBootstrapperService.reset();
      _safeNotifyListeners();

      final nav = appNavigatorKey.currentState;
      if (nav != null && nav.mounted) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          final currentNav = appNavigatorKey.currentState;
          if (currentNav == null || !currentNav.mounted) return;
          currentNav.pushNamedAndRemoveUntil(AppRouter.login, (route) => false);
          final ctx = appNavigatorKey.currentContext;
          if (ctx != null && ctx.mounted) {
            AppSnackbar.showWarning(
              ctx,
              'Session expired or credentials updated. Please sign in again.',
            );
          }
        });
      }
    };
  }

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
  String? get roleCode =>
      _currentUser?.institution?.roleCode ?? _currentUser?.accountType;
  UserRole get userRole => UserRole.fromString(roleCode);
  String? get roleName =>
      _currentUser?.institution?.roleName ?? _currentUser?.accountType;
  String? get institutionId => _currentUser?.institution?.institutionId;
  String? get institutionName => _currentUser?.institution?.institutionName;

  /// Human-readable post/position (e.g. Principal, Vice Principal, Head Teacher, Teacher).
  String get displayPosition {
    final code = (roleCode ?? '').toUpperCase().trim();
    switch (code) {
      case 'PRINCIPAL':
        return 'Principal';
      case 'VICE_PRINCIPAL':
        return 'Vice Principal';
      case 'HEAD_TEACHER':
        return 'Head Teacher';
      case 'COORDINATOR':
        return 'Coordinator';
      case 'SCHOOL_ADMIN':
      case 'ADMIN':
        return 'School Admin';
      case 'SUPER_ADMIN':
      case 'PLATFORM_USER':
        return 'Super Admin';
      case 'ACCOUNTANT':
        return 'Accountant';
      case 'LIBRARIAN':
        return 'Librarian';
      case 'RECEPTIONIST':
        return 'Receptionist';
      case 'TEACHER':
        return 'Teacher';
      default:
        final name = _currentUser?.institution?.roleName?.trim();
        if (name != null &&
            name.isNotEmpty &&
            name.toUpperCase() != 'INSTITUTION_USER' &&
            name.toUpperCase() != 'USER') {
          return name;
        }
        return userRole.label;
    }
  }

  /// Effective permission set: server-supplied permissions take precedence,
  /// with role defaults as seamless fallback for cached sessions.
  Set<String> get permissions {
    final serverPerms = _currentUser?.effectivePermissions ?? const <String>[];
    if (serverPerms.isNotEmpty) return serverPerms.toSet();
    return AppPermissions.defaultsForRole(roleCode);
  }

  bool hasPermission(String permission) => permissions.contains(permission);

  bool hasAnyPermission(Iterable<String> required) =>
      required.any(permissions.contains);

  /// User Login
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _setLoading(true);
    _clearMessages();

    try {
      final user = await _authRepo.login(
        identifier: identifier,
        password: password,
      );
      _currentUser = user;

      final rCode = user.institution?.roleCode ?? user.accountType;
      await LocalStorage().saveData('roleCode', rCode);
      await LocalStorage().saveData('username', user.username);
      await LocalStorage().saveData('userId', user.id);
      await LocalStorage().saveData('last_user_id', user.id);
      await LocalStorage().saveData('fullName', user.fullName ?? user.username);
      try {
        await SecureStorageService().write(
          'cached_auth_user',
          jsonEncode(user.toJson()),
        );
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
          Provider.of<NotificationProvider>(
            navContext,
            listen: false,
          ).initForUser(user.id);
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
      var token =
          secureStorage.read('token') ??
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

      // 1. Immediately hydrate from dedicated auth cache (with fallback for legacy cache)
      final cachedAuthStr =
          secureStorage.read('cached_auth_user') ??
          await secureStorage.readAsync('cached_auth_user') ??
          secureStorage.read('cached_user_profile') ??
          await secureStorage.readAsync('cached_user_profile');
      if (cachedAuthStr != null && cachedAuthStr.isNotEmpty) {
        try {
          final decoded = jsonDecode(cachedAuthStr) as Map<String, dynamic>;
          var hydrated = UserModel.fromJson(decoded);
          final storedRole =
              secureStorage.read('roleCode') ??
              await secureStorage.readAsync('roleCode') ??
              LocalStorage().getDataSync('roleCode')?.toString();
          if (storedRole != null &&
              storedRole.isNotEmpty &&
              storedRole.toUpperCase() != 'INSTITUTION_USER' &&
              (hydrated.institution?.roleCode == null ||
                  hydrated.institution!.roleCode!.toUpperCase() ==
                      'INSTITUTION_USER')) {
            hydrated = hydrated.mergeWith(
              UserModel(
                id: hydrated.id,
                username: hydrated.username,
                accountType: hydrated.accountType,
                institution: InstitutionModel(
                  membershipId: hydrated.institution?.membershipId,
                  institutionId: hydrated.institution?.institutionId,
                  institutionName: hydrated.institution?.institutionName,
                  roleCode: storedRole,
                  roleName: hydrated.institution?.roleName,
                  permissions: hydrated.effectivePermissions,
                ),
              ),
            );
          }
          _currentUser = hydrated;
        } catch (_) {}
      }

      // 2. Refresh profile in background if cached user exists, or await quickly only if cold start without cache
      if (_currentUser != null) {
        // Cached user is ready - refresh silently in background so splash never blocks
        _refreshProfileInBackground();
      } else {
        // First login/cold start without cache: await with short 2s timeout
        try {
          final user = await _authRepo.fetchProfile().timeout(
            const Duration(milliseconds: 2000),
          );
          if (user != null) {
            _currentUser = user;
            final rCode = user.institution?.roleCode ?? user.accountType;
            if (rCode.toUpperCase() != 'INSTITUTION_USER') {
              LocalStorage().saveData('roleCode', rCode);
              await secureStorage.write('roleCode', rCode);
            }
            LocalStorage().saveData('username', user.username);
            LocalStorage().saveData('userId', user.id);
            LocalStorage().saveData('last_user_id', user.id);
            LocalStorage().saveData('fullName', user.fullName ?? user.username);
            await secureStorage.write(
              'cached_auth_user',
              jsonEncode(user.toJson()),
            );
          }
        } catch (networkErr) {
          debugPrint(
            "ℹ️ [AuthProvider] Cold start profile fetch timeout/error ($networkErr).",
          );
        }
      }

      // 3. Non-blocking background FCM topic subscription
      if (_currentUser != null) {
        final rCode =
            _currentUser!.institution?.roleCode ?? _currentUser!.accountType;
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
            Provider.of<NotificationProvider>(
              navContext,
              listen: false,
            ).initForUser(_currentUser!.id);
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
    _authRepo
        .fetchProfile()
        .timeout(const Duration(seconds: 4))
        .then((user) async {
          if (user != null) {
            final merged = _currentUser != null
                ? _currentUser!.mergeWith(user)
                : user;
            _currentUser = merged;
            final rCode = merged.institution?.roleCode ?? merged.accountType;
            if (rCode.toUpperCase() != 'INSTITUTION_USER') {
              LocalStorage().saveData('roleCode', rCode);
              await SecureStorageService().write('roleCode', rCode);
            }
            LocalStorage().saveData('username', merged.username);
            LocalStorage().saveData('userId', merged.id);
            LocalStorage().saveData('last_user_id', merged.id);
            LocalStorage().saveData(
              'fullName',
              merged.fullName ?? merged.username,
            );
            await SecureStorageService().write(
              'cached_auth_user',
              jsonEncode(merged.toJson()),
            );
            notifyListeners();
          }
        })
        .catchError((networkErr) {
          debugPrint(
            "ℹ️ [AuthProvider] Background profile refresh non-fatal: $networkErr",
          );
        });
  }

  /// Change Password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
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

  /// Logout — wipes local session (unregistering FCM while token is still valid)
  /// then notifies backend logout.
  Future<void> logout() async {
    try {
      await SessionCleanupService.wipeAll();
      await _authRepo.logout();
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
