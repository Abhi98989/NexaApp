import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../shared/enums/user_role.dart';
import '../model/profile_model.dart';
import '../model/student_profile_model.dart';
import '../repo/profile_repo.dart';
import '../repo/profile_repo_impl.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepo _profileRepo;
  UserProfile? _profile;
  StudentProfileModel? _studentProfile;
  bool _isLoading = false;
  bool _hasFetched = false;
  bool _isUpdating = false;
  String? _errorMessage;

  ProfileProvider({ProfileRepo? profileRepo})
    : _profileRepo = profileRepo ?? ProfileRepoImpl() {
    _hydrateFromCache();
  }

  void _hydrateFromCache() {
    try {
      final cachedStr = SecureStorageService().read('cached_user_profile');
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStr) as Map<String, dynamic>;
        _profile = UserProfile.fromJson(decoded);
        _hasFetched = true;
      }

      final cachedStudentStr = SecureStorageService().read(
        'cached_student_profile',
      );
      if (cachedStudentStr != null && cachedStudentStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStudentStr) as Map<String, dynamic>;
        _studentProfile = StudentProfileModel.fromJson(decoded);
      }
    } catch (_) {}
  }

  UserProfile? get profile => _profile;
  StudentProfileModel? get studentProfile => _studentProfile;
  bool get isLoading => _isLoading;
  bool get hasFetched => _hasFetched;
  bool get hasProfile => _profile != null;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;

  /// Typed role from UserRole enum.
  UserRole get role => _profile?.role ?? UserRole.student;

  /// Fetch the logged-in user's real profile from the API with SWR support.
  Future<void> fetchProfile({bool silent = false}) async {
    final hasExistingData = _profile != null;
    if (!silent || !hasExistingData) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final fetched = await _profileRepo.getUserProfile();
      _profile = fetched;
      try {
        await SecureStorageService().write(
          'cached_user_profile',
          jsonEncode(fetched.toJson()),
        );
      } catch (_) {}

      if (_profile?.role == UserRole.student ||
          _profile?.accountType == 'STUDENT') {
        try {
          _studentProfile = await _profileRepo.getStudentProfile();
          if (_studentProfile != null) {
            await SecureStorageService().write(
              'cached_student_profile',
              jsonEncode(_studentProfile!.toJson()),
            );
          }
        } catch (_) {}
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _hasFetched = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch only student profile
  Future<void> fetchStudentProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _studentProfile = await _profileRepo.getStudentProfile();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update profile via API and refresh local state.
  Future<bool> updateProfile({
    required String fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _profileRepo.updateProfile(
        fullName: fullName,
        phone: phone,
        avatarUrl: avatarUrl,
      );
      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isUpdating = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear profile state on logout.
  void clear() {
    _profile = null;
    _studentProfile = null;
    _errorMessage = null;
    _isLoading = false;
    _hasFetched = false;
    _isUpdating = false;
    SecureStorageService().remove('cached_user_profile');
    SecureStorageService().remove('cached_student_profile');
    notifyListeners();
  }
}
