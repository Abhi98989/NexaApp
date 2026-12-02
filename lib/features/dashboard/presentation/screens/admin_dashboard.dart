import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../leave/provider/leave_provider.dart';
import '../../../library/provider/library_provider.dart';
import '../../../notice/provider/notice_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../../../teachers/studentlist/provider/student_provider.dart';
import '../widgets/dashboard_widgets.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoticeProvider>().fetchNotices(isTeacher: true);
      context.read<LeaveProvider>().loadPendingCounts();
      context.read<LibraryProvider>().fetchCatalog(silent: true);
      context.read<StudentProvider>().fetchStudents('ALL');
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final adminName = profile?.fullName.isNotEmpty == true
        ? profile!.fullName.split(' ').first
        : 'Admin';

    final noticeProvider = context.watch<NoticeProvider>();
    final leaveProvider = context.watch<LeaveProvider>();
    final libraryProvider = context.watch<LibraryProvider>();
    final studentProvider = context.watch<StudentProvider>();

    final studentCount = studentProvider.students.isNotEmpty
        ? '${studentProvider.students.length}'
        : '--';
    final noticeCount = noticeProvider.notices.isNotEmpty
        ? '${noticeProvider.notices.length}'
        : (noticeProvider.isLoading ? '...' : '0');
    final bookCount = libraryProvider.catalog.isNotEmpty
        ? '${libraryProvider.catalog.length}'
        : (libraryProvider.loadingCatalog ? '...' : '0');
    final pendingLeaves = leaveProvider.pendingClassCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardGreeting(
            title: 'Admin Console',
            subtitle: 'Welcome back, $adminName',
          ),
          if (pendingLeaves > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: const Icon(
                      Icons.notification_important_rounded,
                      color: Colors.amber,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$pendingLeaves Leave Request(s) Pending',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                        const Text(
                          'Review and take action on pending applications',
                          style: TextStyle(fontSize: 10, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, AppRouter.manageLeave);
                    },
                    child: const Text(
                      'Review',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.35,
            children: [
              _buildMetricTile(
                title: 'Students',
                value: studentCount,
                icon: Icons.groups_rounded,
                onTap: () =>
                    Navigator.pushNamed(context, AppRouter.teacherStudents),
              ),
              _buildMetricTile(
                title: 'Notices',
                value: noticeCount,
                icon: Icons.campaign_outlined,
                onTap: () => Navigator.pushNamed(context, AppRouter.noticeFeed),
              ),
              _buildMetricTile(
                title: 'Library Titles',
                value: bookCount,
                icon: Icons.auto_stories_rounded,
                onTap: () => Navigator.pushNamed(context, AppRouter.library),
              ),
              _buildMetricTile(
                title: 'Pending Leaves',
                value: '$pendingLeaves',
                icon: Icons.event_note_rounded,
                color: pendingLeaves > 0 ? Colors.amber.shade800 : null,
                onTap: () =>
                    Navigator.pushNamed(context, AppRouter.manageLeave),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DashboardCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DashboardSectionTitle(title: 'Quick Actions'),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildQuickAction(
                      icon: Icons.people_outline_rounded,
                      label: 'Students',
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRouter.teacherStudents,
                      ),
                    ),
                    _buildQuickAction(
                      icon: Icons.campaign_outlined,
                      label: 'Notices',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRouter.noticeFeed),
                    ),
                    _buildQuickAction(
                      icon: Icons.event_available_outlined,
                      label: 'Leaves',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRouter.manageLeave),
                    ),
                    _buildQuickAction(
                      icon: Icons.local_library_outlined,
                      label: 'Library',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRouter.library),
                    ),
                    _buildQuickAction(
                      icon: Icons.folder_open_outlined,
                      label: 'Resources',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRouter.resources),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          DashboardCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const DashboardSectionTitle(title: 'Recent Notices'),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, AppRouter.noticeFeed),
                      child: const Text(
                        'View All →',
                        style: TextStyle(
                          color: AppColors.tealDark,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (noticeProvider.isLoading && noticeProvider.notices.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.deepForest,
                      ),
                    ),
                  )
                else if (noticeProvider.notices.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'No notices published yet.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                else
                  ...noticeProvider.notices.take(3).map((notice) {
                    final isLast =
                        notice == noticeProvider.notices.take(3).last;
                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.noticeDetails,
                          arguments: notice,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.tealDark,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                notice.title,
                                style: const TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              notice.timeAgo,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(icon, size: 16, color: color ?? AppColors.tealDark),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                color: color ?? AppColors.deepForest,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, color: AppColors.deepForest, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
