import '../../../shared/models/sample_data.dart';
import '../../../shared/models/school_model.dart';
import 'dashboard_repo.dart';

class DashboardRepoImpl implements DashboardRepo {
  @override
  SchoolModel getSchoolProfile() => SampleData.school;
}
