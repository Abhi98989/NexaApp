class LibrarySettingsModel {
  final int studentLoanPeriodDays;
  final int studentMaxBooks;
  final double studentFinePerDay;
  final int staffLoanPeriodDays;
  final int staffMaxBooks;
  final double staffFinePerDay;
  final int dueReminderDaysBefore;
  final int maxRenewalsAllowed;
  final int reservationHoldHours;
  final double maxFineCap;

  const LibrarySettingsModel({
    this.studentLoanPeriodDays = 14,
    this.studentMaxBooks = 3,
    this.studentFinePerDay = 5.0,
    this.staffLoanPeriodDays = 30,
    this.staffMaxBooks = 5,
    this.staffFinePerDay = 2.0,
    this.dueReminderDaysBefore = 2,
    this.maxRenewalsAllowed = 2,
    this.reservationHoldHours = 48,
    this.maxFineCap = 500.0,
  });

  factory LibrarySettingsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LibrarySettingsModel();
    return LibrarySettingsModel(
      studentLoanPeriodDays:
          int.tryParse(json['student_loan_period_days']?.toString() ?? '14') ?? 14,
      studentMaxBooks:
          int.tryParse(json['student_max_books']?.toString() ?? '3') ?? 3,
      studentFinePerDay:
          double.tryParse(json['student_fine_per_day']?.toString() ?? '5') ?? 5.0,
      staffLoanPeriodDays:
          int.tryParse(json['staff_loan_period_days']?.toString() ?? '30') ?? 30,
      staffMaxBooks:
          int.tryParse(json['staff_max_books']?.toString() ?? '5') ?? 5,
      staffFinePerDay:
          double.tryParse(json['staff_fine_per_day']?.toString() ?? '2') ?? 2.0,
      dueReminderDaysBefore:
          int.tryParse(json['due_reminder_days_before']?.toString() ?? '2') ?? 2,
      maxRenewalsAllowed:
          int.tryParse(json['max_renewals_allowed']?.toString() ?? '2') ?? 2,
      reservationHoldHours:
          int.tryParse(json['reservation_hold_hours']?.toString() ?? '48') ?? 48,
      maxFineCap:
          double.tryParse(json['max_fine_cap']?.toString() ?? '500') ?? 500.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_loan_period_days': studentLoanPeriodDays,
      'student_max_books': studentMaxBooks,
      'student_fine_per_day': studentFinePerDay,
      'staff_loan_period_days': staffLoanPeriodDays,
      'staff_max_books': staffMaxBooks,
      'staff_fine_per_day': staffFinePerDay,
      'due_reminder_days_before': dueReminderDaysBefore,
      'max_renewals_allowed': maxRenewalsAllowed,
      'reservation_hold_hours': reservationHoldHours,
      'max_fine_cap': maxFineCap,
    };
  }
}
