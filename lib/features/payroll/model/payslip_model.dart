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
    return PayslipModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      month: json['month'] ?? '',
      basicSalary: (json['basicSalary'] ?? 0).toDouble(),
      allowances: (json['allowances'] ?? 0).toDouble(),
      deductions: (json['deductions'] ?? 0).toDouble(),
      status: json['status'] ?? 'Pending',
      issueDate:
          DateTime.tryParse(json['issueDate']?.toString() ?? '') ??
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
