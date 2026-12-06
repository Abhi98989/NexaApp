import '../model/payslip_model.dart';

class PayrollRepository {
  /// Payroll backend API is not yet enabled; returns empty list instead of fake mock data.
  Future<List<PayslipModel>> fetchPayslips(String userId) async {
    return const [];
  }

  Future<PayslipModel?> fetchCurrentMonthSalary(String userId) async {
    return null;
  }
}
