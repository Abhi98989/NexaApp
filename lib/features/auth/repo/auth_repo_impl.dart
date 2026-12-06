import 'dart:async';
import 'dart:convert';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/network/t_http_helper.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../model/loginresponse_model.dart';
import '../model/user_model.dart';
import 'auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final THttpHelper _httpHelper;
  final SecureStorageService _storage;
  final LocalStorage _localStorage;

  AuthRepoImpl({
    THttpHelper? httpHelper,
    SecureStorageService? storage,
    LocalStorage? localStorage,
  }) : _httpHelper = httpHelper ?? THttpHelper(),
       _storage = storage ?? SecureStorageService(),
       _localStorage = localStorage ?? LocalStorage();

  @override
  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final cleanIdentifier = identifier.trim();

    // Clear previous user session cookies and cached roles
    await _storage.remove('saved_cookies');
    await _storage.remove('token');
    await _storage.remove('nexa_session');
    await _storage.remove('nexa_access_token');
    await _storage.remove('nexa_refresh_token');
    await _localStorage.removeData('roleCode');
    await _localStorage.removeData('institutionName');
    await _localStorage.removeData('institutionId');

    final response = await _httpHelper.post(
      ApiEndpoints.login,
      data: {'identifier': cleanIdentifier, 'password': password},
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is! Map<String, dynamic>) {
        throw Exception('Invalid login response from server');
      }

      // Extract & persist session token/cookie if provided in response body
      final innerData = resData['data'] is Map<String, dynamic>
          ? resData['data'] as Map<String, dynamic>
          : resData;
      final String? sessionToken =
          innerData['token']?.toString() ??
          innerData['refreshToken']?.toString() ??
          innerData['accessToken']?.toString() ??
          innerData['sessionToken']?.toString() ??
          innerData['jwt']?.toString() ??
          innerData['session']?.toString() ??
          innerData['nexa_session']?.toString() ??
          resData['token']?.toString() ??
          resData['refreshToken']?.toString() ??
          resData['accessToken']?.toString();
      final String? refreshToken =
          innerData['refreshToken']?.toString() ??
          innerData['token']?.toString() ??
          resData['refreshToken']?.toString() ??
          resData['token']?.toString();

      if (sessionToken != null && sessionToken.isNotEmpty) {
        await _storage.write('token', sessionToken);
        await _storage.write('nexa_access_token', sessionToken);
        await _storage.write('nexa_session', sessionToken);
      }
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _storage.write('nexa_refresh_token', refreshToken);
      }

      UserModel user;
      try {
        final loginResponse = LoginResponse.fromJson(resData);
        final resolvedAccountType = loginResponse.data.accountType.isNotEmpty
            ? loginResponse.data.accountType
            : loginResponse.data.institution.roleCode;
        if (resolvedAccountType.isEmpty) {
          throw Exception('Invalid login response from server');
        }
        final rawPerms =
            innerData['permissions'] ??
            (innerData['institution'] is Map
                ? (innerData['institution'] as Map)['permissions']
                : null);
        final parsedPerms = rawPerms is List
            ? rawPerms
                  .map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList()
            : const <String>[];

        user = UserModel(
          id: loginResponse.data.userId.isNotEmpty
              ? loginResponse.data.userId
              : '1',
          username: loginResponse.data.username.isNotEmpty
              ? loginResponse.data.username
              : cleanIdentifier,
          email: cleanIdentifier.contains('@') ? cleanIdentifier : null,
          accountType: resolvedAccountType,
          permissions: parsedPerms,
          institution: InstitutionModel(
            membershipId: loginResponse.data.institution.membershipId,
            institutionId: loginResponse.data.institution.institutionId,
            institutionName: loginResponse.data.institution.institutionName,
            roleCode: loginResponse.data.institution.roleCode,
            roleName: loginResponse.data.institution.roleName,
            permissions: parsedPerms,
          ),
        );
      } catch (_) {
        final hasAccountType =
            (innerData['accountType'] ??
                    innerData['account_type'] ??
                    innerData['role'])
                ?.toString()
                .trim()
                .isNotEmpty ??
            false;
        final instJson = innerData['institution'];
        final hasRoleCode =
            instJson is Map &&
            ((instJson['roleCode'] ?? instJson['role_code'])
                    ?.toString()
                    .trim()
                    .isNotEmpty ??
                false);
        if (!hasAccountType && !hasRoleCode) {
          throw Exception('Invalid login response from server');
        }
        user = UserModel.fromJson(innerData);
      }

      // Clear all cached rosters & offline queues when switching accounts (or missing last_user_id)
      final previousUserId = _localStorage
          .getDataSync('last_user_id')
          ?.toString();
      if (previousUserId == null ||
          previousUserId.isEmpty ||
          previousUserId != user.id) {
        try {
          await Future.wait([
            AppDatabase.instance.clearAssignments(),
            AppDatabase.instance.clearStudents(),
            AppDatabase.instance.clearAllPendingAttendanceSubmissions(),
            _localStorage.removeData('cached_teacher_offline_creations_queue'),
            _localStorage.removeData(
              'cached_student_offline_submissions_queue',
            ),
          ]);
        } catch (_) {}
      }
      await _localStorage.saveData('last_user_id', user.id);

      await _storage.write(SecureStorageService.userKey, user.username);
      final roleCode = user.institution?.roleCode ?? user.accountType;
      await _storage.write('roleCode', roleCode);
      await _localStorage.saveData('roleCode', roleCode);
      await _localStorage.saveData('accountType', user.accountType);
      if (user.institution?.institutionName != null) {
        await _localStorage.saveData(
          'institutionName',
          user.institution!.institutionName!,
        );
      }
      if (user.institution?.institutionId != null) {
        await _localStorage.saveData(
          'institutionId',
          user.institution!.institutionId!,
        );
      }
      try {
        await _storage.write('cached_auth_user', jsonEncode(user.toJson()));
      } catch (_) {}
      return user;
    } else {
      throw Exception(
        response.error ?? 'Login failed. Please check your credentials.',
      );
    }
  }

  @override
  Future<UserModel?> fetchProfile() async {
    final response = await _httpHelper.get(ApiEndpoints.profile);
    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic> &&
          resData['data'] is Map<String, dynamic>) {
        final data = resData['data'] as Map<String, dynamic>;
        var user = UserModel.fromJson(data);

        // Preserve stored roleCode / institution metadata when /auth/profile
        // omits role_code or returns generic INSTITUTION_USER.
        final storedRole =
            _storage.read('roleCode') ??
            await _storage.readAsync('roleCode') ??
            _localStorage.getDataSync('roleCode')?.toString();
        final cachedAuthStr =
            _storage.read('cached_auth_user') ??
            await _storage.readAsync('cached_auth_user');
        if (cachedAuthStr != null && cachedAuthStr.isNotEmpty) {
          try {
            final existing = UserModel.fromJson(
              jsonDecode(cachedAuthStr) as Map<String, dynamic>,
            );
            user = existing.mergeWith(user);
          } catch (_) {}
        } else if (storedRole != null &&
            storedRole.isNotEmpty &&
            storedRole.toUpperCase() != 'INSTITUTION_USER' &&
            (user.institution?.roleCode == null ||
                user.institution!.roleCode!.toUpperCase() ==
                    'INSTITUTION_USER')) {
          user = user.mergeWith(
            UserModel(
              id: user.id,
              username: user.username,
              accountType: user.accountType,
              institution: InstitutionModel(
                membershipId: user.institution?.membershipId,
                institutionId: user.institution?.institutionId,
                institutionName: user.institution?.institutionName,
                roleCode: storedRole,
                roleName: user.institution?.roleName,
                permissions: user.effectivePermissions,
              ),
            ),
          );
        }

        try {
          await _storage.write('cached_auth_user', jsonEncode(user.toJson()));
        } catch (_) {}
        return user;
      }
    }
    return null;
  }

  @override
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _httpHelper.post(
      ApiEndpoints.changePassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );

    if (response.isSuccess) {
      return true;
    } else {
      throw Exception(response.error ?? 'Password update failed.');
    }
  }

  @override
  Future<String> forgotPassword(String identifier) async {
    final response = await _httpHelper.post(
      ApiEndpoints.forgotPassword,
      data: {'identifier': identifier.trim()},
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      return resData is Map && resData.containsKey('message')
          ? resData['message']
          : 'Password reset instructions sent.';
    } else {
      throw Exception(response.error ?? 'Unable to process request.');
    }
  }

  @override
  Future<void> logout() async {
    try {
      final url = await _httpHelper.buildUrl(ApiEndpoints.logout);
      final headers = await _httpHelper.getHeaders(url: url);
      unawaited(
        _httpHelper
            .postWithHeaders(url, headers: headers)
            .timeout(const Duration(seconds: 5))
            .catchError((_) {}),
      );
    } catch (_) {}
  }
}
