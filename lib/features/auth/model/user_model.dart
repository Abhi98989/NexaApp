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

  UserRole get role =>
      UserRole.fromString(institution?.roleCode ?? accountType);

  List<String> get effectivePermissions =>
      permissions.isNotEmpty ? permissions : (institution?.permissions ?? const []);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final parsedPerms = rawPerms is List
        ? rawPerms.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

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
      institution:
          json['institution'] != null &&
              json['institution'] is Map<String, dynamic>
          ? InstitutionModel.fromJson(
              json['institution'] as Map<String, dynamic>,
            )
          : null,
      permissions: parsedPerms,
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
