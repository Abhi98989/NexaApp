import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';
import 'exam_review_submit_screen.dart';

class ExamDashboardScreen extends StatefulWidget {
  final int initialTabIndex;
  const ExamDashboardScreen({super.key, this.initialTabIndex = 0});

  @override
  State<ExamDashboardScreen> createState() => _ExamDashboardScreenState();
}

class _ExamDashboardScreenState extends State<ExamDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Filters for Routine Tab
  String _routineTermFilter = '';
  String _routineClassFilter = '';
  String _routineSectionFilter = '';

  // Filters for Marks Entry Tab
  String _marksTermFilter = '';
  String? _selectedExamRegisterId;
  String _searchStudentQuery = '';

  // Filter for Duties Tab
  String _dutiesTermFilter = '';
  String _dutyStatusFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<ExamProvider>();
      await provider.fetchExams();
      if (!mounted) return;
      final assigned = provider.assignedExams;
      if (assigned.isNotEmpty && _selectedExamRegisterId == null) {
        final initial = assigned.firstWhere(
          (r) => !r.marksLocked,
          orElse: () => assigned.first,
        );
        setState(() {
          _selectedExamRegisterId = initial.id;
        });
        provider.loadMarksEntryStudents(initial.id);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Exam Workspace',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.deepForest),
            onPressed: () {
              provider.fetchExams(examId: _selectedExamRegisterId);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              Container(
                height: 40,
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textMuted,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppColors.deepForest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: [
                    _buildTabItem('Dashboard', icon: Icons.dashboard_outlined),
                    _buildTabItem(
                      'Exam Routine',
                      icon: Icons.calendar_month_outlined,
                      badge: provider.examRoutines.isNotEmpty
                          ? '${provider.examRoutines.length}'
                          : null,
                    ),
                    _buildTabItem(
                      'Marks Entry',
                      icon: Icons.edit_note_rounded,
                      badge: provider.pendingExamsCount > 0
                          ? '${provider.pendingExamsCount}'
                          : null,
                    ),
                    _buildTabItem(
                      'My Duties',
                      icon: Icons.shield_outlined,
                      badge:
                          provider.duties
                              .where((d) => !d.isCompleted)
                              .isNotEmpty
                          ? '${provider.duties.where((d) => !d.isCompleted).length}'
                          : null,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.border),
            ],
          ),
        ),
      ),
      body:
          provider.isLoading &&
              provider.examRoutines.isEmpty &&
              provider.assignedExams.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepForest),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDashboardTab(provider),
                _buildRoutineTab(provider),
                _buildMarksEntryTab(provider),
                _buildDutiesTab(provider),
              ],
            ),
    );
  }

  Widget _buildTabItem(String title, {String? badge, IconData? icon}) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14), const SizedBox(width: 5)],
          Text(title),
          if (badge != null) ...[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.amber.shade800,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: DASHBOARD
  // ==========================================
  Widget _buildDashboardTab(ExamProvider provider) {
    return RefreshIndicator(
      onRefresh: () => provider.fetchExams(),
      color: AppColors.deepForest,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 5 Top KPI Cards
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMetricCard(
                    title: 'Upcoming Exams',
                    count:
                        '${provider.stats.routines > 0 ? provider.stats.routines : provider.examRoutines.length}',
                    subtext: 'Published routine',
                    icon: Icons.calendar_month_outlined,
                    iconBgColor: const Color(0xFFE6F4EA),
                    iconColor: const Color(0xFF137333),
                    onTap: () => _tabController.animateTo(1),
                  ),
                  const SizedBox(width: 10),
                  _buildMetricCard(
                    title: 'Invigilation Duties',
                    count:
                        '${provider.duties.where((d) => !d.isCompleted).length}',
                    subtext: 'Currently assigned',
                    icon: Icons.shield_outlined,
                    iconBgColor: const Color(0xFFE8F0FE),
                    iconColor: const Color(0xFF1A73E8),
                    onTap: () => _tabController.animateTo(3),
                  ),
                  const SizedBox(width: 10),
                  _buildMetricCard(
                    title: 'Marks Pending',
                    count: '${provider.pendingExamsCount}',
                    subtext: 'Registers remaining',
                    icon: Icons.assignment_late_outlined,
                    iconBgColor: const Color(0xFFFEF7E0),
                    iconColor: const Color(0xFFB06000),
                    onTap: () => _tabController.animateTo(2),
                  ),
                  const SizedBox(width: 10),
                  _buildMetricCard(
                    title: 'Marks Submitted',
                    count: '${provider.marksSubmittedCount}',
                    subtext: 'Registers done',
                    icon: Icons.check_circle_outline,
                    iconBgColor: const Color(0xFFE0F2F1),
                    iconColor: AppColors.tealDark,
                    onTap: () => _tabController.animateTo(2),
                  ),
                  const SizedBox(width: 10),
                  _buildMetricCard(
                    title: 'Mark Registers',
                    count: '${provider.assignedExams.length}',
                    subtext: 'Assigned subjects',
                    icon: Icons.folder_open_outlined,
                    iconBgColor: const Color(0xFFF3E8FD),
                    iconColor: const Color(0xFF8430CE),
                    onTap: () => _tabController.animateTo(2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Current Exam Routine Snippet
            Container(
              padding: const EdgeInsets.all(14),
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
                        'Current Exam Routine',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      InkWell(
                        onTap: () => _tabController.animateTo(1),
                        child: const Text(
                          'View full routine',
                          style: TextStyle(
                            color: AppColors.tealDark,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (provider.examRoutines.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'No published exam routine.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                  else
                    ...provider.examRoutines
                        .take(3)
                        .map((r) => _buildRoutineItemRow(r)),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // My Invigilation Duties Snippet
            Container(
              padding: const EdgeInsets.all(14),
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
                        'My Invigilation Duties',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      InkWell(
                        onTap: () => _tabController.animateTo(3),
                        child: const Text(
                          'View all duties',
                          style: TextStyle(
                            color: AppColors.tealDark,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (provider.duties.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'No assigned invigilation duties.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                  else
                    ...provider.duties
                        .take(3)
                        .map((d) => _buildDutyItemRow(d, provider)),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String count,
    required String subtext,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 145,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                Text(
                  count,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtext,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutineItemRow(ExamRoutineModel routine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.deepForest.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('dd').format(routine.date),
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(routine.date),
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tealDark.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    routine.bsShort,
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 7.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  routine.subjectName,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${routine.displayClass} • ${routine.timeRange}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  routine.formattedDualDate,
                  style: const TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Room ${routine.room}',
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDutyItemRow(InvigilationDutyModel duty, ExamProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        duty.formattedDualDate,
                        style: const TextStyle(
                          color: AppColors.tealDark,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: duty.isCompleted
                            ? Colors.green.shade50
                            : const Color(0xFFE8F0FE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        duty.isCompleted ? 'COMPLETED' : 'INVIGILATOR',
                        style: TextStyle(
                          color: duty.isCompleted
                              ? Colors.green.shade800
                              : const Color(0xFF1A73E8),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${duty.displayClass} • ${duty.subjectName}',
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Room ${duty.room} • ${duty.timeRange}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          if (!duty.isCompleted)
            ElevatedButton(
              onPressed: () => provider.completeDuty(duty.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Complete',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 2: ROUTINE
  // ==========================================
  Widget _buildRoutineTab(ExamProvider provider) {
    final terms = provider.terms;
    final routines = provider.examRoutines;

    final classes = {'', ...routines.map((r) => r.className)}.toList();
    final sections = {
      '',
      ...routines
          .where(
            (r) =>
                _routineClassFilter.isEmpty ||
                r.className == _routineClassFilter,
          )
          .map((r) => r.sectionName ?? '')
          .where((s) => s.isNotEmpty),
    }.toList();

    final selectedTermObj = terms.firstWhere(
      (t) => t.id == _routineTermFilter,
      orElse: () => const TermItem(id: '', name: '', isLocked: false),
    );
    final isTermLocked =
        _routineTermFilter.isNotEmpty && selectedTermObj.isLocked;

    final filtered = routines.where((r) {
      if (_routineTermFilter.isNotEmpty && r.examTermId != _routineTermFilter) {
        return false;
      }
      if (_routineClassFilter.isNotEmpty &&
          r.className != _routineClassFilter) {
        return false;
      }
      if (_routineSectionFilter.isNotEmpty &&
          (r.sectionName ?? '') != _routineSectionFilter) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Filter Controls matching web
        Container(
          padding: const EdgeInsets.all(12),
          color: AppColors.white,
          child: Column(
            children: [
              Row(
                children: [
                  // Terminal Filter
                  Expanded(
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _routineTermFilter,
                          isExpanded: true,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: '',
                              child: Text('All / Current Terminals'),
                            ),
                            ...terms.map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Row(
                                  children: [
                                    if (t.isLocked)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 4),
                                        child: Icon(
                                          Icons.lock,
                                          size: 12,
                                          color: Colors.orange,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        t.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _routineTermFilter = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Class Filter
                  Expanded(
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _routineClassFilter,
                          isExpanded: true,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          items: classes.map((c) {
                            return DropdownMenuItem(
                              value: c,
                              child: Text(c.isEmpty ? 'All Classes' : c),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _routineClassFilter = val;
                                _routineSectionFilter = '';
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Section Filter
                  Expanded(
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _routineSectionFilter,
                          isExpanded: true,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          items: sections.map((s) {
                            return DropdownMenuItem(
                              value: s,
                              child: Text(s.isEmpty ? 'All Sec' : 'Sec $s'),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _routineSectionFilter = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Locked Notice if terminal is locked
        if (isTermLocked)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFE082)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: Color(0xFFF57C00),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'The school administrator has locked this terminal. The routine below is for reference only.',
                    style: TextStyle(
                      color: Color(0xFFE65100),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'No exam routine published for the selected filters.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final r = filtered[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.deepForest.withValues(
                                alpha: 0.06,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  DateFormat('dd').format(r.date),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM (EEE)').format(r.date),
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tealDark.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    r.bsShort,
                                    style: const TextStyle(
                                      color: AppColors.tealDark,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        r.subjectName,
                                        style: const TextStyle(
                                          color: AppColors.deepForest,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        'Room ${r.room}',
                                        style: const TextStyle(
                                          color: AppColors.deepForest,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${r.displayClass} • ${r.timeRange}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.formattedDualDate,
                                  style: const TextStyle(
                                    color: AppColors.tealDark,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (r.termName != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    r.termName!,
                                    style: const TextStyle(
                                      color: AppColors.tealDark,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 3: MARKS ENTRY
  // ==========================================
  Widget _buildMarksEntryTab(ExamProvider provider) {
    final terms = provider.terms;
    final allRegisters = provider.assignedExams;

    // Filter registers by selected terminal dropdown
    final filteredRegisters = _marksTermFilter.isEmpty
        ? allRegisters
        : allRegisters.where((r) => r.examTermId == _marksTermFilter).toList();

    if (allRegisters.isEmpty) {
      return const Center(
        child: Text(
          'No mark registers assigned to you.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    final effectiveExamId =
        filteredRegisters.any((e) => e.id == _selectedExamRegisterId)
        ? _selectedExamRegisterId
        : (filteredRegisters.isNotEmpty ? filteredRegisters.first.id : null);

    final selectedExam = allRegisters.firstWhere(
      (e) => e.id == effectiveExamId,
      orElse: () => allRegisters.first,
    );

    // Lock check matching web logic
    final isLocked =
        selectedExam.marksLocked || selectedExam.publishedCount > 0;
    final allStudents = provider.marksEntryStudents;

    // Theory & Practical configuration checks
    final double? theoryMax = selectedExam.theoryMarks;
    final double? practicalMax = selectedExam.practicalMarks;
    final bool hasTheory = theoryMax != null && theoryMax > 0;
    final bool hasPractical = practicalMax != null && practicalMax > 0;
    final bool hasBoth = hasTheory && hasPractical;

    final filteredStudents = _searchStudentQuery.isEmpty
        ? allStudents
        : allStudents
              .where(
                (s) =>
                    s.name.toLowerCase().contains(
                      _searchStudentQuery.toLowerCase(),
                    ) ||
                    s.rollNo.contains(_searchStudentQuery) ||
                    (s.admissionNumber != null &&
                        s.admissionNumber!.toLowerCase().contains(
                          _searchStudentQuery.toLowerCase(),
                        )),
              )
              .toList();

    return Column(
      children: [
        // Controls: Terminal Selector + Exam Register Selector
        Container(
          padding: const EdgeInsets.all(12),
          color: AppColors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Terminal Selector
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Terminal',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _marksTermFilter,
                              isExpanded: true,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: '',
                                  child: Text('All / Current Terminals'),
                                ),
                                ...terms.map(
                                  (t) => DropdownMenuItem(
                                    value: t.id,
                                    child: Row(
                                      children: [
                                        if (t.isLocked)
                                          const Padding(
                                            padding: EdgeInsets.only(right: 4),
                                            child: Icon(
                                              Icons.lock,
                                              size: 12,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        Expanded(
                                          child: Text(
                                            t.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _marksTermFilter = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Exam Register Selector
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Exam Register',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: effectiveExamId,
                              isExpanded: true,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                              items: filteredRegisters.map((e) {
                                return DropdownMenuItem(
                                  value: e.id,
                                  child: Row(
                                    children: [
                                      if (e.marksLocked)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 4),
                                          child: Icon(
                                            Icons.lock,
                                            size: 12,
                                            color: Colors.red,
                                          ),
                                        ),
                                      Expanded(
                                        child: Text(
                                          '${e.displayClass} - ${e.subjectName}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedExamRegisterId = val;
                                  });
                                  provider.loadMarksEntryStudents(val);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Meta specs pill: Theory, Practical, Full, Pass (only showing configured components)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (hasTheory) ...[
                      _buildSpecChip('Theory: ${theoryMax.toInt()}'),
                      const SizedBox(width: 6),
                    ],
                    if (hasPractical) ...[
                      _buildSpecChip('Practical: ${practicalMax.toInt()}'),
                      const SizedBox(width: 6),
                    ],
                    _buildSpecChip('Full Marks: ${selectedExam.totalMarks}'),
                    const SizedBox(width: 6),
                    _buildSpecChip('Pass: ${selectedExam.passMarks}'),
                    const SizedBox(width: 6),
                    _buildSpecChip('Class: ${selectedExam.displayClass}'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Lock Banner if locked
        if (isLocked)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline, size: 20, color: Colors.red.shade700),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This terminal is locked',
                        style: TextStyle(
                          color: Colors.red.shade900,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Marks entry for ${selectedExam.examName} has been locked by the school administrator. You can view previous marks but cannot edit or submit.',
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              onChanged: (v) => setState(() => _searchStudentQuery = v.trim()),
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Search student name or roll number...',
                hintStyle: TextStyle(fontSize: 11, color: AppColors.textMuted),
                prefixIcon: Icon(
                  Icons.search,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                prefixIconConstraints: BoxConstraints(minWidth: 26),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ),

        // Table Header
        Container(
          color: const Color(0xFFEDF2EE),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                child: Text(
                  'Roll',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                ),
              ),
              const Expanded(
                flex: 3,
                child: Text(
                  'Student',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                ),
              ),
              if (hasBoth) ...[
                Expanded(
                  flex: 2,
                  child: Text(
                    'Theory (${theoryMax.toInt()})',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Prac (${practicalMax.toInt()})',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(
                  width: 36,
                  child: Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else if (hasTheory) ...[
                Expanded(
                  flex: 2,
                  child: Text(
                    'Theory (${theoryMax.toInt()})',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else if (hasPractical) ...[
                Expanded(
                  flex: 2,
                  child: Text(
                    'Practical (${practicalMax.toInt()})',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else ...[
                Expanded(
                  flex: 2,
                  child: Text(
                    'Marks (${selectedExam.totalMarks})',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(
                width: 36,
                child: Text(
                  'Att',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(
                width: 34,
                child: Text(
                  'Grade',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepForest,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),

        // Student Roster List
        Expanded(
          child: filteredStudents.isEmpty
              ? const Center(
                  child: Text(
                    'No students found for this register.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  itemCount: filteredStudents.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: AppColors.border),
                  itemBuilder: (context, index) {
                    final s = filteredStudents[index];
                    return Container(
                      color: s.isAbsent
                          ? Colors.red.shade50.withValues(alpha: 0.3)
                          : AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              s.rollNo,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.name,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.deepForest,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (s.admissionNumber != null)
                                  Text(
                                    s.admissionNumber!,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (hasBoth) ...[
                            // Theory Input
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 32,
                                child: TextFormField(
                                  key: ValueKey('th_${s.id}_${s.theoryMarks}'),
                                  initialValue: s.isAbsent
                                      ? ''
                                      : (s.theoryMarks?.toString() ?? ''),
                                  enabled: !isLocked && !s.isAbsent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: s.isAbsent
                                        ? '-'
                                        : '0-${theoryMax.toInt()}',
                                    hintStyle: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    filled: true,
                                    fillColor: isLocked || s.isAbsent
                                        ? Colors.grey.shade100
                                        : Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                        color: s.theoryMarks != null
                                            ? AppColors.tealDark
                                            : AppColors.border,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final th = double.tryParse(val);
                                    provider.updateTheoryPracticalMark(
                                      s.id,
                                      th,
                                      s.practicalMarks,
                                      totalMax: selectedExam.totalMarks
                                          .toDouble(),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Practical Input
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 32,
                                child: TextFormField(
                                  key: ValueKey(
                                    'pr_${s.id}_${s.practicalMarks}',
                                  ),
                                  initialValue: s.isAbsent
                                      ? ''
                                      : (s.practicalMarks?.toString() ?? ''),
                                  enabled: !isLocked && !s.isAbsent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: s.isAbsent
                                        ? '-'
                                        : '0-${practicalMax.toInt()}',
                                    hintStyle: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    filled: true,
                                    fillColor: isLocked || s.isAbsent
                                        ? Colors.grey.shade100
                                        : Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                        color: s.practicalMarks != null
                                            ? AppColors.tealDark
                                            : AppColors.border,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final pr = double.tryParse(val);
                                    provider.updateTheoryPracticalMark(
                                      s.id,
                                      s.theoryMarks,
                                      pr,
                                      totalMax: selectedExam.totalMarks
                                          .toDouble(),
                                    );
                                  },
                                ),
                              ),
                            ),
                            // Total Display
                            SizedBox(
                              width: 36,
                              child: Center(
                                child: Text(
                                  s.isAbsent
                                      ? '-'
                                      : (s.obtainedMarks != null
                                            ? (s.obtainedMarks! % 1 == 0
                                                  ? s.obtainedMarks!
                                                        .toInt()
                                                        .toString()
                                                  : s.obtainedMarks!
                                                        .toStringAsFixed(1))
                                            : '--'),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ),
                            ),
                          ] else if (hasTheory) ...[
                            // Only Theory Input
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 32,
                                child: TextFormField(
                                  key: ValueKey(
                                    'th_${s.id}_${s.theoryMarks ?? s.obtainedMarks}',
                                  ),
                                  initialValue: s.isAbsent
                                      ? ''
                                      : ((s.theoryMarks ?? s.obtainedMarks)
                                                ?.toString() ??
                                            ''),
                                  enabled: !isLocked && !s.isAbsent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: s.isAbsent
                                        ? '-'
                                        : '0-${theoryMax.toInt()}',
                                    hintStyle: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    filled: true,
                                    fillColor: isLocked || s.isAbsent
                                        ? Colors.grey.shade100
                                        : Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                        color:
                                            s.theoryMarks != null ||
                                                s.obtainedMarks != null
                                            ? AppColors.tealDark
                                            : AppColors.border,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final th = double.tryParse(val);
                                    provider.updateTheoryPracticalMark(
                                      s.id,
                                      th,
                                      null,
                                      totalMax: selectedExam.totalMarks
                                          .toDouble(),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ] else if (hasPractical) ...[
                            // Only Practical Input
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 32,
                                child: TextFormField(
                                  key: ValueKey(
                                    'pr_${s.id}_${s.practicalMarks ?? s.obtainedMarks}',
                                  ),
                                  initialValue: s.isAbsent
                                      ? ''
                                      : ((s.practicalMarks ?? s.obtainedMarks)
                                                ?.toString() ??
                                            ''),
                                  enabled: !isLocked && !s.isAbsent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: s.isAbsent
                                        ? '-'
                                        : '0-${practicalMax.toInt()}',
                                    hintStyle: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    filled: true,
                                    fillColor: isLocked || s.isAbsent
                                        ? Colors.grey.shade100
                                        : Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                        color:
                                            s.practicalMarks != null ||
                                                s.obtainedMarks != null
                                            ? AppColors.tealDark
                                            : AppColors.border,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final pr = double.tryParse(val);
                                    provider.updateTheoryPracticalMark(
                                      s.id,
                                      null,
                                      pr,
                                      totalMax: selectedExam.totalMarks
                                          .toDouble(),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ] else ...[
                            // General Marks Input
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 32,
                                child: TextFormField(
                                  key: ValueKey(
                                    'mark_${s.id}_${s.obtainedMarks}',
                                  ),
                                  initialValue: s.isAbsent
                                      ? ''
                                      : (s.obtainedMarks?.toString() ?? ''),
                                  enabled: !isLocked && !s.isAbsent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: s.isAbsent
                                        ? 'ABS'
                                        : '0-${selectedExam.totalMarks}',
                                    hintStyle: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 4,
                                    ),
                                    filled: true,
                                    fillColor: isLocked || s.isAbsent
                                        ? Colors.grey.shade100
                                        : Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide(
                                        color: s.obtainedMarks != null
                                            ? AppColors.tealDark
                                            : AppColors.border,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final m = double.tryParse(val);
                                    provider.updateMark(
                                      s.id,
                                      m,
                                      totalMax: selectedExam.totalMarks
                                          .toDouble(),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                          SizedBox(
                            width: 36,
                            child: Center(
                              child: InkWell(
                                onTap: isLocked
                                    ? null
                                    : () {
                                        provider.toggleAbsent(s.id);
                                      },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: s.isAbsent
                                        ? Colors.red.shade50
                                        : AppColors.tealDark.withValues(
                                            alpha: 0.12,
                                          ),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: s.isAbsent
                                          ? Colors.red.shade400
                                          : AppColors.tealDark.withValues(
                                              alpha: 0.4,
                                            ),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    s.isAbsent ? 'A' : 'P',
                                    style: TextStyle(
                                      color: s.isAbsent
                                          ? Colors.red.shade700
                                          : AppColors.tealDark,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 34,
                            child: Center(
                              child: Text(
                                s.isAbsent ? 'ABS' : (s.grade ?? '--'),
                                style: TextStyle(
                                  color: s.isAbsent
                                      ? Colors.red
                                      : AppColors.tealDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),

        // Bottom Action Bar
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isLocked || provider.isSaving
                      ? null
                      : () async {
                          final ok = await provider.saveMarks(
                            examId: selectedExam.id,
                            submit: false,
                          );
                          if (mounted) {
                            if (ok) {
                              AppSnackbar.showSuccess(
                                context,
                                'Draft marks saved!',
                              );
                            } else {
                              AppSnackbar.showError(
                                context,
                                'Failed to save marks',
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.save_outlined, size: 15),
                  label: Text(
                    isLocked ? 'Locked' : 'Save Draft',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepForest,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isLocked
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ExamReviewSubmitScreen(exam: selectedExam),
                            ),
                          );
                        },
                  icon: const Icon(Icons.send_rounded, size: 15),
                  label: Text(
                    isLocked ? 'Marks Locked' : 'Submit Marks',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLocked
                        ? Colors.grey.shade400
                        : AppColors.deepForest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.deepForest,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ==========================================
  // TAB 4: MY DUTIES
  // ==========================================
  Widget _buildDutiesTab(ExamProvider provider) {
    final terms = provider.terms;
    final allDuties = provider.duties;

    final termFiltered = _dutiesTermFilter.isEmpty
        ? allDuties
        : allDuties.where((d) => d.examTermId == _dutiesTermFilter).toList();

    final display = _dutyStatusFilter == 'ALL'
        ? termFiltered
        : (_dutyStatusFilter == 'ASSIGNED'
              ? termFiltered.where((d) => !d.isCompleted).toList()
              : termFiltered.where((d) => d.isCompleted).toList());

    final selectedTermObj = terms.firstWhere(
      (t) => t.id == _dutiesTermFilter,
      orElse: () => const TermItem(id: '', name: '', isLocked: false),
    );
    final isTermLocked =
        _dutiesTermFilter.isNotEmpty && selectedTermObj.isLocked;

    return Column(
      children: [
        // Filter Controls: Terminal Dropdown + Status Chips
        Container(
          padding: const EdgeInsets.all(12),
          color: AppColors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _dutiesTermFilter,
                          isExpanded: true,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: '',
                              child: Text('All / Current Terminals'),
                            ),
                            ...terms.map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Row(
                                  children: [
                                    if (t.isLocked)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 4),
                                        child: Icon(
                                          Icons.lock,
                                          size: 12,
                                          color: Colors.orange,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        t.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _dutiesTermFilter = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildDutyFilterChip('ALL', 'All (${termFiltered.length})'),
                  const SizedBox(width: 8),
                  _buildDutyFilterChip(
                    'ASSIGNED',
                    'Assigned (${termFiltered.where((d) => !d.isCompleted).length})',
                  ),
                  const SizedBox(width: 8),
                  _buildDutyFilterChip(
                    'COMPLETED',
                    'Completed (${termFiltered.where((d) => d.isCompleted).length})',
                  ),
                ],
              ),
            ],
          ),
        ),

        // Locked Notice if terminal is locked
        if (isTermLocked)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFE082)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: Color(0xFFF57C00),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'The school administrator has locked this terminal. The duty roster below is for reference only.',
                    style: TextStyle(
                      color: Color(0xFFE65100),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: display.isEmpty
              ? const Center(
                  child: Text(
                    'No invigilation duties found for this terminal.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: display.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (itemCtx, index) {
                    final duty = display[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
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
                              Text(
                                duty.formattedDualDate,
                                style: const TextStyle(
                                  color: AppColors.tealDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: duty.isCompleted
                                      ? Colors.green.shade50
                                      : const Color(0xFFE8F0FE),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  duty.isCompleted
                                      ? 'COMPLETED'
                                      : 'INVIGILATOR',
                                  style: TextStyle(
                                    color: duty.isCompleted
                                        ? Colors.green.shade800
                                        : const Color(0xFF1A73E8),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${duty.displayClass} • ${duty.subjectName}',
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Room ${duty.room} • ${duty.timeRange}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                          if (!duty.isCompleted) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 34,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final ok = await provider.completeDuty(
                                    duty.id,
                                  );
                                  if (itemCtx.mounted) {
                                    if (ok) {
                                      AppSnackbar.showSuccess(
                                        itemCtx,
                                        'Duty marked completed!',
                                      );
                                    } else {
                                      AppSnackbar.showError(
                                        itemCtx,
                                        'Failed to update duty',
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(
                                  Icons.check_circle_outline,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Complete Duty',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.deepForest,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDutyFilterChip(String key, String label) {
    final isSelected = _dutyStatusFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.deepForest,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.deepForest,
        fontSize: 11,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
      ),
      onSelected: (sel) {
        if (sel) setState(() => _dutyStatusFilter = key);
      },
    );
  }
}
