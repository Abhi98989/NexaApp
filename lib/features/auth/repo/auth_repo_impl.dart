import '../../../../core/constants/api_endpoints.dart';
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
    await _localStorage.saveData('saved_cookies', '');
    await _localStorage.saveData('token', '');
    await _localStorage.saveData('nexa_session', '');
    await _localStorage.saveData('nexa_access_token', '');
    await _localStorage.saveData('nexa_refresh_token', '');
    await _localStorage.saveData('roleCode', '');
    await _localStorage.saveData('institutionName', '');
    await _localStorage.saveData('institutionId', '');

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
      final String? token =
          innerData['token']?.toString() ??
          innerData['accessToken']?.toString() ??
          innerData['jwt']?.toString() ??
          innerData['session']?.toString() ??
          innerData['nexa_session']?.toString() ??
          resData['token']?.toString() ??
          resData['accessToken']?.toString();

      if (token != null && token.isNotEmpty) {
        await _storage.write('token', token);
        await _storage.write('nexa_session', token);
        await _localStorage.saveData('token', token);
        await _localStorage.saveData('nexa_session', token);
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
        user = UserModel(
          id: loginResponse.data.userId.isNotEmpty
              ? loginResponse.data.userId
              : '1',
          username: loginResponse.data.username.isNotEmpty
              ? loginResponse.data.username
              : cleanIdentifier,
          email: cleanIdentifier.contains('@') ? cleanIdentifier : null,
          accountType: resolvedAccountType,
          institution: InstitutionModel(
            membershipId: loginResponse.data.institution.membershipId,
            institutionId: loginResponse.data.institution.institutionId,
            institutionName: loginResponse.data.institution.institutionName,
            roleCode: loginResponse.data.institution.roleCode,
            roleName: loginResponse.data.institution.roleName,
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

      await _storage.write(SecureStorageService.userKey, user.username);
      final roleCode = user.institution?.roleCode ?? user.accountType;
      await _storage.write('roleCode', roleCode);
      await _localStorage.saveData('roleCode', roleCode);
      await _localStorage.saveData('accountType', user.accountType);
      if (user.institution?.institutionName != null) {
        await _localStorage.saveData('institutionName', user.institution!.institutionName!);
      }
      if (user.institution?.institutionId != null) {
        await _localStorage.saveData('institutionId', user.institution!.institutionId!);
      }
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
      if (resData is Map<String, dynamic> && resData['data'] != null) {
        final data = resData['data'] as Map<String, dynamic>;
        final storedRoleCode = await _localStorage.getData('roleCode');
        final user = UserModel.fromJson(data);
        if (storedRoleCode != null && storedRoleCode.isNotEmpty) {
          return UserModel(
            id: user.id,
            username: user.username,
            email: user.email,
            fullName: user.fullName,
            accountType: storedRoleCode,
            phone: user.phone,
            avatarUrl: user.avatarUrl,
            status: user.status,
            institution: InstitutionModel(
              membershipId: user.institution?.membershipId,
              institutionId: user.institution?.institutionId,
              institutionName: user.institution?.institutionName,
              roleCode: storedRoleCode,
              roleName: storedRoleCode == 'TEACHER'
                  ? 'Teacher'
                  : (storedRoleCode.contains('ADMIN')
                        ? 'School Admin'
                        : 'Student'),
            ),
          );
        }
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
      await _httpHelper
          .post(ApiEndpoints.logout)
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
    await _storage.clearAll();
    await _localStorage.saveData('token', '');
    await _localStorage.saveData('nexa_session', '');
    await _localStorage.saveData('nexa_access_token', '');
    await _localStorage.saveData('nexa_refresh_token', '');
    await _localStorage.saveData('saved_cookies', '');
    await _localStorage.saveData('roleCode', '');
    await _localStorage.saveData('accountType', '');
    await _localStorage.saveData('institutionName', '');
    await _localStorage.saveData('institutionId', '');
    await _localStorage.removeData('cached_user_profile');
    await _localStorage.removeData('cached_student_profile');
  }
}
