import 'profile_model.dart';

/// Dedicated data model for School / Institution Details
/// Matches the backend response from `GET /api/schools/[id]`.
class InstitutionProfileModel {
  final String id;
  final String? institutionCode;
  final String name;
  final String? institutionType;
  final String? ownerName;
  final String? officialEmail;
  final String? officialPhone;
  final String? address;
  final String? region;
  final String? district;
  final String? city;
  final String? ward;
  final String? registrationNumber;
  final String? panVatNumber;
  final String? iemisCode;
  final String? establishedYear;
  final String? logoUrl;
  final String? plan;
  final int? studentLimit;
  final int? staffLimit;
  final String? subscriptionStatus;
  final String? verificationStatus;
  final List<String> enabledFeatures;

  const InstitutionProfileModel({
    required this.id,
    this.institutionCode,
    required this.name,
    this.institutionType,
    this.ownerName,
    this.officialEmail,
    this.officialPhone,
    this.address,
    this.region,
    this.district,
    this.city,
    this.ward,
    this.registrationNumber,
    this.panVatNumber,
    this.iemisCode,
    this.establishedYear,
    this.logoUrl,
    this.plan,
    this.studentLimit,
    this.staffLimit,
    this.subscriptionStatus,
    this.verificationStatus,
    this.enabledFeatures = const [],
  });

  /// Formatted full address helper
  String get fullAddress {
    final parts = <String>[];
    if (address != null && address!.isNotEmpty) parts.add(address!);
    if (ward != null && ward!.isNotEmpty) parts.add('Ward $ward');
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (district != null && district!.isNotEmpty) parts.add(district!);
    if (region != null && region!.isNotEmpty) parts.add(region!);
    return parts.isEmpty ? 'N/A' : parts.join(', ');
  }

  /// Whether the institution is a College / Higher Ed
  bool get isCollege => institutionType?.toUpperCase() == 'COLLEGE';

  /// Whether the institution is a School (K-10)
  bool get isSchool => !isCollege;

  /// Factory constructor to parse JSON from `GET /api/schools/[id]`.
  factory InstitutionProfileModel.fromJson(Map<String, dynamic> json) {
    return InstitutionProfileModel(
      id: (json['id'] ?? json['institutionId'] ?? json['institution_id'] ?? '')
          .toString(),
      institutionCode:
          (json['institution_code'] ?? json['institutionCode'] ?? json['code'])
              ?.toString(),
      name:
          (json['name'] ??
                  json['institutionName'] ??
                  json['schoolName'] ??
                  'School Name')
              .toString(),
      institutionType:
          (json['institution_type'] ?? json['institutionType'] ?? json['type'])
              ?.toString(),
      ownerName: (json['owner_name'] ?? json['ownerName'] ?? json['principal'])
          ?.toString(),
      officialEmail:
          (json['official_email'] ?? json['officialEmail'] ?? json['email'])
              ?.toString(),
      officialPhone:
          (json['official_phone'] ?? json['officialPhone'] ?? json['phone'])
              ?.toString(),
      address:
          (json['address'] ?? json['streetAddress'] ?? json['street_address'])
              ?.toString(),
      region: (json['region'] ?? json['province'] ?? json['state'])?.toString(),
      district: json['district']?.toString(),
      city: (json['city'] ?? json['municipality'] ?? json['city_municipality'])
          ?.toString(),
      ward: (json['ward'] ?? json['ward_no'] ?? json['wardNo'])?.toString(),
      registrationNumber:
          (json['registration_number'] ??
                  json['registrationNumber'] ??
                  json['regNumber'])
              ?.toString(),
      panVatNumber:
          (json['pan_vat_number'] ?? json['panVatNumber'] ?? json['panNumber'])
              ?.toString(),
      iemisCode: (json['iemis_code'] ?? json['iemisCode'])?.toString(),
      establishedYear:
          (json['established_year'] ??
                  json['establishedYear'] ??
                  json['estYear'])
              ?.toString(),
      logoUrl: resolveNetworkUrl(
        json['logo_url'] ?? json['logoUrl'] ?? json['logo'],
      ),
      plan: json['plan']?.toString(),
      studentLimit: json['student_limit'] is int
          ? json['student_limit'] as int
          : int.tryParse(json['student_limit']?.toString() ?? ''),
      staffLimit: json['staff_limit'] is int
          ? json['staff_limit'] as int
          : int.tryParse(json['staff_limit']?.toString() ?? ''),
      subscriptionStatus:
          (json['subscription_status'] ??
                  json['subscriptionStatus'] ??
                  'ACTIVE')
              .toString(),
      verificationStatus:
          (json['verification_status'] ??
                  json['verificationStatus'] ??
                  'VERIFIED')
              .toString(),
      enabledFeatures: json['enabled_features'] is List
          ? (json['enabled_features'] as List).map((e) => e.toString()).toList()
          : (json['enabledFeatures'] is List
                ? (json['enabledFeatures'] as List)
                      .map((e) => e.toString())
                      .toList()
                : const []),
    );
  }

  /// Serialize to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'institution_code': institutionCode,
      'name': name,
      'institution_type': institutionType,
      'owner_name': ownerName,
      'official_email': officialEmail,
      'official_phone': officialPhone,
      'address': address,
      'region': region,
      'district': district,
      'city': city,
      'ward': ward,
      'registration_number': registrationNumber,
      'pan_vat_number': panVatNumber,
      'iemis_code': iemisCode,
      'established_year': establishedYear,
      'logo_url': logoUrl,
      'plan': plan,
      'student_limit': studentLimit,
      'staff_limit': staffLimit,
      'subscription_status': subscriptionStatus,
      'verification_status': verificationStatus,
      'enabled_features': enabledFeatures,
    };
  }

  /// CopyWith helper.
  InstitutionProfileModel copyWith({
    String? id,
    String? institutionCode,
    String? name,
    String? institutionType,
    String? ownerName,
    String? officialEmail,
    String? officialPhone,
    String? address,
    String? region,
    String? district,
    String? city,
    String? ward,
    String? registrationNumber,
    String? panVatNumber,
    String? iemisCode,
    String? establishedYear,
    String? logoUrl,
    String? plan,
    int? studentLimit,
    int? staffLimit,
    String? subscriptionStatus,
    String? verificationStatus,
    List<String>? enabledFeatures,
  }) {
    return InstitutionProfileModel(
      id: id ?? this.id,
      institutionCode: institutionCode ?? this.institutionCode,
      name: name ?? this.name,
      institutionType: institutionType ?? this.institutionType,
      ownerName: ownerName ?? this.ownerName,
      officialEmail: officialEmail ?? this.officialEmail,
      officialPhone: officialPhone ?? this.officialPhone,
      address: address ?? this.address,
      region: region ?? this.region,
      district: district ?? this.district,
      city: city ?? this.city,
      ward: ward ?? this.ward,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      panVatNumber: panVatNumber ?? this.panVatNumber,
      iemisCode: iemisCode ?? this.iemisCode,
      establishedYear: establishedYear ?? this.establishedYear,
      logoUrl: logoUrl ?? this.logoUrl,
      plan: plan ?? this.plan,
      studentLimit: studentLimit ?? this.studentLimit,
      staffLimit: staffLimit ?? this.staffLimit,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      enabledFeatures: enabledFeatures ?? this.enabledFeatures,
    );
  }
}
