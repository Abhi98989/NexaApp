import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/router/app_router.dart';
import '../../../admin/attendance/provider/admin_attendance_provider.dart';
import '../../../admin/teachers/provider/admin_teacher_provider.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../../leave/provider/leave_provider.dart';
import '../../../notice/provider/notice_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../../../teachers/studentlist/provider/student_provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll(silent: true));
  }

  Future<void> _loadAll({bool silent = false}) async {
    if (!mounted) return;
    await Future.wait([
      context.read<ProfileProvider>().fetchProfile(silent: silent),
      context.read<NoticeProvider>().fetchNotices(isTeacher: true),
      context.read<LeaveProvider>().loadPendingCounts(isAdmin: true),
      context.read<AdminTeacherProvider>().fetchTeachers(silent: silent),
      context.read<AdminAttendanceProvider>().fetchTeacherAttendance(),
      context.read<StudentProvider>().fetchStudents('ALL'),
    ]);
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>().profile;
    final noticeProvider = context.watch<NoticeProvider>();
    final leaveProvider = context.watch<LeaveProvider>();
    final teacherProvider = context.watch<AdminTeacherProvider>();
    final attendanceProvider = context.watch<AdminAttendanceProvider>();
    final studentProvider = context.watch<StudentProvider>();

    final fullName = profile?.fullName.isNotEmpty == true
        ? profile!.fullName
        : (auth.currentUser?.fullName ?? 'Admin');
    final firstName = fullName.trim().split(' ').first;
    final schoolName =
        profile?.institutionName ?? auth.institutionName ?? 'School Campus';

    final studentCount = studentProvider.students.isNotEmpty
        ? '${studentProvider.students.length}'
        : (studentProvider.isLoading ? '...' : '0');
    final teacherCount = teacherProvider.teachers.isNotEmpty
        ? '${teacherProvider.teachers.length}'
        : (teacherProvider.isLoading ? '...' : '0');
    final pendingLeaves = leaveProvider.pendingClassCount;
    final staffPending = leaveProvider.adminStats['staffPending'] ?? 0;
    final studentPending = leaveProvider.adminStats['studentPending'] ?? 0;
    final att = attendanceProvider.teacherSummary;

    final tools = <_ToolItem>[
      if (auth.hasPermission(AppPermissions.teachersView))
        _ToolItem(
          icon: Icons.badge_outlined,
          title: 'Teachers & Staff',
          subtitle: 'Directory & profiles',
          onTap: () => Navigator.pushNamed(context, AppRouter.adminTeachers),
        ),
      if (auth.hasPermission(AppPermissions.attendanceView))
        _ToolItem(
          icon: Icons.fact_check_outlined,
          title: 'Attendance',
          subtitle: 'Staff & students',
          onTap: () => Navigator.pushNamed(context, AppRouter.adminAttendance),
        ),
      if (auth.hasPermission(AppPermissions.examsManage))
        _ToolItem(
          icon: Icons.assignment_outlined,
          title: 'Examinations',
          subtitle: 'Schedules & marks',
          onTap: () => Navigator.pushNamed(context, AppRouter.examModule),
        ),
      if (auth.hasPermission(AppPermissions.libraryManage))
        _ToolItem(
          icon: Icons.local_library_outlined,
          title: 'Library',
          subtitle: 'Books & loans',
          onTap: () => Navigator.pushNamed(context, AppRouter.library),
        ),
    ];

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () => _loadAll(silent: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
        children: [
          // Minimalist Header
          Text(
            '${_timeGreeting()}, $firstName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${auth.displayPosition} • $schoolName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 10),

          // Unified Compact Metrics Bar
          _Card(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                _MetricCell(
                  label: 'Students',
                  value: studentCount,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.teacherStudents),
                ),
                _vDivider(),
                _MetricCell(
                  label: 'Staff',
                  value: teacherCount,
                  onTap: auth.hasPermission(AppPermissions.teachersView)
                      ? () =>
                            Navigator.pushNamed(context, AppRouter.adminTeachers)
                      : null,
                ),
                _vDivider(),
                _MetricCell(
                  label: 'Pending Leaves',
                  value: '$pendingLeaves',
                  accentValue: pendingLeaves > 0
                      ? const Color(0xFFB45309)
                      : null,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.manageLeave),
                ),
              ],
            ),
          ),

          // Slim Pending Leaves Action Row (only when needed)
          if (pendingLeaves > 0) ...[
            const SizedBox(height: 8),
            _buildLeaveActionRow(
              total: pendingLeaves,
              staffPending: staffPending,
              studentPending: studentPending,
            ),
          ],

          // Compact Staff Attendance Card
          if (auth.hasPermission(AppPermissions.attendanceView)) ...[
            const SizedBox(height: 8),
            _Card(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        att.totalTeachers > 0
                            ? 'Staff Attendance (${att.totalTeachers})'
                            : 'Staff Attendance',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForest,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.adminAttendance,
                        ),
                        child: const Text(
                          'Manage →',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.tealDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _AttCell('Present', att.presentCount, AppColors.successGreen),
                      _vDivider(height: 22),
                      _AttCell('Late', att.lateCount, AppColors.mustardGold),
                      _vDivider(height: 22),
                      _AttCell('Absent', att.absentCount, AppColors.adminAlertRed),
                      _vDivider(height: 22),
                      _AttCell('Pending', att.pendingCheckInCount, AppColors.textMuted),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // Compact Management Grid (non-duplicated vs Bottom Nav)
          if (tools.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Management',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tools.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                mainAxisExtent: 56,
              ),
              itemBuilder: (_, idx) => _ToolTile(item: tools[idx]),
            ),
          ],

          // Recent Notices
          const SizedBox(height: 10),
          _buildNoticesCard(noticeProvider),
        ],
      ),
    );
  }

  Widget _vDivider({double height = 26}) =>
      Container(width: 1, height: height, color: AppColors.border);

  Widget _buildLeaveActionRow({
    required int total,
    required int staffPending,
    required int studentPending,
  }) {
    final parts = <String>[
      if (staffPending > 0) '$staffPending staff',
      if (studentPending > 0) '$studentPending student',
    ];
    final detail = parts.isNotEmpty ? ' (${parts.join(', ')})' : '';

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRouter.manageLeave),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFFD97706),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$total pending leave${total == 1 ? '' : 's'}$detail',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForest,
                  ),
                ),
              ),
              const Text(
                'Review →',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.tealDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoticesCard(NoticeProvider noticeProvider) {
    final recent = noticeProvider.notices.take(3).toList();
    return _Card(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Notices',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForest,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRouter.noticeFeed),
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
          const SizedBox(height: 6),
          const Divider(height: 1, color: AppColors.border),
          if (noticeProvider.isLoading && recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepForest,
                  ),
                ),
              ),
            )
          else if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'No notices published yet.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            )
          else
            ...List.generate(recent.length, (index) {
              final notice = recent[index];
              final isLast = index == recent.length - 1;
              return Column(
                children: [
                  InkWell(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRouter.noticeDetails,
                      arguments: notice.id,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              notice.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            notice.timeAgo,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast) const Divider(height: 1, color: AppColors.border),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Card({required this.child, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _MetricCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? accentValue;
  final VoidCallback? onTap;

  const _MetricCell({
    required this.label,
    required this.value,
    this.accentValue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                color: accentValue ?? AppColors.deepForest,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
  }
}

class _AttCell extends StatelessWidget {
  final String label;
  final int count;
  final Color dotColor;

  const _AttCell(this.label, this.count, this.dotColor);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ToolItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _ToolTile extends StatelessWidget {
  final _ToolItem item;

  const _ToolTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 19, color: AppColors.deepForest),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
