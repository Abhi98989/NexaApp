class SchoolModel {
  const SchoolModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    required this.academicYear,
    required this.plan,
    required this.principal,
    this.logoUrl,
    this.website,
    this.panVatNumber,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String academicYear;
  final String plan;
  final String principal;
  final String? logoUrl;
  final String? website;
  final String? panVatNumber;
  final bool isActive;
}
