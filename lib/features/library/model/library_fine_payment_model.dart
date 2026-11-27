class LibraryFinePaymentModel {
  final String id;
  final String transactionId;
  final String membershipId;
  final String receiptNumber;
  final double amountPaid;
  final String paymentMethod; // 'CASH' | 'ONLINE' | 'QR' | 'CARD'
  final String? collectedBy;
  final String? collectedByName;
  final String? remarks;
  final String createdAt;
  final String? bookTitle;
  final String? memberName;
  final String? admissionNumber;
  final String? rollNumber;
  final String? className;
  final String? sectionName;

  const LibraryFinePaymentModel({
    required this.id,
    required this.transactionId,
    required this.membershipId,
    required this.receiptNumber,
    required this.amountPaid,
    this.paymentMethod = 'CASH',
    this.collectedBy,
    this.collectedByName,
    this.remarks,
    required this.createdAt,
    this.bookTitle,
    this.memberName,
    this.admissionNumber,
    this.rollNumber,
    this.className,
    this.sectionName,
  });

  factory LibraryFinePaymentModel.fromJson(Map<String, dynamic> json) {
    return LibraryFinePaymentModel(
      id: json['id']?.toString() ?? '',
      transactionId: json['transaction_id']?.toString() ?? '',
      membershipId: json['membership_id']?.toString() ?? '',
      receiptNumber: json['receipt_number']?.toString() ?? '',
      amountPaid: double.tryParse(json['amount_paid']?.toString() ?? '0') ?? 0.0,
      paymentMethod: json['payment_method']?.toString() ?? 'CASH',
      collectedBy: json['collected_by']?.toString(),
      collectedByName: json['collected_by_name']?.toString(),
      remarks: json['remarks']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      bookTitle: json['book_title']?.toString(),
      memberName: json['member_name']?.toString(),
      admissionNumber: json['admission_number']?.toString(),
      rollNumber: json['roll_number']?.toString(),
      className: json['class_name']?.toString(),
      sectionName: json['section_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'membership_id': membershipId,
      'receipt_number': receiptNumber,
      'amount_paid': amountPaid,
      'payment_method': paymentMethod,
      'collected_by': collectedBy,
      'collected_by_name': collectedByName,
      'remarks': remarks,
      'created_at': createdAt,
      'book_title': bookTitle,
      'member_name': memberName,
      'admission_number': admissionNumber,
      'roll_number': rollNumber,
      'class_name': className,
      'section_name': sectionName,
    };
  }
}
