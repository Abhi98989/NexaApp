import 'package:material_ui/material_ui.dart';
import '../model/payslip_model.dart';
import '../repo/payroll_repository.dart';

class PayrollProvider with ChangeNotifier {
  final PayrollRepository _repository = PayrollRepository();

  List<PayslipModel> _payslips = [];
  List<PayslipModel> get payslips => _payslips;

  PayslipModel? _currentSalary;
  PayslipModel? get currentSalary => _currentSalary;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadPayrollData(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Fetch both current month and history
      _currentSalary = await _repository.fetchCurrentMonthSalary(userId);
      _payslips = await _repository.fetchPayslips(userId);
    } catch (e) {
      debugPrint("Error loading payroll data: \$e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
