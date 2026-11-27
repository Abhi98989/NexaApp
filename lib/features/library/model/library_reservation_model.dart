class LibraryReservationModel {
  final String id;
  final String bookId;
  final String? copyId;
  final String membershipId;
  final int priorityOrder;
  final String reservationDate;
  final String? holdExpiresAt;
  final String? notifiedAt;
  final String status; // 'PENDING' | 'AVAILABLE_FOR_PICKUP' | 'FULFILLED' | 'CANCELLED' | 'EXPIRED'
  final String? cancelledReason;
  final String? notes;
  final String bookTitle;
  final String? bookAuthor;
  final String? bookBarcode;
  final String? bookCategory;
  final String? rackNumber;
  final String? reservedCopyBarcode;
  final String? reservedCopyAccession;
  final String? borrowerName;
  final String? borrowerRoleName;
  final String? admissionNumber;
  final String? rollNumber;
  final String? className;
  final String? sectionName;
  final String? employeeCode;

  const LibraryReservationModel({
    required this.id,
    required this.bookId,
    this.copyId,
    required this.membershipId,
    this.priorityOrder = 1,
    required this.reservationDate,
    this.holdExpiresAt,
    this.notifiedAt,
    required this.status,
    this.cancelledReason,
    this.notes,
    required this.bookTitle,
    this.bookAuthor,
    this.bookBarcode,
    this.bookCategory,
    this.rackNumber,
    this.reservedCopyBarcode,
    this.reservedCopyAccession,
    this.borrowerName,
    this.borrowerRoleName,
    this.admissionNumber,
    this.rollNumber,
    this.className,
    this.sectionName,
    this.employeeCode,
  });

  bool get isPending => status == 'PENDING';
  bool get isReadyForPickup => status == 'AVAILABLE_FOR_PICKUP';
  bool get isFulfilled => status == 'FULFILLED';
  bool get isCancelled => status == 'CANCELLED';

  String get borrowerSubtitle {
    if (className != null && className!.isNotEmpty) {
      return 'Class: $className${sectionName != null ? '-$sectionName' : ''}${rollNumber != null ? ' (Roll: $rollNumber)' : ''}';
    }
    if (employeeCode != null && employeeCode!.isNotEmpty) {
      return 'Emp Code: $employeeCode';
    }
    return borrowerRoleName ?? 'Member';
  }

  factory LibraryReservationModel.fromJson(Map<String, dynamic> json) {
    return LibraryReservationModel(
      id: json['id']?.toString() ?? '',
      bookId: json['book_id']?.toString() ?? '',
      copyId: json['copy_id']?.toString(),
      membershipId: json['membership_id']?.toString() ?? '',
      priorityOrder: int.tryParse(json['priority_order']?.toString() ?? '1') ?? 1,
      reservationDate: json['reservation_date']?.toString() ?? '',
      holdExpiresAt: json['hold_expires_at']?.toString(),
      notifiedAt: json['notified_at']?.toString(),
      status: json['status']?.toString() ?? 'PENDING',
      cancelledReason: json['cancelled_reason']?.toString(),
      notes: json['notes']?.toString(),
      bookTitle: json['book_title']?.toString() ?? 'Library Book',
      bookAuthor: json['book_author']?.toString(),
      bookBarcode: json['book_barcode']?.toString(),
      bookCategory: json['book_category']?.toString(),
      rackNumber: json['rack_number']?.toString(),
      reservedCopyBarcode: json['reserved_copy_barcode']?.toString(),
      reservedCopyAccession: json['reserved_copy_accession']?.toString(),
      borrowerName: json['borrower_name']?.toString(),
      borrowerRoleName: json['borrower_role_name']?.toString(),
      admissionNumber: json['admission_number']?.toString(),
      rollNumber: json['roll_number']?.toString(),
      className: json['class_name']?.toString(),
      sectionName: json['section_name']?.toString(),
      employeeCode: json['employee_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'copy_id': copyId,
      'membership_id': membershipId,
      'priority_order': priorityOrder,
      'reservation_date': reservationDate,
      'hold_expires_at': holdExpiresAt,
      'notified_at': notifiedAt,
      'status': status,
      'cancelled_reason': cancelledReason,
      'notes': notes,
      'book_title': bookTitle,
      'book_author': bookAuthor,
      'book_barcode': bookBarcode,
      'book_category': bookCategory,
      'rack_number': rackNumber,
      'reserved_copy_barcode': reservedCopyBarcode,
      'reserved_copy_accession': reservedCopyAccession,
      'borrower_name': borrowerName,
      'borrower_role_name': borrowerRoleName,
      'admission_number': admissionNumber,
      'roll_number': rollNumber,
      'class_name': className,
      'section_name': sectionName,
      'employee_code': employeeCode,
    };
  }
}
