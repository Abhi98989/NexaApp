import '../repo/dashboard_repo_impl.dart';
import '../service/dashboard_service.dart';

final dashboardProvider = DashboardService(DashboardRepoImpl());
