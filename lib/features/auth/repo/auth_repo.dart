import '../model/user_model.dart';

abstract class AuthRepo {
  Future<UserModel> login({required String identifier, required String password});
  Future<UserModel?> fetchProfile();
  Future<bool> changePassword({required String currentPassword, required String newPassword});
  Future<String> forgotPassword(String identifier);
  Future<void> logout();
}
