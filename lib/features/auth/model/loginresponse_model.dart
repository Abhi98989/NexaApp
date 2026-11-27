import 'dart:convert';

LoginResponse loginResponseFromJson(String str) => LoginResponse.fromJson(json.decode(str));

String loginResponseToJson(LoginResponse data) => json.encode(data.toJson());

class LoginResponse {
  final bool success;
  final Data data;

  LoginResponse({
    required this.success,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final isSuccess = json["success"] == true ||
        json["status"] == "success" ||
        json["status"] == 200 ||
        json["statusCode"] == 200 ||
        json["data"] != null;

    Map<String, dynamic> rawData = {};
    if (json["data"] is Map<String, dynamic>) {
      final inner = json["data"] as Map<String, dynamic>;
      if (inner["user"] is Map<String, dynamic>) {
        rawData = Map<String, dynamic>.from(inner["user"] as Map<String, dynamic>);
        if (inner.containsKey("token")) rawData["token"] = inner["token"];
        if (inner.containsKey("accessToken")) rawData["accessToken"] = inner["accessToken"];
      } else {
        rawData = inner;
      }
    } else if (json["user"] is Map<String, dynamic>) {
      rawData = Map<String, dynamic>.from(json["user"] as Map<String, dynamic>);
      if (json.containsKey("token")) rawData["token"] = json["token"];
    } else {
      rawData = json;
    }

    return LoginResponse(
      success: isSuccess,
      data: Data.fromJson(rawData),
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data.toJson(),
      };
}

class Data {
  final String userId;
  final String username;
  final String accountType;
  final Institution institution;

  Data({
    required this.userId,
    required this.username,
    required this.accountType,
    required this.institution,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    final rawRole = (json["accountType"] ?? json["account_type"] ?? json["role"] ?? json["roleCode"] ?? "SCHOOL_ADMIN").toString().toUpperCase();

    return Data(
      userId: (json["userId"] ?? json["user_id"] ?? json["id"] ?? json["_id"] ?? "").toString(),
      username: (json["username"] ?? json["email"] ?? json["identifier"] ?? "").toString(),
      accountType: rawRole,
      institution: Institution.fromJson(
        json["institution"] is Map<String, dynamic>
            ? json["institution"] as Map<String, dynamic>
            : (json["school"] is Map<String, dynamic> ? json["school"] as Map<String, dynamic> : json),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "username": username,
        "accountType": accountType,
        "institution": institution.toJson(),
      };
}

class Institution {
  final String membershipId;
  final String institutionId;
  final String institutionName;
  final String roleCode;
  final String roleName;

  Institution({
    required this.membershipId,
    required this.institutionId,
    required this.institutionName,
    required this.roleCode,
    required this.roleName,
  });

  factory Institution.fromJson(Map<String, dynamic> json) {
    final role = (json["roleCode"] ?? json["role_code"] ?? json["role"] ?? json["accountType"] ?? "SCHOOL_ADMIN").toString().toUpperCase();
    final roleDisplay = role.contains("ADMIN")
        ? "School Admin"
        : (role.contains("TEACHER") ? "Teacher" : "Student");

    return Institution(
      membershipId: (json["membershipId"] ?? json["membership_id"] ?? json["id"] ?? "").toString(),
      institutionId: (json["institutionId"] ?? json["institution_id"] ?? json["schoolId"] ?? json["school_id"] ?? "").toString(),
      institutionName: (json["institutionName"] ?? json["institution_name"] ?? json["schoolName"] ?? json["name"] ?? "School").toString(),
      roleCode: role,
      roleName: (json["roleName"] ?? json["role_name"] ?? roleDisplay).toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        "membershipId": membershipId,
        "institutionId": institutionId,
        "institutionName": institutionName,
        "roleCode": roleCode,
        "roleName": roleName,
      };
}
