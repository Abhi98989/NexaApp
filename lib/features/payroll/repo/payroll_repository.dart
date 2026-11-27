import '../model/payslip_model.dart';

class PayrollRepository {
  Future<List<PayslipModel>> fetchPayslips(String userId) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock network delay
    return [
      PayslipModel(
        id: 'ps1',
        userId: userId,
        month: 'May 2026',
        basicSalary: 50000,
        allowances: 5000,
        deductions: 2000,
        status: 'Paid',
        issueDate: DateTime.parse('2026-05-31'),
      ),
      PayslipModel(
        id: 'ps2',
        userId: userId,
        month: 'April 2026',
        basicSalary: 50000,
        allowances: 4500,
        deductions: 2000,
        status: 'Paid',
        issueDate: DateTime.parse('2026-04-30'),
      ),
    ];
  }

  Future<PayslipModel?> fetchCurrentMonthSalary(String userId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return PayslipModel(
      id: 'ps3',
      userId: userId,
      month: 'June 2026',
      basicSalary: 50000,
      allowances: 5500,
      deductions: 2500,
      status: 'Pending',
      issueDate: DateTime.parse('2026-06-30'),
    );
  }
}
