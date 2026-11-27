import '../../../shared/models/school_model.dart';
import '../repo/dashboard_repo.dart';

class DashboardService {
  const DashboardService(this._repo);

  final DashboardRepo _repo;

  SchoolModel getSchoolProfile() => _repo.getSchoolProfile();
}
