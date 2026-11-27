import '../model/profile_model.dart';
import '../model/student_profile_model.dart';
import '../service/profile_service.dart';
import 'profile_repo.dart';

class ProfileRepoImpl implements ProfileRepo {
  final ProfileService _profileService;

  ProfileRepoImpl({ProfileService? profileService})
      : _profileService = profileService ?? ProfileService();

  @override
  Future<UserProfile> getUserProfile() async {
    return _profileService.getUserProfile();
  }

  @override
  Future<StudentProfileModel> getStudentProfile() async {
    return _profileService.getStudentProfile();
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    return _profileService.updateProfile(
      fullName: fullName,
      phone: phone,
      avatarUrl: avatarUrl,
    );
  }
}
