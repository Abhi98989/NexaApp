class LibraryBookCopyModel {
  final String id;
  final String bookId;
  final int copyNumber;
  final String accessionNumber;
  final String barcode;
  final double price;
  final String condition;
  final String status;
  final String? rackNumber;
  final String? shelfLocation;
  final String? supplierName;
  final String? remarks;
  final String? activeTransactionId;
  final String? issueDate;
  final String? dueDate;
  final String? loanStatus;
  final String? borrowerUserId;
  final String? borrowerName;
  final String? borrowerRoleCode;
  final String? admissionNumber;
  final String? rollNumber;
  final String? className;
  final String? sectionName;
  final String? employeeCode;
  final String? department;

  const LibraryBookCopyModel({
    required this.id,
    required this.bookId,
    required this.copyNumber,
    required this.accessionNumber,
    required this.barcode,
    this.price = 0.0,
    this.condition = 'GOOD',
    this.status = 'AVAILABLE',
    this.rackNumber,
    this.shelfLocation,
    this.supplierName,
    this.remarks,
    this.activeTransactionId,
    this.issueDate,
    this.dueDate,
    this.loanStatus,
    this.borrowerUserId,
    this.borrowerName,
    this.borrowerRoleCode,
    this.admissionNumber,
    this.rollNumber,
    this.className,
    this.sectionName,
    this.employeeCode,
    this.department,
  });

  bool get isAvailable => status == 'AVAILABLE';
  bool get isIssued => status == 'ISSUED';
  bool get isDamaged => condition == 'DAMAGED' || status == 'DAMAGED';
  bool get isLost => condition == 'LOST' || status == 'LOST';

  String get borrowerSubtitle {
    if (borrowerName == null || borrowerName!.isEmpty) return '';
    final parts = <String>[];
    if (className != null && className!.isNotEmpty) {
      parts.add('$className ${sectionName ?? ''}'.trim());
    }
    if (rollNumber != null && rollNumber!.isNotEmpty) {
      parts.add('Roll: $rollNumber');
    }
    if (admissionNumber != null && admissionNumber!.isNotEmpty) {
      parts.add('Adm: $admissionNumber');
    }
    if (employeeCode != null && employeeCode!.isNotEmpty) {
      parts.add('Emp: $employeeCode');
    }
    return parts.isNotEmpty ? parts.join(' · ') : (borrowerRoleCode ?? '');
  }

  factory LibraryBookCopyModel.fromJson(Map<String, dynamic> json) {
    return LibraryBookCopyModel(
      id: json['id']?.toString() ?? '',
      bookId: json['book_id']?.toString() ?? '',
      copyNumber: int.tryParse(json['copy_number']?.toString() ?? '1') ?? 1,
      accessionNumber: json['accession_number']?.toString() ?? '',
      barcode: json['barcode']?.toString() ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      condition: json['condition']?.toString() ?? 'GOOD',
      status: json['status']?.toString() ?? 'AVAILABLE',
      rackNumber: json['rack_number']?.toString(),
      shelfLocation: json['shelf_location']?.toString(),
      supplierName: json['supplier_name']?.toString(),
      remarks: json['remarks']?.toString(),
      activeTransactionId: json['active_transaction_id']?.toString(),
      issueDate: json['issue_date']?.toString(),
      dueDate: json['due_date']?.toString(),
      loanStatus: json['loan_status']?.toString(),
      borrowerUserId: json['borrower_user_id']?.toString(),
      borrowerName: json['borrower_name']?.toString(),
      borrowerRoleCode: json['borrower_role_code']?.toString(),
      admissionNumber: json['admission_number']?.toString(),
      rollNumber: json['roll_number']?.toString(),
      className: json['class_name']?.toString(),
      sectionName: json['section_name']?.toString(),
      employeeCode: json['employee_code']?.toString(),
      department: json['department']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'copy_number': copyNumber,
      'accession_number': accessionNumber,
      'barcode': barcode,
      'price': price,
      'condition': condition,
      'status': status,
      'rack_number': rackNumber,
      'shelf_location': shelfLocation,
      'supplier_name': supplierName,
      'remarks': remarks,
      'active_transaction_id': activeTransactionId,
      'issue_date': issueDate,
      'due_date': dueDate,
      'loan_status': loanStatus,
      'borrower_user_id': borrowerUserId,
      'borrower_name': borrowerName,
      'borrower_role_code': borrowerRoleCode,
      'admission_number': admissionNumber,
      'roll_number': rollNumber,
      'class_name': className,
      'section_name': sectionName,
      'employee_code': employeeCode,
      'department': department,
    };
  }
}
