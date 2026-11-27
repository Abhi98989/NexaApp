import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../model/student_fee_model.dart';
import '../service/student_fee_service.dart';

class StudentFeeProvider extends ChangeNotifier {
  final StudentFeeService _service;

  StudentFeeProvider({StudentFeeService? service})
    : _service = service ?? StudentFeeService() {
    _hydrateFromCache();
  }

  void _hydrateFromCache() {
    try {
      final cachedStr = LocalStorage().getDataSync('cached_student_fees');
      if (cachedStr is String && cachedStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStr) as Map<String, dynamic>;
        _feesData = StudentFeesResponse.fromJson(decoded);
      }
    } catch (_) {}
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  StudentFeesResponse? _feesData;
  StudentFeesResponse? get feesData => _feesData;

  FeeSummary get summary => _feesData?.summary ?? const FeeSummary();
  List<FeeInvoice> get invoices => _feesData?.invoices ?? [];
  List<FeePayment> get payments => _feesData?.payments ?? [];

  int _activeTab = 0; // 0: Invoices, 1: Payments, 2: Scholarships
  int get activeTab => _activeTab;

  String _invoiceFilter = 'All'; // 'All', 'Unpaid', 'Paid'
  String get invoiceFilter => _invoiceFilter;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void setActiveTab(int tabIndex) {
    _activeTab = tabIndex;
    notifyListeners();
  }

  void setInvoiceFilter(String filter) {
    _invoiceFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<FeeInvoice> get filteredInvoices {
    var list = invoices;

    if (_invoiceFilter == 'Unpaid') {
      list = list.where((inv) => !inv.isPaid).toList();
    } else if (_invoiceFilter == 'Paid') {
      list = list.where((inv) => inv.isPaid).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((inv) {
        return inv.invoiceNumber.toLowerCase().contains(q) ||
            inv.feeType.toLowerCase().contains(q) ||
            inv.status.toLowerCase().contains(q) ||
            inv.totalAmount.toString().contains(q);
      }).toList();
    }

    return list;
  }

  List<FeePayment> get filteredPayments {
    var list = payments;

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((pay) {
        return pay.receiptNumber.toLowerCase().contains(q) ||
            pay.paymentMethod.toLowerCase().contains(q) ||
            pay.invoiceNumber.toLowerCase().contains(q) ||
            pay.amount.toString().contains(q);
      }).toList();
    }

    return list;
  }

  Future<void> fetchFees({bool silent = false}) async {
    final hasData = _feesData != null;
    if (!silent && !hasData) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _feesData = await _service.fetchFees();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = UiHelpers.formatErrorMessage(
        e,
        fallback: 'Unable to load fee information. Please pull to refresh.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
