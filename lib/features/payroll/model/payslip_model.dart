class PayslipModel {
  final String id;
  final String userId;
  final String month; // e.g., 'May 2026'
  final double basicSalary;
  final double allowances;
  final double deductions;
  final String status; // Paid, Pending
  final DateTime issueDate;

  PayslipModel({
    required this.id,
    required this.userId,
    required this.month,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    required this.status,
    required this.issueDate,
  });

  double get netSalary => basicSalary + allowances - deductions;

  factory PayslipModel.fromJson(Map<String, dynamic> json) {
    double parseNum(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;
    return PayslipModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      month: (json['month'] ?? '').toString(),
      basicSalary: parseNum(json['basicSalary'] ?? json['basic_salary']),
      allowances: parseNum(json['allowances']),
      deductions: parseNum(json['deductions']),
      status: (json['status'] ?? 'Pending').toString(),
      issueDate:
          DateTime.tryParse(
            (json['issueDate'] ?? json['issue_date'])?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'month': month,
      'basicSalary': basicSalary,
      'allowances': allowances,
      'deductions': deductions,
      'status': status,
      'issueDate': issueDate.toIso8601String(),
    };
  }
}
