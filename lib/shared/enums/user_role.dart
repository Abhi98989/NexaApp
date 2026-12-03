import 'package:material_ui/material_ui.dart';

enum UserRole {
  superAdmin('NexaEdu Official', Icons.verified_rounded),
  schoolAdmin('School Admin', Icons.school_outlined),
  teacher('Teacher', Icons.badge_outlined),
  librarian('Librarian', Icons.local_library_outlined),
  accountant('Accountant', Icons.receipt_long_outlined),
  parent('Parent', Icons.family_restroom_outlined),
  student('Student', Icons.person_outline);

  const UserRole(this.label, this.icon);
  final String label;
  final IconData icon;

  bool get isStaffOrAdmin =>
      this != UserRole.student && this != UserRole.parent;

  static UserRole fromString(dynamic raw) {
    if (raw == null) return UserRole.student;
    if (raw is UserRole) return raw;
    final str = raw.toString().toUpperCase().trim();
    if (str.contains('LIBRARIAN') || str.contains('LIBRARY')) {
      return UserRole.librarian;
    }
    if (str.contains('TEACHER') ||
        str.contains('FACULTY') ||
        str.contains('EDUCATOR') ||
        str.contains('INSTRUCTOR') ||
        str.contains('COORDINATOR')) {
      return UserRole.teacher;
    }
    if (str.contains('SUPER_ADMIN') ||
        str.contains('SUPERADMIN') ||
        str == 'PLATFORM_USER') {
      return UserRole.superAdmin;
    }
    if (str.contains('ADMIN') ||
        str.contains('PRINCIPAL') ||
        str.contains('SCHOOL_ADMIN')) {
      return UserRole.schoolAdmin;
    }
    if (str.contains('ACCOUNTANT') ||
        str.contains('RECEPTIONIST') ||
        str.contains('STAFF') ||
        str.contains('FINANCE')) {
      return UserRole.accountant;
    }
    if (str.contains('PARENT') || str.contains('GUARDIAN')) {
      return UserRole.parent;
    }
    if (str.contains('STUDENT') || str.contains('PUPIL')) {
      return UserRole.student;
    }
    if (str == 'INSTITUTION_USER') return UserRole.teacher;
    return UserRole.student;
  }
}
