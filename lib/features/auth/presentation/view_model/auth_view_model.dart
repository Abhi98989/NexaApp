import '../../../../shared/enums/user_role.dart';

class AuthViewModel {
  UserRole selectedRole = UserRole.schoolAdmin;
  bool isLoading = false;
}
