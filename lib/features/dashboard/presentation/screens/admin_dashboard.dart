import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_avatar.dart';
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

  String _roleBadge(String? roleCode) {
    switch ((roleCode ?? '').toUpperCase().trim()) {
      case 'PRINCIPAL':
        return 'Principal';
      case 'VICE_PRINCIPAL':
        return 'Vice Principal';
      case 'SUPER_ADMIN':
      case 'PLATFORM_USER':
        return 'Super Admin';
      default:
        return 'School Admin';
    }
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
        profile?.institutionName ?? auth.institutionName ?? 'NexaEDU Campus';
    final avatarUrl = (profile?.avatarUrl?.trim().isNotEmpty == true)
        ? profile!.avatarUrl
        : auth.currentUser?.avatarUrl;

    final studentCount = studentProvider.students.isNotEmpty
        ? '${studentProvider.students.length}'
        : (studentProvider.isLoading ? '...' : '0');
    final teacherCount = teacherProvider.teachers.isNotEmpty
        ? '${teacherProvider.teachers.length}'
        : (teacherProvider.isLoading ? '...' : '0');
    final pendingLeaves = leaveProvider.pendingClassCount;
    final staffPending = leaveProvider.adminStats['staffPending'] ?? 0;
    final studentPending = leaveProvider.adminStats['studentPending'] ?? 0;

    final attSummary = attendanceProvider.teacherSummary;

    final managementTools = <_ToolItem>[
      if (auth.hasPermission(AppPermissions.teachersView))
        _ToolItem(
          icon: Icons.badge_outlined,
          title: 'Teachers & Staff',
          subtitle: 'Directory & profiles',
          accent: AppColors.deepForest,
          onTap: () => Navigator.pushNamed(context, AppRouter.adminTeachers),
        ),
      if (auth.hasPermission(AppPermissions.attendanceView))
        _ToolItem(
          icon: Icons.fact_check_outlined,
          title: 'Attendance',
          subtitle: 'Staff & student register',
          accent: AppColors.tealDark,
          onTap: () => Navigator.pushNamed(context, AppRouter.adminAttendance),
        ),
      if (auth.hasPermission(AppPermissions.examsManage))
        _ToolItem(
          icon: Icons.assignment_outlined,
          title: 'Examinations',
          subtitle: 'Schedules & marks',
          accent: const Color(0xFF0F766E),
          onTap: () => Navigator.pushNamed(context, AppRouter.examModule),
        ),
      if (auth.hasPermission(AppPermissions.libraryManage))
        _ToolItem(
          icon: Icons.local_library_outlined,
          title: 'Library',
          subtitle: 'Catalog & circulation',
          accent: const Color(0xFF15803D),
          onTap: () => Navigator.pushNamed(context, AppRouter.library),
        ),
    ];

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () => _loadAll(silent: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: [
          // 1. Compact Executive Hero Card with Profile Avatar & Inline KPI Strip
          _buildHeroCard(
            greeting: '${_timeGreeting()}, $firstName',
            roleLabel: _roleBadge(auth.roleCode),
            schoolName: schoolName,
            avatarUrl: avatarUrl,
            fallbackName: fullName,
            studentCount: studentCount,
            teacherCount: teacherCount,
            pendingLeaves: pendingLeaves,
            canViewTeachers: auth.hasPermission(AppPermissions.teachersView),
          ),

          // 2. Pending Leave Alert Banner (only shown when action is needed)
          if (pendingLeaves > 0) ...[
            const SizedBox(height: 12),
            _buildPendingLeaveBanner(
              total: pendingLeaves,
              staffPending: staffPending,
              studentPending: studentPending,
            ),
          ],

          // 3. Today's Staff Attendance Snapshot
          if (auth.hasPermission(AppPermissions.attendanceView)) ...[
            const SizedBox(height: 12),
            _buildAttendanceSnapshotCard(
              present: attSummary.presentCount,
              late: attSummary.lateCount,
              absent: attSummary.absentCount,
              pending: attSummary.pendingCheckInCount,
              total: attSummary.totalTeachers,
            ),
          ],

          // 4. Management Grid (Strictly non-duplicate modules vs Bottom Nav)
          if (managementTools.isNotEmpty) ...[
            const SizedBox(height: 14),
            const _SectionHeader(title: 'Campus Management'),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: managementTools.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 74,
              ),
              itemBuilder: (_, idx) => _ManagementTile(item: managementTools[idx]),
            ),
          ],

          // 5. Recent Notices Card
          const SizedBox(height: 14),
          _buildRecentNoticesCard(noticeProvider),
        ],
      ),
    );
  }

  Widget _buildHeroCard({
    required String greeting,
    required String roleLabel,
    required String schoolName,
    required String? avatarUrl,
    required String fallbackName,
    required String studentCount,
    required String teacherCount,
    required int pendingLeaves,
    required bool canViewTeachers,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.deepForest, AppColors.tealDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRouter.profile),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: AppAvatar(
                    imageUrl: avatarUrl,
                    fallbackText: fallbackName,
                    radius: 22,
                    fontSize: 15,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    textColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            roleLabel.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      schoolName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                _HeroMetric(
                  label: 'Students',
                  value: studentCount,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.teacherStudents),
                ),
                _heroDivider(),
                _HeroMetric(
                  label: 'Staff',
                  value: teacherCount,
                  onTap: canViewTeachers
                      ? () =>
                            Navigator.pushNamed(context, AppRouter.adminTeachers)
                      : null,
                ),
                _heroDivider(),
                _HeroMetric(
                  label: 'Pending Leaves',
                  value: '$pendingLeaves',
                  highlight: pendingLeaves > 0,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.manageLeave),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroDivider() => Container(
    width: 1,
    height: 24,
    color: Colors.white.withValues(alpha: 0.2),
  );

  Widget _buildPendingLeaveBanner({
    required int total,
    required int staffPending,
    required int studentPending,
  }) {
    final parts = <String>[
      if (staffPending > 0) '$staffPending Staff',
      if (studentPending > 0) '$studentPending Student',
    ];
    final subtitle = parts.isNotEmpty
        ? parts.join(' • ')
        : 'Pending leave applications awaiting review';

    return Material(
      color: const Color(0xFFFFFBEB),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRouter.manageLeave),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.pending_actions_rounded,
                color: Color(0xFFD97706),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$total Leave Request${total == 1 ? '' : 's'} Pending',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF92400E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Review →',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFB45309),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceSnapshotCard({
    required int present,
    required int late,
    required int absent,
    required int pending,
    required int total,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    "Today's Staff Attendance",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                    ),
                  ),
                  if (total > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '($total)',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRouter.adminAttendance),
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
          const SizedBox(height: 10),
          Row(
            children: [
              _AttPill('Present', present, const Color(0xFF10B981)),
              const SizedBox(width: 6),
              _AttPill('Late', late, const Color(0xFFF59E0B)),
              const SizedBox(width: 6),
              _AttPill('Absent', absent, const Color(0xFFEF4444)),
              const SizedBox(width: 6),
              _AttPill('Pending', pending, AppColors.textMuted),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentNoticesCard(NoticeProvider noticeProvider) {
    final recent = noticeProvider.notices.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Notices',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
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
          const SizedBox(height: 10),
          if (noticeProvider.isLoading && recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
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
              child: Center(
                child: Text(
                  'No notices published yet.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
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
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.tealDark,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              notice.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.deepForest,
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
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    const Divider(height: 1, color: AppColors.border),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final VoidCallback? onTap;

  const _HeroMetric({
    required this.label,
    required this.value,
    this.highlight = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                color: highlight ? AppColors.mustardGold : Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _AttPill(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w800,
        color: AppColors.deepForest,
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  const _ToolItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });
}

class _ManagementTile extends StatelessWidget {
  final _ToolItem item;

  const _ManagementTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: item.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, size: 20, color: item.accent),
              ),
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
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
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
