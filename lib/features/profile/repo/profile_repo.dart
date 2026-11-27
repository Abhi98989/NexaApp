import '../model/profile_model.dart';
import '../model/student_profile_model.dart';

/// Abstract profile repository interface following SOLID principles.
abstract class ProfileRepo {
  /// Fetch the authenticated user's profile.
  Future<UserProfile> getUserProfile();

  /// Fetch student-specific profile details.
  Future<StudentProfileModel> getStudentProfile();

  /// Update the user's profile fields.
  Future<UserProfile> updateProfile({
    required String fullName,
    String? phone,
    String? avatarUrl,
  });
}
