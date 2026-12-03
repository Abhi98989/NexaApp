import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/services/app_bootstrapper_service.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/dashboard_widgets.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../../../homework/provider/homework_provider.dart';
import '../../../attendance/provider/attendance_provider.dart';
import '../../../teachers/myclasses/provider/my_class_provider.dart';
import '../../../teachers/myclasses/model/my_class_model.dart';
import '../../../teachers/myclasses/model/lesson_plan_model.dart';
import '../../../timetable/provider/teacher_timetable_provider.dart';
import '../../../timetable/model/teacher_timetable_model.dart';
import '../../../leave/provider/leave_provider.dart';
import '../../../leave/presentation/screens/leave_history_screen.dart';
import '../../../meetings/presentation/screens/meetings_list_screen.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final timetableProv = context.read<TeacherTimetableProvider>();
      final classProv = context.read<MyClassProvider>();
      final attProv = context.read<AttendanceProvider>();
      final hasData =
          (timetableProv.allPeriods.isNotEmpty ||
              classProv.classes.isNotEmpty) &&
          (attProv.classAssignments.isNotEmpty ||
              attProv.subjectAssignments.isNotEmpty);
      if (AppBootstrapperService.hasBootstrapped && hasData) return;
      _fetchDashboardData(silent: true);
    });
  }

  Future<void> _fetchDashboardData({bool silent = false}) async {
    if (!mounted) return;
    final timetableProv = context.read<TeacherTimetableProvider>();
    timetableProv.fetchTimetable(silent: silent);
    context.read<AttendanceProvider>().fetchAssignments(silent: silent);
    context.read<HomeworkProvider>().fetchAssignments(silent: silent);
    context.read<LeaveProvider>().loadPendingCounts();

    final classProv = context.read<MyClassProvider>();
    await classProv.loadClasses(silent: silent);
    if (!mounted) return;
    if (classProv.classes.isNotEmpty && classProv.currentLessonPlan == null) {
      final active = timetableProv.currentClass ?? timetableProv.nextClass;
      MyClassModel? targetClass;
      if (active != null) {
        for (final c in classProv.classes) {
          if (c.id == active.teacherAssignmentId ||
              (c.className == active.className &&
                  (c.subject.toLowerCase() ==
                          active.displaySubject.toLowerCase() ||
                      (active.subjectName != null &&
                          c.subject.toLowerCase() ==
                              active.subjectName!.toLowerCase())))) {
            targetClass = c;
            break;
          }
        }
      }
      targetClass ??= classProv.classes.first;
      classProv.loadLessonPlan(targetClass.id);
    }
  }

  String _getTimeGreeting() {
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
    final leaveProvider = context.watch<LeaveProvider>();
    final teacherName = profile?.fullName.isNotEmpty == true
        ? profile!.fullName
        : 'Teacher';
    final greetingTitle = '${_getTimeGreeting()}, $teacherName';
    final canViewTeachers = auth.hasPermission(AppPermissions.teachersView);
    final canManageAtt = auth.hasPermission(AppPermissions.attendanceManage);
    final hasLeadershipTools = canViewTeachers || canManageAtt;

    return RefreshIndicator(
      onRefresh: _fetchDashboardData,
      color: AppColors.deepForest,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardGreeting(
              title: greetingTitle,
              subtitle: hasLeadershipTools
                  ? '${auth.displayPosition} • Schedule & campus oversight'
                  : "Today's schedule & class progress",
            ),
            if (hasLeadershipTools) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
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
                            color: AppColors.deepForest.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            auth.displayPosition.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Leadership Controls',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (canViewTeachers)
                          Expanded(
                            child: _LeadershipActionChip(
                              icon: Icons.badge_outlined,
                              label: 'Teachers & Staff',
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRouter.adminTeachers,
                              ),
                            ),
                          ),
                        if (canViewTeachers && canManageAtt)
                          const SizedBox(width: 8),
                        if (canManageAtt)
                          Expanded(
                            child: _LeadershipActionChip(
                              icon: Icons.fact_check_outlined,
                              label: 'Campus Attendance',
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRouter.adminAttendance,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (leaveProvider.pendingClassCount > 0) ...[
              const SizedBox(height: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LeaveHistoryScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.tealDark),
                          ),
                          child: const Icon(
                            Icons.assignment_ind_outlined,
                            color: AppColors.tealDark,
                            size: 15,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${leaveProvider.pendingClassCount} Student Leave Request(s) Pending',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                        const Text(
                          'Review →',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.tealDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(child: _AttendanceCard()),
                  SizedBox(width: 8),
                  Expanded(child: _UpcomingHomeworkCard()),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const _NextToTeachCard(),
            const SizedBox(height: 8),
            const _ClassProgressCard(),
            const SizedBox(height: 8),
            DashboardCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const DashboardSectionTitle(title: 'Quick Actions'),
                      GestureDetector(
                        onTap: () => Scaffold.of(context).openEndDrawer(),
                        child: const Text(
                          'More Tools →',
                          style: TextStyle(
                            color: AppColors.tealDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRouter.examModule,
                          ),
                          behavior: HitTestBehavior.opaque,
                          child: _buildQuickAction(
                            Icons.assignment_turned_in_outlined,
                            'Exams',
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRouter.teacherTimetable,
                          ),
                          behavior: HitTestBehavior.opaque,
                          child: _buildQuickAction(
                            Icons.calendar_month_outlined,
                            'Timetable',
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRouter.syllabusOverview,
                          ),
                          behavior: HitTestBehavior.opaque,
                          child: _buildQuickAction(
                            Icons.menu_book_outlined,
                            'Syllabus',
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LeaveHistoryScreen(),
                            ),
                          ),
                          behavior: HitTestBehavior.opaque,
                          child: _buildQuickAction(
                            Icons.event_available_outlined,
                            'Leave',
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            final userId = profile?.id ?? '';
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MeetingsListScreen(
                                  userId: userId,
                                  canSchedule: true,
                                ),
                              ),
                            );
                          },
                          behavior: HitTestBehavior.opaque,
                          child: _buildQuickAction(
                            Icons.groups_outlined,
                            'Meetings',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label) {
    return Column(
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
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard();

  @override
  Widget build(BuildContext context) {
    final attProvider = context.watch<AttendanceProvider>();
    final assignment = attProvider.selectedAssignment;

    final className = assignment != null
        ? '${assignment.className}${assignment.sectionName != null && assignment.sectionName!.isNotEmpty ? " - ${assignment.sectionName}" : ""} • ${assignment.subjectName ?? "General"}'
        : 'All Assigned Classes';

    final total = attProvider.totalCount;
    final present = attProvider.presentCount;
    final absent = attProvider.absentCount;
    final lateCount = attProvider.lateCount;

    final percentage = total > 0 ? (present / total) : 0.0;

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.attendance),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Attendance",
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 11,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            className,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          if (attProvider.loadingAssignments && assignment == null)
            const SizedBox(
              height: 56,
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
          else
            Row(
              children: [
                _MiniRing(percentage: total > 0 ? percentage : 0.0),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      _StatRow(
                        'Present',
                        total > 0 ? '$present' : '--',
                        AppColors.successGreen,
                      ),
                      const SizedBox(height: 4),
                      _StatRow(
                        'Absent',
                        total > 0 ? '$absent' : '--',
                        AppColors.mustardGold,
                      ),
                      const SizedBox(height: 4),
                      _StatRow(
                        'Late',
                        total > 0 ? '$lateCount' : '--',
                        const Color(0xFFEF4444),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const Spacer(),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.attendance),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                total > 0 && attProvider.unmarkedCount == 0
                    ? 'Update Attendance'
                    : 'Mark Attendance',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingHomeworkCard extends StatelessWidget {
  const _UpcomingHomeworkCard();

  @override
  Widget build(BuildContext context) {
    final hwProvider = context.watch<HomeworkProvider>();
    final upcomingList = hwProvider.assignments
        .where((a) => a.status.toUpperCase() == 'PUBLISHED')
        .toList();
    final firstItem = upcomingList.isNotEmpty ? upcomingList.first : null;

    final title =
        firstItem?.title ??
        (hwProvider.loading ? 'Loading...' : 'No Active Homework');
    final className = firstItem != null
        ? '${firstItem.className} • ${firstItem.subjectName}'
        : 'All homework reviewed';
    final dueDate = firstItem?.dueDate != null
        ? firstItem!.dueDate!.split('T').first
        : 'No due date';
    final submissions = firstItem != null
        ? '${firstItem.submittedCount} / ${firstItem.totalStudents}'
        : '0 / 0';

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.homework),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Upcoming Homework',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 11,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            className,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          _buildHomeworkMeta(
            Icons.calendar_month_outlined,
            'Due Date',
            dueDate,
          ),
          const SizedBox(height: 5),
          _buildHomeworkMeta(
            Icons.assignment_turned_in_outlined,
            'Submissions',
            submissions,
          ),
          const Spacer(),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, AppRouter.homework),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.deepForest,
                side: const BorderSide(color: AppColors.deepForest, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'View Homework',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeworkMeta(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.tealDark, size: 15),
        const SizedBox(width: 6),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniRing extends StatelessWidget {
  const _MiniRing({required this.percentage});

  final double percentage;

  @override
  Widget build(BuildContext context) {
    const caption = 'Present';
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(
              value: percentage.clamp(0.0, 1.0),
              strokeWidth: 5.5,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.successGreen,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(percentage * 100).toInt()}%',
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                caption,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value, this.dotColor);

  final String label;
  final String value;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _NextToTeachCard extends StatelessWidget {
  const _NextToTeachCard();

  @override
  Widget build(BuildContext context) {
    final timetableProvider = context.watch<TeacherTimetableProvider>();

    final currentClass = timetableProvider.currentClass;
    final nextClass = timetableProvider.nextClass;
    final activePeriod = currentClass ?? nextClass;
    final isNow = currentClass != null;

    final todaysPeriods = timetableProvider.todaysPeriods;
    final totalToday = todaysPeriods.length;

    final badgeLabel = isNow
        ? 'NOW'
        : (activePeriod != null ? 'NEXT UP' : 'TODAY');
    final badgeColor = isNow ? AppColors.successGreen : const Color(0xFF2563EB);

    TeacherTimetablePeriodModel? upcomingLater;
    if (activePeriod != null && todaysPeriods.isNotEmpty) {
      final idx = todaysPeriods.indexOf(activePeriod);
      if (idx >= 0 && idx + 1 < todaysPeriods.length) {
        upcomingLater = todaysPeriods[idx + 1];
      }
    }

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.teacherTimetable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isNow ? 'Teaching Now' : 'Next to Teach',
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (activePeriod != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: badgeColor),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const Text(
                'Timetable →',
                style: TextStyle(
                  color: AppColors.tealDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (timetableProvider.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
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
          else if (activePeriod != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8.5,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.border),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isNow ? Icons.play_arrow_rounded : Icons.schedule_rounded,
                      color: badgeColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${activePeriod.displaySubject} • ${activePeriod.fullClassName}',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${activePeriod.formattedTimeRange}${activePeriod.displayRoom.isNotEmpty ? " • Room ${activePeriod.displayRoom}" : ""}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.event_note_rounded,
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      totalToday > 0
                          ? '$totalToday classes today'
                          : 'Today\'s routine active',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (upcomingLater != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Then: ${upcomingLater.displaySubject} (${upcomingLater.startTime.replaceAll(RegExp(r':00(?=[ -]|$)'), '')})',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.tealDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ] else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.successGreen,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      totalToday > 0
                          ? 'All $totalToday classes completed for today'
                          : 'No teaching periods scheduled today',
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ClassProgressCard extends StatelessWidget {
  const _ClassProgressCard();

  void _showClassSelector(
    BuildContext context,
    List<MyClassModel> classes,
    String? currentSelectedId,
    MyClassProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Select Class Syllabus',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Switch between your assigned subjects to view live progress',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: classes.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final c = classes[index];
                      final isSelected = c.id == currentSelectedId;

                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        leading: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.deepForest
                                  : AppColors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.menu_book_rounded,
                            size: 18,
                            color: isSelected
                                ? AppColors.deepForest
                                : AppColors.textMuted,
                          ),
                        ),
                        title: Text(
                          '${c.fullClassName} • ${c.subject}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: AppColors.deepForest,
                          ),
                        ),
                        subtitle: Builder(
                          builder: (context) {
                            final details = <String>[];
                            if (c.studentCount > 0) {
                              details.add('${c.studentCount} Students');
                            }
                            if (c.timeSlot.isNotEmpty) {
                              details.add(
                                c.timeSlot.replaceAll(
                                  RegExp(r':00(?=[ -]|$)'),
                                  '',
                                ),
                              );
                            }
                            if (c.room.isNotEmpty) {
                              details.add('Room ${c.room}');
                            }
                            return Text(
                              details.isNotEmpty
                                  ? details.join(' • ')
                                  : 'Assigned',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            );
                          },
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle,
                                size: 18,
                                color: AppColors.deepForest,
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          provider.setSelectedClassId(c.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final myClassProvider = context.watch<MyClassProvider>();
    final attProvider = context.watch<AttendanceProvider>();

    final classes = myClassProvider.classes;

    // Selected class for syllabus tracking
    MyClassModel? selectedClass;
    if (classes.isNotEmpty) {
      if (myClassProvider.selectedClassId != null) {
        try {
          selectedClass = classes.firstWhere(
            (c) => c.id == myClassProvider.selectedClassId,
          );
        } catch (_) {
          selectedClass = classes.first;
        }
      } else {
        selectedClass = classes.first;
      }
    }

    // Auto-load plan for selectedClass once per class selection
    if (selectedClass != null &&
        myClassProvider.selectedClassId != selectedClass.id &&
        myClassProvider.currentLessonPlan == null &&
        !myClassProvider.isLoadingLessonPlan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        myClassProvider.loadLessonPlan(selectedClass!.id);
      });
    }

    final studentCount =
        (selectedClass != null && selectedClass.studentCount > 0)
        ? selectedClass.studentCount
        : attProvider.totalCount;

    final lessonPlan = myClassProvider.currentLessonPlan;
    final totalTopics = lessonPlan?.totalTopicsCount ?? 0;
    final completedTopics = lessonPlan?.completedTopicsCount ?? 0;
    final chaptersCount = lessonPlan?.chapters.length ?? 0;

    double syllabusProgress = 0.0;
    String syllabusPercentText = '0%';
    String topicsProgressText = '0 Topics';

    if (lessonPlan != null && totalTopics > 0) {
      syllabusProgress = lessonPlan.overallProgress;
      syllabusPercentText = '${(syllabusProgress * 100).toInt()}%';
      topicsProgressText = '$completedTopics / $totalTopics Topics';
    } else if (chaptersCount > 0) {
      topicsProgressText = '$chaptersCount Chapters';
    }

    // Active chapter & Next uncompleted topic to teach
    LessonPlanChapterModel? activeChapter;
    LessonPlanTopicModel? nextTopic;
    if (lessonPlan != null && lessonPlan.chapters.isNotEmpty) {
      for (final ch in lessonPlan.chapters) {
        for (final top in ch.topics) {
          if (!top.isCompleted) {
            activeChapter = ch;
            nextTopic = top;
            break;
          }
        }
        if (nextTopic != null) break;
      }
      activeChapter ??= lessonPlan.chapters.first;
    }

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Syllabus & Curriculum',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRouter.syllabusOverview),
                child: const Text(
                  'All Syllabus →',
                  style: TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Interactive Subject & Class Picker
          if (classes.isNotEmpty)
            InkWell(
              onTap: () => _showClassSelector(
                context,
                classes,
                selectedClass?.id,
                myClassProvider,
              ),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7.5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      size: 14,
                      color: AppColors.tealDark,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        selectedClass != null
                            ? '${selectedClass.fullClassName} • ${selectedClass.subject}'
                            : 'Select Class',
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            )
          else
            const Text(
              'No classes assigned',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          const SizedBox(height: 10),

          if (myClassProvider.isLoadingLessonPlan && lessonPlan == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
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
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      syllabusPercentText,
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Curriculum Covered',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        topicsProgressText,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (chaptersCount > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '$chaptersCount Chapters',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    if (studentCount > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '$studentCount Students',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: syllabusProgress.clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(
                  syllabusProgress >= 1.0
                      ? AppColors.successGreen
                      : AppColors.tealDark,
                ),
              ),
            ),
            if (activeChapter != null) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  if (selectedClass != null) {
                    Navigator.pushNamed(
                      context,
                      AppRouter.classChapters,
                      arguments: selectedClass,
                    );
                  }
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8.5),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.folder_outlined,
                            size: 13,
                            color: AppColors.tealDark,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Chapter: ${activeChapter.title}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${activeChapter.completedTopicsCount}/${activeChapter.topics.length} done',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      if (nextTopic != null) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.play_circle_fill_rounded,
                              size: 13,
                              color: AppColors.deepForest,
                            ),
                            const SizedBox(width: 5),
                            const Text(
                              'Next Topic: ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForest,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                nextTopic.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.deepForest,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 10,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ] else if (chaptersCount == 0 &&
                !myClassProvider.isLoadingLessonPlan) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  if (selectedClass != null) {
                    Navigator.pushNamed(
                      context,
                      AppRouter.classChapters,
                      arguments: selectedClass,
                    );
                  }
                },
                child: Row(
                  children: const [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      size: 13,
                      color: AppColors.tealDark,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'No chapters found. Tap to add syllabus chapters →',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.tealDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LeadershipActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _LeadershipActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: AppColors.deepForest),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForest,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
