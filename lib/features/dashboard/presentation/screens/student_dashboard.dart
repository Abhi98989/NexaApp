import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/app_bootstrapper_service.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/dashboard_widgets.dart';
import '../../../profile/provider/profile_provider.dart';
import '../../../attendance/provider/student_attendance_provider.dart';
import '../../../fees/provider/student_fee_provider.dart';
import '../../../homework/provider/student_assignment_provider.dart';
import '../../../timetable/provider/student_timetable_provider.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final attProv = context.read<StudentAttendanceProvider>();
      final feeProv = context.read<StudentFeeProvider>();
      if (attProv.data == null) {
        attProv.fetchAttendance(silent: false);
      }
      if (feeProv.feesData == null) {
        feeProv.fetchFees(silent: false);
      }
      if (!AppBootstrapperService.hasBootstrapped) {
        _refreshData(silent: true);
      }
    });
  }

  Future<void> _refreshData({bool silent = false}) async {
    if (!mounted) return;
    context.read<ProfileProvider>().fetchProfile(silent: silent);
    context.read<StudentAttendanceProvider>().fetchAttendance(silent: silent);
    context.read<StudentFeeProvider>().fetchFees(silent: silent);
    context.read<StudentAssignmentProvider>().fetchAssignments(silent: silent);
    context.read<StudentTimetableProvider>().fetchTimetable(silent: silent);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final profile = context.watch<ProfileProvider>().profile;
    final studentName = profile?.fullName.isNotEmpty == true
        ? profile!.fullName.split(' ').first
        : 'Student';

    final classSubtitle =
        profile?.department != null && profile!.department!.isNotEmpty
        ? profile.department!
        : 'Daily schedule & coursework';

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.deepForest,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardGreeting(
              title: 'Hello, $studentName',
              subtitle: classSubtitle,
            ),
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(child: _AttendanceCard()),
                  SizedBox(width: 8),
                  Expanded(child: _NextClassCard()),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const _FeesDashboardCard(),
            const SizedBox(height: 8),
            const _ActiveHomeworkCard(),
            const SizedBox(height: 8),
            const _StudentQuickActionsCard(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _StudentQuickActionsCard extends StatelessWidget {
  const _StudentQuickActionsCard();

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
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
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.studentExams),
                  behavior: HitTestBehavior.opaque,
                  child: _buildQuickActionItem(Icons.school_outlined, 'Exams'),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.studyPlanner),
                  behavior: HitTestBehavior.opaque,
                  child: _buildQuickActionItem(
                    Icons.note_alt_outlined,
                    'Planner',
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.resources),
                  behavior: HitTestBehavior.opaque,
                  child: _buildQuickActionItem(
                    Icons.folder_outlined,
                    'Resources',
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRouter.library),
                  behavior: HitTestBehavior.opaque,
                  child: _buildQuickActionItem(
                    Icons.local_library_outlined,
                    'Library',
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, AppRouter.leaveHistory),
                  behavior: HitTestBehavior.opaque,
                  child: _buildQuickActionItem(
                    Icons.event_available_outlined,
                    'Leave',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(IconData icon, String label, {String? badge}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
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
            if (badge != null)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFEF4444)),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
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

class _ActiveHomeworkCard extends StatelessWidget {
  const _ActiveHomeworkCard();

  @override
  Widget build(BuildContext context) {
    final assignmentProvider = context.watch<StudentAssignmentProvider>();
    final todoAssignments = assignmentProvider.assignments
        .where((a) => !a.isSubmitted)
        .toList();
    final activeHomework = todoAssignments.isNotEmpty
        ? todoAssignments.first
        : null;

    final totalAssignments = assignmentProvider.totalCount;
    final submittedCount =
        assignmentProvider.submittedCount + assignmentProvider.gradedCount;
    final progress = totalAssignments > 0
        ? (submittedCount / totalAssignments)
        : 1.0;
    final dueDateText = activeHomework?.dueDate != null
        ? activeHomework!.dueDate!.split('T').first
        : 'No due date';

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.studentAssignments),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Homework & Tasks',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRouter.studentAssignments),
                child: const Text(
                  'View All →',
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
          if (assignmentProvider.loading)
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
          else if (activeHomework != null)
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_rounded,
                    color: AppColors.tealDark,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeHomework.title,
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
                        '${activeHomework.subjectName} • ${activeHomework.teacherName}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Due: $dueDateText',
                            style: const TextStyle(
                              color: AppColors.mustardGold,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}% Done',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.successGreen,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'All homework completed',
                      style: TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.tealDark,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.studentAssignments),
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
                activeHomework != null ? 'Submit Homework' : 'View Assignments',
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

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentAttendanceProvider>();
    final summary = provider.summary;
    final pct = summary.totalClasses > 0 ? (summary.percentage / 100.0) : 0.0;
    final present = summary.totalClasses > 0 ? '${summary.present}' : '--';
    final absent = summary.totalClasses > 0 ? '${summary.absent}' : '--';
    final lateCount = summary.totalClasses > 0 ? '${summary.late}' : '--';

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.studentAttendance),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Attendance',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 11,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (provider.loading)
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
                _MiniRing(percentage: pct.clamp(0.0, 1.0), caption: 'Present'),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      _StatRow('Present', present, AppColors.successGreen),
                      const SizedBox(height: 4),
                      _StatRow('Absent', absent, AppColors.mustardGold),
                      const SizedBox(height: 4),
                      _StatRow('Late', lateCount, const Color(0xFFEF4444)),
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
                  Navigator.pushNamed(context, AppRouter.studentAttendance),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'View Attendance',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextClassCard extends StatelessWidget {
  const _NextClassCard();

  @override
  Widget build(BuildContext context) {
    final timetableProvider = context.watch<StudentTimetableProvider>();
    final currentClass = timetableProvider.currentClass;
    final nextClass = timetableProvider.nextClass;
    final activeClass =
        currentClass ??
        nextClass ??
        (timetableProvider.todaysPeriods.isNotEmpty
            ? timetableProvider.todaysPeriods.first
            : null);

    final isLive = currentClass != null;
    final badgeLabel = isLive
        ? 'LIVE'
        : (activeClass != null ? 'NEXT UP' : 'TODAY');
    final badgeColor = isLive ? AppColors.successGreen : AppColors.tealDark;

    final subjectTitle = activeClass?.displaySubject ?? 'No Class Today';
    final timeStr = activeClass != null
        ? activeClass.formattedTimeRange
        : 'All periods clear';
    final roomStr = activeClass != null && activeClass.displayRoom.isNotEmpty
        ? 'Room: ${activeClass.displayRoom}'
        : '';

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.studentTimetable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Next Class',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: AppColors.textMuted.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (timetableProvider.isLoading)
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    isLive ? Icons.play_arrow_rounded : Icons.schedule_rounded,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subjectTitle,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeStr,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (roomStr.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          roomStr,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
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
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.studentTimetable),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.deepForest,
                side: const BorderSide(color: AppColors.deepForest, width: 1.2),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'View Timetable',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRing extends StatelessWidget {
  const _MiniRing({required this.percentage, required this.caption});

  final double percentage;
  final String caption;

  @override
  Widget build(BuildContext context) {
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
              Text(
                caption,
                style: const TextStyle(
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

class _FeesDashboardCard extends StatelessWidget {
  const _FeesDashboardCard();

  static String _formatCurrency(double amount) {
    return 'Rs. ${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentFeeProvider>();
    final summary = provider.summary;
    final balance = summary.balance;
    final isDue = balance > 0;

    return DashboardCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.pushNamed(context, AppRouter.studentFees),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Fees & Billing',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDue
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF059669),
                  ),
                ),
                child: Text(
                  isDue ? 'OUTSTANDING DUE' : 'BALANCE CLEARED',
                  style: TextStyle(
                    color: isDue
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF059669),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildFeeColumn(
                  'Remaining Due',
                  _formatCurrency(balance.abs()),
                  color: isDue ? const Color(0xFFDC2626) : AppColors.deepForest,
                ),
              ),
              Expanded(
                child: _buildFeeColumn(
                  'Total Billed',
                  _formatCurrency(summary.totalBilled),
                ),
              ),
              Expanded(
                child: _buildFeeColumn(
                  'Total Paid',
                  _formatCurrency(summary.totalPaid),
                  color: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.studentFees),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.deepForest,
                side: const BorderSide(color: AppColors.deepForest, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'View Invoices & Receipts',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildFeeColumn(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColors.deepForest,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
