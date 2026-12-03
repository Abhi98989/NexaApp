import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../model/admin_teacher_model.dart';

class AdminTeacherProvider extends ChangeNotifier {
  final THttpHelper _http;
  bool _disposed = false;

  AdminTeacherProvider({THttpHelper? httpHelper})
    : _http = httpHelper ?? THttpHelper();

  List<AdminTeacherSummary> _teachers = [];
  AdminTeacherDetail? _selectedDetail;
  String _selectedRole = 'ALL';
  String _selectedStatus = 'ACTIVE';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  String? _error;
  String? _detailError;

  List<AdminTeacherSummary> get teachers => _teachers;
  AdminTeacherDetail? get selectedDetail => _selectedDetail;
  String get selectedRole => _selectedRole;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;
  String? get detailError => _detailError;

  List<AdminTeacherSummary> get filteredTeachers {
    if (_searchQuery.trim().isEmpty) return _teachers;
    final q = _searchQuery.trim().toLowerCase();
    return _teachers.where((t) {
      return t.fullName.toLowerCase().contains(q) ||
          t.email.toLowerCase().contains(q) ||
          t.phone.toLowerCase().contains(q) ||
          (t.employeeCode?.toLowerCase().contains(q) ?? false) ||
          (t.department?.toLowerCase().contains(q) ?? false) ||
          (t.subjectsTaught?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setRoleFilter(String role) async {
    if (_selectedRole == role) return;
    _selectedRole = role;
    await fetchTeachers();
  }

  Future<void> setStatusFilter(String status) async {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    await fetchTeachers();
  }

  Future<void> fetchTeachers({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final params = <String>[];
      if (_selectedStatus.isNotEmpty) {
        params.add('status=$_selectedStatus');
      }
      if (_selectedRole != 'ALL') {
        params.add('role=$_selectedRole');
      }
      final url = params.isEmpty
          ? ApiEndpoints.adminTeachers
          : '${ApiEndpoints.adminTeachers}?${params.join('&')}';

      final response = await _http.get(url);
      if (response.isSuccess && response.data != null) {
        final raw = response.data;
        final List<dynamic> list = raw is Map && raw['data'] is List
            ? raw['data'] as List<dynamic>
            : (raw is List ? raw : const []);
        _teachers = list
            .map(
              (e) =>
                  AdminTeacherSummary.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList();
        _error = null;
      } else {
        _error = response.error ?? 'Failed to load teachers directory.';
      }
    } catch (e) {
      _error = UiHelpers.formatErrorMessage(
        e,
        fallback: 'Unable to load teachers. Please check your connection.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTeacherDetail(String userId) async {
    _isLoadingDetail = true;
    _detailError = null;
    _selectedDetail = null;
    notifyListeners();

    try {
      final response = await _http.get(ApiEndpoints.adminTeacherDetail(userId));
      if (response.isSuccess && response.data != null) {
        final raw = response.data;
        final map = raw is Map && raw['data'] is Map
            ? Map<String, dynamic>.from(raw['data'])
            : (raw is Map ? Map<String, dynamic>.from(raw) : null);
        if (map != null) {
          _selectedDetail = AdminTeacherDetail.fromJson(map);
        } else {
          _detailError = 'Invalid teacher profile response.';
        }
      } else {
        _detailError = response.error ?? 'Failed to load teacher profile.';
      }
    } catch (e) {
      _detailError = UiHelpers.formatErrorMessage(
        e,
        fallback: 'Unable to load teacher profile.',
      );
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }
}
