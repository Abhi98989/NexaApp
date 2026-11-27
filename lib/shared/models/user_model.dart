import '../enums/user_role.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.schoolId,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String schoolId;
  final bool isActive;
}
