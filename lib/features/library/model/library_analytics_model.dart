class LibraryInventoryAnalyticsModel {
  final int totalTitles;
  final int totalPhysicalCopies;
  final double totalInventoryValuation;
  final int availableCopies;
  final int issuedCopies;
  final int reservedCopies;
  final int damagedCopies;
  final int lostCopies;

  const LibraryInventoryAnalyticsModel({
    this.totalTitles = 0,
    this.totalPhysicalCopies = 0,
    this.totalInventoryValuation = 0.0,
    this.availableCopies = 0,
    this.issuedCopies = 0,
    this.reservedCopies = 0,
    this.damagedCopies = 0,
    this.lostCopies = 0,
  });

  factory LibraryInventoryAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return LibraryInventoryAnalyticsModel(
      totalTitles: (json['total_titles'] as num?)?.toInt() ?? 0,
      totalPhysicalCopies: (json['total_physical_copies'] as num?)?.toInt() ?? 0,
      totalInventoryValuation: (json['total_inventory_valuation'] as num?)?.toDouble() ?? 0.0,
      availableCopies: (json['available_copies'] as num?)?.toInt() ?? 0,
      issuedCopies: (json['issued_copies'] as num?)?.toInt() ?? 0,
      reservedCopies: (json['reserved_copies'] as num?)?.toInt() ?? 0,
      damagedCopies: (json['damaged_copies'] as num?)?.toInt() ?? 0,
      lostCopies: (json['lost_copies'] as num?)?.toInt() ?? 0,
    );
  }
}

class LibraryCirculationAnalyticsModel {
  final int activeLoansCount;
  final int overdueLoansCount;
  final int returnedLoansCount;
  final double totalFinesCollected;
  final double totalFinesUnpaid;
  final double totalFinesWaived;

  const LibraryCirculationAnalyticsModel({
    this.activeLoansCount = 0,
    this.overdueLoansCount = 0,
    this.returnedLoansCount = 0,
    this.totalFinesCollected = 0.0,
    this.totalFinesUnpaid = 0.0,
    this.totalFinesWaived = 0.0,
  });

  factory LibraryCirculationAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return LibraryCirculationAnalyticsModel(
      activeLoansCount: (json['active_loans_count'] as num?)?.toInt() ?? 0,
      overdueLoansCount: (json['overdue_loans_count'] as num?)?.toInt() ?? 0,
      returnedLoansCount: (json['returned_loans_count'] as num?)?.toInt() ?? 0,
      totalFinesCollected: (json['total_fines_collected'] as num?)?.toDouble() ?? 0.0,
      totalFinesUnpaid: (json['total_fines_unpaid'] as num?)?.toDouble() ?? 0.0,
      totalFinesWaived: (json['total_fines_waived'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LibraryTopBookModel {
  final String id;
  final String title;
  final String? author;
  final String? category;
  final String? coverImageUrl;
  final int timesBorrowed;

  const LibraryTopBookModel({
    required this.id,
    required this.title,
    this.author,
    this.category,
    this.coverImageUrl,
    this.timesBorrowed = 0,
  });

  factory LibraryTopBookModel.fromJson(Map<String, dynamic> json) {
    return LibraryTopBookModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      author: json['author'] as String?,
      category: json['category'] as String?,
      coverImageUrl: json['cover_image_url'] as String?,
      timesBorrowed: (json['times_borrowed'] as num?)?.toInt() ?? 0,
    );
  }
}

class LibraryTopBorrowerModel {
  final String userId;
  final String fullName;
  final String roleName;
  final String? admissionNumber;
  final String? rollNumber;
  final String? className;
  final String? sectionName;
  final String? employeeCode;
  final int totalBooksBorrowed;
  final int currentActiveLoans;

  const LibraryTopBorrowerModel({
    required this.userId,
    required this.fullName,
    required this.roleName,
    this.admissionNumber,
    this.rollNumber,
    this.className,
    this.sectionName,
    this.employeeCode,
    this.totalBooksBorrowed = 0,
    this.currentActiveLoans = 0,
  });

  factory LibraryTopBorrowerModel.fromJson(Map<String, dynamic> json) {
    return LibraryTopBorrowerModel(
      userId: json['user_id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      roleName: json['role_name'] as String? ?? '',
      admissionNumber: json['admission_number'] as String?,
      rollNumber: json['roll_number'] as String?,
      className: json['class_name'] as String?,
      sectionName: json['section_name'] as String?,
      employeeCode: json['employee_code'] as String?,
      totalBooksBorrowed: (json['total_books_borrowed'] as num?)?.toInt() ?? 0,
      currentActiveLoans: (json['current_active_loans'] as num?)?.toInt() ?? 0,
    );
  }
}

class LibraryMonthlyVelocityModel {
  final String monthLabel;
  final int loansCount;
  final int overdueCount;

  const LibraryMonthlyVelocityModel({
    required this.monthLabel,
    this.loansCount = 0,
    this.overdueCount = 0,
  });

  factory LibraryMonthlyVelocityModel.fromJson(Map<String, dynamic> json) {
    return LibraryMonthlyVelocityModel(
      monthLabel: json['month_label'] as String? ?? '',
      loansCount: (json['loans_count'] as num?)?.toInt() ?? 0,
      overdueCount: (json['overdue_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class LibraryAnalyticsOverviewModel {
  final LibraryInventoryAnalyticsModel inventory;
  final LibraryCirculationAnalyticsModel circulation;
  final List<LibraryTopBookModel> topBooks;
  final List<LibraryTopBorrowerModel> topBorrowers;
  final List<LibraryMonthlyVelocityModel> monthlyVelocity;

  const LibraryAnalyticsOverviewModel({
    this.inventory = const LibraryInventoryAnalyticsModel(),
    this.circulation = const LibraryCirculationAnalyticsModel(),
    this.topBooks = const [],
    this.topBorrowers = const [],
    this.monthlyVelocity = const [],
  });

  factory LibraryAnalyticsOverviewModel.fromJson(Map<String, dynamic> json) {
    final topBooksList = (json['topBooks'] as List?) ?? [];
    final topBorrowersList = (json['topBorrowers'] as List?) ?? [];
    final monthlyList = (json['monthlyVelocity'] as List?) ?? [];

    return LibraryAnalyticsOverviewModel(
      inventory: LibraryInventoryAnalyticsModel.fromJson(
        (json['inventory'] as Map<String, dynamic>?) ?? {},
      ),
      circulation: LibraryCirculationAnalyticsModel.fromJson(
        (json['circulation'] as Map<String, dynamic>?) ?? {},
      ),
      topBooks: topBooksList
          .map((b) => LibraryTopBookModel.fromJson(b as Map<String, dynamic>))
          .toList(),
      topBorrowers: topBorrowersList
          .map((b) => LibraryTopBorrowerModel.fromJson(b as Map<String, dynamic>))
          .toList(),
      monthlyVelocity: monthlyList
          .map((m) => LibraryMonthlyVelocityModel.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}
