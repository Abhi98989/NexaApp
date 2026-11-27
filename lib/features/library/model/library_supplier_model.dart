class LibrarySupplierModel {
  final String id;
  final String institutionId;
  final String name;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? address;
  final String? panNumber;
  final String paymentTerms;
  final String status;
  final String? remarks;
  final int totalOrders;
  final double totalSpend;
  final double unpaidSpend;
  final String? createdAt;

  const LibrarySupplierModel({
    required this.id,
    this.institutionId = '',
    required this.name,
    this.contactPerson,
    this.phone,
    this.email,
    this.address,
    this.panNumber,
    this.paymentTerms = 'Net 30',
    this.status = 'ACTIVE',
    this.remarks,
    this.totalOrders = 0,
    this.totalSpend = 0.0,
    this.unpaidSpend = 0.0,
    this.createdAt,
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory LibrarySupplierModel.fromJson(Map<String, dynamic> json) {
    return LibrarySupplierModel(
      id: json['id'] as String? ?? '',
      institutionId: json['institution_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      contactPerson: json['contact_person'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      panNumber: json['pan_number'] as String?,
      paymentTerms: json['payment_terms'] as String? ?? 'Net 30',
      status: json['status'] as String? ?? 'ACTIVE',
      remarks: json['remarks'] as String?,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      totalSpend: (json['total_spend'] as num?)?.toDouble() ?? 0.0,
      unpaidSpend: (json['unpaid_spend'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
      'address': address,
      'pan_number': panNumber,
      'payment_terms': paymentTerms,
      'status': status,
      'remarks': remarks,
    };
  }
}
