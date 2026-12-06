import 'package:material_ui/material_ui.dart';

/// Dynamic, API-driven user role backed by backend `roles.code` and `roles.name`.
///
/// New roles added in the database (e.g. `HOSTEL_WARDEN`, `EXAM_CONTROLLER`,
/// `TRANSPORT_MANAGER`) work automatically without editing this file or
/// recompiling the app — their display label comes from the backend profile API
/// and their access rights come from backend `permissions[]`.
@immutable
class UserRole {
  const UserRole({
    required this.code,
    required this.label,
    required this.icon,
    bool? isStaffOrAdmin,
  }) : _isStaffOrAdminOverride = isStaffOrAdmin;

  /// Canonical uppercase role code from backend `roles.code` (e.g. `TEACHER`, `HOSTEL_WARDEN`).
  final String code;

  /// Human-readable role label from backend `roles.name` (or humanized from [code]).
  final String label;

  /// Icon matched by role category with a safe default for future custom roles.
  final IconData icon;

  final bool? _isStaffOrAdminOverride;

  // Well-known role presets preserved as `const` for ergonomic matching & routing.
  static const UserRole superAdmin = UserRole(
    code: 'SUPER_ADMIN',
    label: 'NexaEdu Official',
    icon: Icons.verified_rounded,
    isStaffOrAdmin: true,
  );
  static const UserRole schoolAdmin = UserRole(
    code: 'SCHOOL_ADMIN',
    label: 'School Admin',
    icon: Icons.school_outlined,
    isStaffOrAdmin: true,
  );
  static const UserRole teacher = UserRole(
    code: 'TEACHER',
    label: 'Teacher',
    icon: Icons.badge_outlined,
    isStaffOrAdmin: true,
  );
  static const UserRole librarian = UserRole(
    code: 'LIBRARIAN',
    label: 'Librarian',
    icon: Icons.local_library_outlined,
    isStaffOrAdmin: true,
  );
  static const UserRole accountant = UserRole(
    code: 'ACCOUNTANT',
    label: 'Accountant',
    icon: Icons.receipt_long_outlined,
    isStaffOrAdmin: true,
  );
  static const UserRole parent = UserRole(
    code: 'PARENT',
    label: 'Parent',
    icon: Icons.family_restroom_outlined,
    isStaffOrAdmin: false,
  );
  static const UserRole student = UserRole(
    code: 'STUDENT',
    label: 'Student',
    icon: Icons.person_outline,
    isStaffOrAdmin: false,
  );

  /// Built-in known role presets.
  static const List<UserRole> knownValues = [
    superAdmin,
    schoolAdmin,
    teacher,
    librarian,
    accountant,
    parent,
    student,
  ];

  bool get isStudent => code == 'STUDENT';
  bool get isParent => code == 'PARENT';
  bool get isPlatformAdmin => code == 'SUPER_ADMIN' || code == 'PLATFORM_USER';
  bool get isAdmin =>
      isPlatformAdmin ||
      code == 'SCHOOL_ADMIN' ||
      code == 'ADMIN' ||
      code == 'PRINCIPAL' ||
      code == 'VICE_PRINCIPAL';

  /// True for any staff/admin role — including future custom DB roles.
  bool get isStaffOrAdmin =>
      _isStaffOrAdminOverride ?? (!isStudent && !isParent);

  /// Alias matching enum `.name` if any caller reads it.
  String get name => code;

  static String _humanizeCode(String rawCode) {
    final parts = rawCode
        .trim()
        .split(RegExp(r'[_\-\s]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .toList();
    return parts.isEmpty ? 'User' : parts.join(' ');
  }

  static String _resolveLabel(String code, String? displayName, String fallback) {
    final trimmed = displayName?.trim() ?? '';
    final upper = trimmed.toUpperCase();
    if (trimmed.isNotEmpty &&
        upper != 'INSTITUTION_USER' &&
        upper != 'PLATFORM_USER' &&
        upper != 'USER') {
      return trimmed;
    }
    return fallback;
  }

  static IconData _iconForCode(String str) {
    if (str.contains('SUPER_ADMIN') ||
        str.contains('SUPERADMIN') ||
        str == 'PLATFORM_USER') {
      return Icons.verified_rounded;
    }
    if (str.contains('ADMIN') || str.contains('PRINCIPAL')) {
      return Icons.school_outlined;
    }
    if (str.contains('LIBRARIAN') || str.contains('LIBRARY')) {
      return Icons.local_library_outlined;
    }
    if (str.contains('ACCOUNTANT') || str.contains('FINANCE')) {
      return Icons.receipt_long_outlined;
    }
    if (str.contains('PARENT') || str.contains('GUARDIAN')) {
      return Icons.family_restroom_outlined;
    }
    if (str.contains('STUDENT') || str.contains('PUPIL')) {
      return Icons.person_outline;
    }
    return Icons.badge_outlined;
  }

  /// Primary factory: builds a dynamic [UserRole] directly from backend login/profile fields.
  factory UserRole.fromApi({
    String? roleCode,
    String? roleName,
    String? accountType,
  }) {
    final effectiveRaw =
        (roleCode != null && roleCode.trim().isNotEmpty)
            ? roleCode
            : accountType;
    return UserRole.fromString(
      effectiveRaw,
      displayName: roleName,
      accountType: accountType,
    );
  }

  /// Resolves a [UserRole] from any backend role string while preserving
  /// unknown/future role codes dynamically instead of demoting them to [student].
  static UserRole fromString(
    dynamic raw, {
    String? displayName,
    String? accountType,
  }) {
    if (raw is UserRole) return raw;
    final str = (raw ?? '').toString().toUpperCase().trim();
    final acct = (accountType ?? '').toUpperCase().trim();

    if (str.isEmpty) {
      if (acct == 'PLATFORM_USER') return superAdmin;
      if (acct == 'INSTITUTION_USER') {
        return UserRole(
          code: 'STAFF',
          label: _resolveLabel('STAFF', displayName, 'Staff'),
          icon: Icons.badge_outlined,
          isStaffOrAdmin: true,
        );
      }
      return student;
    }

    if (str.contains('SUPER_ADMIN') ||
        str.contains('SUPERADMIN') ||
        str == 'PLATFORM_USER') {
      return UserRole(
        code: 'SUPER_ADMIN',
        label: _resolveLabel('SUPER_ADMIN', displayName, superAdmin.label),
        icon: superAdmin.icon,
        isStaffOrAdmin: true,
      );
    }
    if (str.contains('LIBRARIAN') || str.contains('LIBRARY')) {
      return UserRole(
        code: 'LIBRARIAN',
        label: _resolveLabel('LIBRARIAN', displayName, librarian.label),
        icon: librarian.icon,
        isStaffOrAdmin: true,
      );
    }
    if (str.contains('ADMIN') ||
        str.contains('SCHOOL_ADMIN') ||
        str.contains('PRINCIPAL')) {
      return UserRole(
        code: 'SCHOOL_ADMIN',
        label: _resolveLabel(str, displayName, _humanizeCode(str)),
        icon: schoolAdmin.icon,
        isStaffOrAdmin: true,
      );
    }
    if (str.contains('TEACHER') ||
        str.contains('FACULTY') ||
        str.contains('EDUCATOR') ||
        str.contains('INSTRUCTOR') ||
        str.contains('COORDINATOR')) {
      return UserRole(
        code: 'TEACHER',
        label: _resolveLabel(str, displayName, _humanizeCode(str)),
        icon: teacher.icon,
        isStaffOrAdmin: true,
      );
    }
    if (str.contains('ACCOUNTANT') ||
        str.contains('FINANCE')) {
      return UserRole(
        code: 'ACCOUNTANT',
        label: _resolveLabel('ACCOUNTANT', displayName, accountant.label),
        icon: accountant.icon,
        isStaffOrAdmin: true,
      );
    }
    if (str.contains('PARENT') || str.contains('GUARDIAN')) {
      return UserRole(
        code: 'PARENT',
        label: _resolveLabel('PARENT', displayName, parent.label),
        icon: parent.icon,
        isStaffOrAdmin: false,
      );
    }
    if (str.contains('STUDENT') || str.contains('PUPIL')) {
      return UserRole(
        code: 'STUDENT',
        label: _resolveLabel('STUDENT', displayName, student.label),
        icon: student.icon,
        isStaffOrAdmin: false,
      );
    }
    if (str == 'INSTITUTION_USER') {
      return UserRole(
        code: 'TEACHER',
        label: _resolveLabel('TEACHER', displayName, 'Staff'),
        icon: Icons.badge_outlined,
        isStaffOrAdmin: true,
      );
    }

    // Dynamic future role from backend `roles` table (e.g. HOSTEL_WARDEN, EXAM_CONTROLLER)
    final isStudentAccount = acct == 'STUDENT' || acct == 'PARENT';
    return UserRole(
      code: str,
      label: _resolveLabel(str, displayName, _humanizeCode(str)),
      icon: _iconForCode(str),
      isStaffOrAdmin: !isStudentAccount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is UserRole && other.code == code);

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'UserRole($code: $label)';
}
