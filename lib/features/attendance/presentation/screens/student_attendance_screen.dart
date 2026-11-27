import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/offline_banner.dart';
import 'package:sikshya_nexa/features/profile/model/student_profile_model.dart';
import 'package:sikshya_nexa/features/profile/provider/profile_provider.dart';
import '../../model/student_attendance_model.dart';
import '../../provider/student_attendance_provider.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  State<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  String _selectedFilter = 'ALL'; // 'ALL', 'PRESENT', 'ABSENT', 'LATE', 'LEAVE'
  DateTimeRange? _selectedDateRange;
  String? _selectedSubject;
  String _aggregateTab = 'WEEKLY'; // 'WEEKLY', 'MONTHLY', 'YEARLY'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentAttendanceProvider>().fetchAttendance();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentAttendanceProvider>();
    final profileProv = context.watch<ProfileProvider>();

    final studentProfile = profileProv.studentProfile;
    final userProfile = profileProv.profile;

    // Check if the student belongs to +2 (Grade 11, 12) or higher education (Bachelor, Master, Degree).
    // Students in school (UKG to Class 10) have general/daily attendance, NOT subject-wise.
    final isCollege =
        studentProfile?.allowsSubjectWiseAttendance ??
        StudentProfileModel.isHigherEducationClass(
          className: studentProfile?.className ?? userProfile?.department,
          program: studentProfile?.program,
          isCollegeInstitution:
              (studentProfile?.institution?.isCollege ?? false) ||
              (userProfile?.institution?.isCollege ?? false),
        );

    // If not higher education, clear any residual subject filter
    if (!isCollege && _selectedSubject != null) {
      _selectedSubject = null;
    }

    final showSubjectSection =
        isCollege && provider.summary.subjects.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Attendance',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 20,
            ),
            tooltip: 'Refresh',
            onPressed: () => provider.fetchAttendance(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: provider.loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.deepForest,
                  strokeWidth: 2.5,
                ),
              )
            : provider.errorMessage != null && provider.data == null
            ? _buildErrorView(provider)
            : RefreshIndicator(
                color: AppColors.deepForest,
                onRefresh: provider.fetchAttendance,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (provider.isOffline) ...[
                        const OfflineBanner(),
                        const SizedBox(height: 12),
                      ],
                      // 1. Sleek Minimalist Overview
                      _buildOverviewCard(provider.summary),
                      const SizedBox(height: 12),

                      // 2. Compact 4-Pill KPI Metrics
                      _buildKpiMetrics(provider.summary),
                      const SizedBox(height: 18),

                      // 3. Weekly, Monthly, Yearly Aggregates
                      _buildAggregateSection(provider.summary),
                      const SizedBox(height: 18),

                      // 4. Subject-wise Interactive Selection (for college students)
                      if (showSubjectSection) ...[
                        _buildSubjectSection(provider.summary.subjects),
                        const SizedBox(height: 18),
                      ],

                      // 5. Attendance History Section with Date Range & Status Filters
                      _buildHistorySection(
                        allHistory: provider.history,
                        isCollege: isCollege,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // --- Section Header Helper ---
  Widget _buildSectionHeader(String title, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
        ?trailing,
      ],
    );
  }

  // --- 3. Weekly, Monthly, Yearly Aggregates Section ---
  Widget _buildAggregateSection(StudentAttendanceSummaryModel summary) {
    List<AttendanceAggregateItemModel> activeList;
    if (_aggregateTab == 'MONTHLY') {
      activeList = summary.monthlyAggregates;
    } else if (_aggregateTab == 'YEARLY') {
      activeList = summary.yearlyAggregates;
    } else {
      activeList = summary.weeklyAggregates;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'AGGREGATE BREAKDOWN',
          trailing: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAggregateTabPill('Weekly', 'WEEKLY'),
                _buildAggregateTabPill('Monthly', 'MONTHLY'),
                _buildAggregateTabPill('Yearly', 'YEARLY'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (activeList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                'No ${_aggregateTab.toLowerCase()} aggregate records found',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activeList.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = activeList[index];
              final pct = item.percentage;
              final isGood = pct >= 75.0;
              final statusColor = isGood
                  ? AppColors.deepForest
                  : const Color(0xFFDC2626);

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.label,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${pct.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (pct / 100).clamp(0.0, 1.0),
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMiniCounter(
                          'Total',
                          '${item.total}',
                          const Color(0xFF64748B),
                        ),
                        _buildMiniCounter(
                          'Present',
                          '${item.present}',
                          const Color(0xFF16A34A),
                        ),
                        _buildMiniCounter(
                          'Late',
                          '${item.lateCount}',
                          const Color(0xFFD97706),
                        ),
                        _buildMiniCounter(
                          'Absent',
                          '${item.absent}',
                          const Color(0xFFDC2626),
                        ),
                        _buildMiniCounter(
                          'Leave',
                          '${item.leaveCount}',
                          const Color(0xFF2563EB),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildAggregateTabPill(String title, String tabKey) {
    final isSelected = _aggregateTab == tabKey;
    return GestureDetector(
      onTap: () {
        setState(() {
          _aggregateTab = tabKey;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textMuted,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMiniCounter(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // --- 1. Minimalist Overview Card ---
  Widget _buildOverviewCard(StudentAttendanceSummaryModel summary) {
    final pct = summary.percentage;
    final isGood = pct >= 75.0;
    final primaryColor = isGood
        ? AppColors.deepForest
        : const Color(0xFFDC2626);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'OVERALL ATTENDANCE',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${pct.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: primaryColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isGood
                          ? Icons.check_circle_rounded
                          : Icons.warning_amber_rounded,
                      size: 13,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isGood ? 'On Track' : 'Low',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (pct / 100.0).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildMetricColumn(
                label: 'Total',
                value: '${summary.totalClasses} classes',
              ),
              Container(width: 1, height: 20, color: AppColors.border),
              _buildMetricColumn(
                label: 'This Week',
                value: '${summary.weekPercentage.toStringAsFixed(0)}%',
              ),
              Container(width: 1, height: 20, color: AppColors.border),
              _buildMetricColumn(
                label: 'This Month',
                value: '${summary.monthPercentage.toStringAsFixed(0)}%',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn({required String label, required String value}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Compact 4-Pill KPI Metrics ---
  Widget _buildKpiMetrics(StudentAttendanceSummaryModel summary) {
    return Row(
      children: [
        _buildPillStat(
          filterKey: 'PRESENT',
          label: 'Present',
          count: summary.present,
          color: AppColors.deepForest,
        ),
        const SizedBox(width: 8),
        _buildPillStat(
          filterKey: 'ABSENT',
          label: 'Absent',
          count: summary.absent,
          color: const Color(0xFFDC2626),
        ),
        const SizedBox(width: 8),
        _buildPillStat(
          filterKey: 'LATE',
          label: 'Late',
          count: summary.late,
          color: AppColors.mustardGold,
        ),
        const SizedBox(width: 8),
        _buildPillStat(
          filterKey: 'LEAVE',
          label: 'Leave',
          count: summary.leave,
          color: const Color(0xFF7C3AED),
        ),
      ],
    );
  }

  Widget _buildPillStat({
    required String filterKey,
    required String label,
    required int count,
    required Color color,
  }) {
    final isSelected = _selectedFilter == filterKey;

    return Expanded(
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            setState(() {
              _selectedFilter = isSelected ? 'ALL' : filterKey;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? color : AppColors.border,
                width: isSelected ? 1.5 : 1.0,
              ),
              color: AppColors.white,
            ),
            child: Column(
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? color : AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- 3. Interactive Subject Selection Section ---
  Widget _buildSubjectSection(List<StudentSubjectAttendanceModel> subjects) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Subject Attendance',
          trailing: _selectedSubject != null
              ? InkWell(
                  onTap: () => setState(() => _selectedSubject = null),
                  borderRadius: BorderRadius.circular(4),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      'Show All',
                      style: TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: subjects.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final sub = subjects[index];
            final isSelected = _selectedSubject == sub.name;
            final isGood = sub.percentage >= 75.0;
            final subColor = isGood
                ? AppColors.deepForest
                : const Color(0xFFDC2626);

            return Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  setState(() {
                    _selectedSubject = isSelected ? null : sub.name;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.deepForest
                          : AppColors.border,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (isSelected) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 15,
                              color: AppColors.deepForest,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              sub.name,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.deepForest
                                    : AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w900
                                    : FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${sub.present}/${sub.total} classes',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: subColor),
                            ),
                            child: Text(
                              '${sub.percentage.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: subColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: sub.total > 0
                              ? (sub.present / sub.total).clamp(0.0, 1.0)
                              : 0.0,
                          minHeight: 4,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(subColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- 4. Attendance History Section ---
  Widget _buildHistorySection({
    required List<StudentAttendanceHistoryItemModel> allHistory,
    required bool isCollege,
  }) {
    // Filter records by Status, Date Range, and Subject
    final filtered = allHistory.where((h) {
      // 1. Status Filter
      final st = h.status.toUpperCase();
      if (_selectedFilter != 'ALL') {
        if (_selectedFilter == 'LEAVE') {
          final isLeaveType =
              st == 'LEAVE' ||
              st == 'HALF_DAY' ||
              st == 'HOLIDAY' ||
              st == 'EXCUSED' ||
              (!['PRESENT', 'ABSENT', 'LATE'].contains(st));
          if (!isLeaveType) return false;
        } else if (st != _selectedFilter) {
          return false;
        }
      }

      // 2. Date Range Filter ("from this date to that day")
      if (_selectedDateRange != null) {
        final parsed = h.parsedDate;
        if (parsed == null) return false;
        final dateOnly = DateTime(parsed.year, parsed.month, parsed.day);
        final startOnly = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final endOnly = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
        );
        if (dateOnly.isBefore(startOnly) || dateOnly.isAfter(endOnly)) {
          return false;
        }
      }

      // 3. Subject Filter (when selected from Subject Attendance cards)
      if (isCollege && _selectedSubject != null) {
        if (h.subjectName == null ||
            h.subjectName!.trim().toLowerCase() !=
                _selectedSubject!.trim().toLowerCase()) {
          return false;
        }
      }

      return true;
    }).toList();

    final hasActiveFilter =
        _selectedDateRange != null ||
        (isCollege && _selectedSubject != null) ||
        _selectedFilter != 'ALL';

    final historyTitle = _selectedSubject != null
        ? 'History: $_selectedSubject'
        : 'Attendance History';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          historyTitle,
          trailing: Text(
            '${filtered.length} record${filtered.length == 1 ? '' : 's'}',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Status filter chips
        _buildStatusFilterRow(),
        const SizedBox(height: 8),

        // Date Range & Active Subject Indicator Row
        Row(
          children: [
            _buildDateRangeChip(),
            if (isCollege && _selectedSubject != null) ...[
              const SizedBox(width: 8),
              _buildActiveSubjectChip(),
            ],
            const Spacer(),
            if (hasActiveFilter)
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedFilter = 'ALL';
                    _selectedDateRange = null;
                    _selectedSubject = null;
                  });
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // History items list or empty state
        if (filtered.isEmpty)
          _buildEmptyHistoryCard()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final record = filtered[index];
              return _buildHistoryCard(record, isCollege: isCollege);
            },
          ),
      ],
    );
  }

  // --- Status Filter Chips ---
  Widget _buildStatusFilterRow() {
    const filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'PRESENT', 'label': 'Present'},
      {'key': 'ABSENT', 'label': 'Absent'},
      {'key': 'LATE', 'label': 'Late'},
      {'key': 'LEAVE', 'label': 'Leave'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                setState(() {
                  _selectedFilter = f['key']!;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.deepForest : AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.deepForest : AppColors.border,
                  ),
                ),
                child: Text(
                  f['label']!,
                  style: TextStyle(
                    color: isSelected ? AppColors.white : AppColors.deepForest,
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // --- Date Range Filter Chip ("from this date to that day") ---
  Widget _buildDateRangeChip() {
    final isSelected = _selectedDateRange != null;
    final label = _getDateRangeLabel();

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDateRangePicker(
            context: context,
            initialDateRange:
                _selectedDateRange ??
                DateTimeRange(
                  start: now.subtract(const Duration(days: 7)),
                  end: now,
                ),
            firstDate: DateTime(now.year - 3),
            lastDate: DateTime(now.year + 1),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.deepForest,
                    onPrimary: AppColors.white,
                    surface: AppColors.white,
                    onSurface: AppColors.textPrimary,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            setState(() {
              _selectedDateRange = picked;
            });
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.deepForest : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.date_range_rounded,
                size: 14,
                color: isSelected ? AppColors.deepForest : AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.deepForest
                      : AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDateRange = null;
                    });
                  },
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.deepForest,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getDateRangeLabel() {
    if (_selectedDateRange == null) return 'Date Range';
    final start = _selectedDateRange!.start;
    final end = _selectedDateRange!.end;
    if (start.year == end.year &&
        start.month == end.month &&
        start.day == end.day) {
      return DateFormat('dd MMM yyyy').format(start);
    }
    if (start.year == end.year) {
      return '${DateFormat('dd MMM').format(start)} – ${DateFormat('dd MMM yyyy').format(end)}';
    }
    return '${DateFormat('dd MMM yyyy').format(start)} – ${DateFormat('dd MMM yyyy').format(end)}';
  }

  Widget _buildActiveSubjectChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.deepForest),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            size: 13,
            color: AppColors.deepForest,
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              _selectedSubject!,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => setState(() => _selectedSubject = null),
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.deepForest,
            ),
          ),
        ],
      ),
    );
  }

  // --- History Card Item ---
  Widget _buildHistoryCard(
    StudentAttendanceHistoryItemModel record, {
    required bool isCollege,
  }) {
    final status = record.status.toUpperCase();
    final isPresent = status == 'PRESENT';
    final isLate = status == 'LATE';
    final isAbsent = status == 'ABSENT';

    final Color statusColor = isPresent
        ? AppColors.deepForest
        : isLate
        ? AppColors.mustardGold
        : isAbsent
        ? const Color(0xFFDC2626)
        : const Color(0xFF7C3AED);

    final IconData statusIcon = isPresent
        ? Icons.check_circle_outline_rounded
        : isLate
        ? Icons.schedule_rounded
        : isAbsent
        ? Icons.highlight_off_rounded
        : Icons.event_busy_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: statusColor),
            ),
            child: Icon(statusIcon, color: statusColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.dualDateFormatted,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (isCollege &&
                    record.subjectName != null &&
                    record.subjectName!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    record.subjectName!.trim(),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (record.reason != null &&
                    record.reason!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    record.reason!.trim(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: statusColor),
            ),
            child: Text(
              record.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistoryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_rounded,
            color: AppColors.textMuted,
            size: 24,
          ),
          const SizedBox(height: 8),
          const Text(
            'No attendance records found',
            style: TextStyle(
              color: AppColors.deepForest,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (_selectedDateRange != null ||
              _selectedSubject != null ||
              _selectedFilter != 'ALL') ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _selectedFilter = 'ALL';
                  _selectedDateRange = null;
                  _selectedSubject = null;
                });
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
              child: const Text(
                'Reset Filters',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorView(StudentAttendanceProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              provider.errorMessage ?? 'Failed to load attendance',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.fetchAttendance(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
