class LibraryTransactionModel {
  final String id;
  final String bookId;
  final String? copyId;
  final String bookTitle;
  final String? bookAuthor;
  final String? bookBarcode;
  final String? bookIsbn;
  final String? rackNumber;
  final String issueDate;
  final String dueDate;
  final String? returnedDate;
  final String status; // 'ISSUED' | 'RETURNED' | 'OVERDUE' | 'LOST'
  final double fineAmount;
  final String fineStatus; // 'NONE' | 'UNPAID' | 'PAID' | 'WAIVED'
  final bool isOverdue;
  final int daysOverdue;
  final int daysRemaining;
  final double computedFine;
  final double fineRatePerDay;
  final bool isStaff;
  final String? borrowerName;
  final String? borrowerRoleName;
  final String? remarks;
  final int renewalCount;
  final String? copyBarcode;
  final String? copyAccession;

  const LibraryTransactionModel({
    required this.id,
    required this.bookId,
    this.copyId,
    required this.bookTitle,
    this.bookAuthor,
    this.bookBarcode,
    this.bookIsbn,
    this.rackNumber,
    required this.issueDate,
    required this.dueDate,
    this.returnedDate,
    required this.status,
    this.fineAmount = 0.0,
    this.fineStatus = 'NONE',
    this.isOverdue = false,
    this.daysOverdue = 0,
    this.daysRemaining = 0,
    this.computedFine = 0.0,
    this.fineRatePerDay = 5.0,
    this.isStaff = false,
    this.borrowerName,
    this.borrowerRoleName,
    this.remarks,
    this.renewalCount = 0,
    this.copyBarcode,
    this.copyAccession,
  });

  bool get isCurrentlyBorrowed => status == 'ISSUED';
  bool get isReturned => status == 'RETURNED';

  factory LibraryTransactionModel.fromJson(Map<String, dynamic> json) {
    return LibraryTransactionModel(
      id: json['id']?.toString() ?? '',
      bookId: json['book_id']?.toString() ?? '',
      copyId: json['copy_id']?.toString(),
      bookTitle: json['book_title']?.toString() ?? 'Library Book',
      bookAuthor: json['book_author']?.toString(),
      bookBarcode: json['book_barcode']?.toString() ?? json['barcode']?.toString(),
      bookIsbn: json['book_isbn']?.toString() ?? json['isbn']?.toString(),
      rackNumber: json['rack_number']?.toString(),
      issueDate: json['issue_date']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      returnedDate: json['returned_date']?.toString(),
      status: json['status']?.toString() ?? 'ISSUED',
      fineAmount: double.tryParse(json['fine_amount']?.toString() ?? '0') ?? 0.0,
      fineStatus: json['fine_status']?.toString() ?? 'NONE',
      isOverdue: json['is_overdue'] == true,
      daysOverdue: int.tryParse(json['days_overdue']?.toString() ?? '0') ?? 0,
      daysRemaining: int.tryParse(json['days_remaining']?.toString() ?? '0') ?? 0,
      computedFine: double.tryParse(json['computed_fine']?.toString() ?? '0') ?? 0.0,
      fineRatePerDay: double.tryParse(json['fine_rate_per_day']?.toString() ?? '0') ?? 5.0,
      isStaff: json['is_staff'] == true,
      borrowerName: json['borrower_name']?.toString() ?? json['member_name']?.toString(),
      borrowerRoleName: json['borrower_role_name']?.toString() ?? json['role_name']?.toString(),
      remarks: json['remarks']?.toString(),
      renewalCount: int.tryParse(json['renewal_count']?.toString() ?? '0') ?? 0,
      copyBarcode: json['copy_barcode']?.toString(),
      copyAccession: json['copy_accession_number']?.toString() ?? json['copy_accession']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'copy_id': copyId,
      'book_title': bookTitle,
      'book_author': bookAuthor,
      'book_barcode': bookBarcode,
      'book_isbn': bookIsbn,
      'rack_number': rackNumber,
      'issue_date': issueDate,
      'due_date': dueDate,
      'returned_date': returnedDate,
      'status': status,
      'fine_amount': fineAmount,
      'fine_status': fineStatus,
      'is_overdue': isOverdue,
      'days_overdue': daysOverdue,
      'days_remaining': daysRemaining,
      'computed_fine': computedFine,
      'fine_rate_per_day': fineRatePerDay,
      'is_staff': isStaff,
      'borrower_name': borrowerName,
      'borrower_role_name': borrowerRoleName,
      'remarks': remarks,
      'renewal_count': renewalCount,
      'copy_barcode': copyBarcode,
      'copy_accession_number': copyAccession,
    };
  }
}

class LibrarySummaryModel {
  final int activeCount;
  final int pastCount;
  final int overdueCount;
  final double totalUnpaidFine;
  final double fineRatePerDay;
  final bool isStaff;

  const LibrarySummaryModel({
    this.activeCount = 0,
    this.pastCount = 0,
    this.overdueCount = 0,
    this.totalUnpaidFine = 0.0,
    this.fineRatePerDay = 5.0,
    this.isStaff = false,
  });

  factory LibrarySummaryModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LibrarySummaryModel();
    return LibrarySummaryModel(
      activeCount: int.tryParse(json['activeCount']?.toString() ?? '0') ?? 0,
      pastCount: int.tryParse(json['pastCount']?.toString() ?? '0') ?? 0,
      overdueCount: int.tryParse(json['overdueCount']?.toString() ?? '0') ?? 0,
      totalUnpaidFine: double.tryParse(json['totalUnpaidFine']?.toString() ?? '0') ?? 0.0,
      fineRatePerDay: double.tryParse(json['fineRatePerDay']?.toString() ?? '5') ?? 5.0,
      isStaff: json['isStaff'] == true,
    );
  }
}
