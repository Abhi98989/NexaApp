import '../../../../shared/enums/user_role.dart';

class InstitutionModel {
  final String? membershipId;
  final String? institutionId;
  final String? institutionName;
  final String? roleCode;
  final String? roleName;
  final List<String> permissions;

  InstitutionModel({
    this.membershipId,
    this.institutionId,
    this.institutionName,
    this.roleCode,
    this.roleName,
    this.permissions = const [],
  });

  factory InstitutionModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final parsedPerms = rawPerms is List
        ? rawPerms.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    return InstitutionModel(
      membershipId:
          json['membershipId']?.toString() ?? json['membership_id']?.toString(),
      institutionId:
          json['institutionId']?.toString() ??
          json['institution_id']?.toString(),
      institutionName:
          json['institutionName']?.toString() ??
          json['institution_name']?.toString(),
      roleCode: json['roleCode']?.toString() ?? json['role_code']?.toString(),
      roleName: json['roleName']?.toString() ?? json['role_name']?.toString(),
      permissions: parsedPerms,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'membershipId': membershipId,
      'institutionId': institutionId,
      'institutionName': institutionName,
      'roleCode': roleCode,
      'roleName': roleName,
      'permissions': permissions,
    };
  }
}

class UserModel {
  final String id;
  final String username;
  final String? email;
  final String? fullName;
  final String accountType; // STUDENT, SCHOOL_ADMIN, TEACHER, etc.
  final String? phone;
  final String? avatarUrl;
  final String? status;
  final InstitutionModel? institution;
  final List<String> permissions;

  UserModel({
    required this.id,
    required this.username,
    this.email,
    this.fullName,
    required this.accountType,
    this.phone,
    this.avatarUrl,
    this.status,
    this.institution,
    this.permissions = const [],
  });

  UserRole get role => UserRole.fromApi(
    roleCode: institution?.roleCode,
    roleName: institution?.roleName,
    accountType: accountType,
  );

  List<String> get effectivePermissions => permissions.isNotEmpty
      ? permissions
      : (institution?.permissions ?? const []);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final parsedPerms = rawPerms is List
        ? rawPerms.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    InstitutionModel? institution;
    if (json['institution'] is Map<String, dynamic>) {
      institution = InstitutionModel.fromJson(
        json['institution'] as Map<String, dynamic>,
      );
    } else if (json['institution'] is Map) {
      institution = InstitutionModel.fromJson(
        Map<String, dynamic>.from(json['institution'] as Map),
      );
    } else {
      final hasFlatInstitution =
          json['institution_id'] != null ||
          json['institutionId'] != null ||
          json['role_code'] != null ||
          json['roleCode'] != null ||
          json['institution_name'] != null ||
          json['institutionName'] != null;
      if (hasFlatInstitution) {
        institution = InstitutionModel.fromJson(json);
      }
    }

    return UserModel(
      id: (json['id'] ?? json['userId'] ?? json['user_id'] ?? '').toString(),
      username: (json['username'] ?? json['email'] ?? '').toString(),
      email: json['email']?.toString(),
      fullName: (json['full_name'] ?? json['fullName'])?.toString(),
      accountType:
          (json['accountType'] ??
                  json['account_type'] ??
                  json['role'] ??
                  'STUDENT')
              .toString(),
      phone: json['phone']?.toString(),
      avatarUrl: (json['avatar_url'] ?? json['avatarUrl'])?.toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      institution: institution,
      permissions: parsedPerms,
    );
  }

  /// Merges fresh profile fields onto an existing session user without
  /// clobbering a specific `institution.roleCode` (e.g. SCHOOL_ADMIN) with a
  /// missing or generic `INSTITUTION_USER` value.
  UserModel mergeWith(UserModel fresh) {
    bool isSpecificRole(String? code) {
      final c = (code ?? '').toUpperCase().trim();
      return c.isNotEmpty && c != 'INSTITUTION_USER';
    }

    final mergedRoleCode = isSpecificRole(fresh.institution?.roleCode)
        ? fresh.institution!.roleCode
        : (isSpecificRole(institution?.roleCode)
              ? institution!.roleCode
              : fresh.institution?.roleCode);

    final mergedInstitution = (institution != null || fresh.institution != null)
        ? InstitutionModel(
            membershipId:
                fresh.institution?.membershipId ?? institution?.membershipId,
            institutionId:
                fresh.institution?.institutionId ?? institution?.institutionId,
            institutionName:
                fresh.institution?.institutionName ??
                institution?.institutionName,
            roleCode: mergedRoleCode,
            roleName:
                (isSpecificRole(fresh.institution?.roleCode)
                    ? fresh.institution?.roleName
                    : null) ??
                institution?.roleName ??
                fresh.institution?.roleName,
            permissions: fresh.institution?.permissions.isNotEmpty == true
                ? fresh.institution!.permissions
                : (institution?.permissions ?? const []),
          )
        : null;

    return UserModel(
      id: fresh.id.isNotEmpty ? fresh.id : id,
      username: fresh.username.isNotEmpty ? fresh.username : username,
      email: (fresh.email?.isNotEmpty == true) ? fresh.email : email,
      fullName: (fresh.fullName?.isNotEmpty == true)
          ? fresh.fullName
          : fullName,
      accountType: fresh.accountType.isNotEmpty
          ? fresh.accountType
          : accountType,
      phone: (fresh.phone?.isNotEmpty == true) ? fresh.phone : phone,
      avatarUrl: (fresh.avatarUrl?.isNotEmpty == true)
          ? fresh.avatarUrl
          : avatarUrl,
      status: fresh.status ?? status,
      institution: mergedInstitution,
      permissions: fresh.effectivePermissions.isNotEmpty
          ? fresh.effectivePermissions
          : effectivePermissions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'full_name': fullName,
      'accountType': accountType,
      'phone': phone,
      'avatar_url': avatarUrl,
      'status': status,
      'institution': institution?.toJson(),
      'permissions': effectivePermissions,
    };
  }
}
