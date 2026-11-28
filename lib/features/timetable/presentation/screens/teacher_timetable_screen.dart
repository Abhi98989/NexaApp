import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/features/timetable/model/teacher_timetable_model.dart';
import 'package:sikshya_nexa/features/timetable/provider/teacher_timetable_provider.dart';

class TeacherTimetableScreen extends StatefulWidget {
  const TeacherTimetableScreen({super.key});

  @override
  State<TeacherTimetableScreen> createState() => _TeacherTimetableScreenState();
}

class _TeacherTimetableScreenState extends State<TeacherTimetableScreen>
    with SingleTickerProviderStateMixin {
  late final TeacherTimetableProvider _provider;
  late TabController _tabController;

  static const List<String> _dayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<String> _dayNamesShort = [
    'SUN',
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _provider = TeacherTimetableProvider()..addListener(_onUpdate);
    _provider.fetchTimetable();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _provider.removeListener(_onUpdate);
    _provider.dispose();
    super.dispose();
  }

  Color _getSubjectColor(String subject) {
    final s = subject.toLowerCase();
    if (s.contains('math')) return const Color(0xFF2563EB); // Royal Blue
    if (s.contains('sci') ||
        s.contains('phys') ||
        s.contains('chem') ||
        s.contains('bio')) {
      return const Color(0xFF059669); // Emerald
    }
    if (s.contains('eng') || s.contains('lit')) {
      return const Color(0xFF7C3AED); // Violet
    }
    if (s.contains('comp') || s.contains('tech') || s.contains('it')) {
      return const Color(0xFFD97706); // Amber
    }
    if (s.contains('nep') || s.contains('soc') || s.contains('his')) {
      return const Color(0xFFDC2626); // Rose
    }
    return AppColors.deepForest;
  }

  void _showPeriodDetailSheet(TeacherTimetablePeriodModel period) {
    final subjectColor = _getSubjectColor(period.displaySubject);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header Row
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: subjectColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: subjectColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'P${period.periodNumber}',
                      style: TextStyle(
                        color: subjectColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.displaySubject,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_dayNames[period.dayOfWeek]} • Period ${period.periodNumber}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 14),

            // Details Grid
            _buildDetailTile(
              Icons.school_outlined,
              'Class & Section',
              period.fullClassName,
            ),
            const SizedBox(height: 10),
            _buildDetailTile(
              Icons.access_time_rounded,
              'Scheduled Time',
              period.formattedTimeRange,
            ),
            const SizedBox(height: 10),
            _buildDetailTile(
              Icons.room_outlined,
              'Classroom',
              period.displayRoom,
            ),
            if (period.programName != null &&
                period.programName!.isNotEmpty) ...[
              const SizedBox(height: 10),
              _buildDetailTile(
                Icons.account_tree_outlined,
                'Academic Program',
                period.programName!,
              ),
            ],
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                ),
                child: const Text(
                  'Close Details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Icon(icon, size: 15, color: AppColors.deepForest),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppColors.deepForest,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Teacher Timetable',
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
            onPressed: () => _provider.fetchTimetable(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _provider.fetchTimetable(),
          color: AppColors.deepForest,
          child: _provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.deepForest,
                    strokeWidth: 2.5,
                  ),
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Stats Overview Bar
                      _buildStatsRow(),
                      const SizedBox(height: 12),

                      // Proxy Duties Banner
                      _buildProxyDutiesBanner(),

                      // 2. Filter Dropdowns Row
                      _buildFilterRow(),
                      const SizedBox(height: 12),

                      // 3. View Switcher Tabs (Daily Schedule vs Weekly Grid)
                      _buildViewSwitcher(),
                      const SizedBox(height: 12),

                      // 4. View Content
                      _tabController.index == 0
                          ? _buildDailyTimelineView()
                          : _buildWeeklyGridView(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // --- 1. Minimal Stats Row ---
  Widget _buildStatsRow() {
    final todays = _provider.todaysPeriods;
    final next = _provider.nextClass;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatCard(
            title: 'Today',
            value: '${todays.length} Classes',
            subtitle: todays.isNotEmpty
                ? '${todays.first.startTime} - ${todays.last.endTime}'
                : 'Free Day',
            icon: Icons.calendar_today_rounded,
            color: AppColors.successGreen,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            title: 'Weekly Total',
            value: '${_provider.weeklyTotalPeriods} Periods',
            subtitle: '${_provider.uniqueSubjectsCount} Subjects',
            icon: Icons.view_week_rounded,
            color: const Color(0xFF2563EB),
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            title: 'Next Class',
            value: next != null ? next.displaySubject : 'None',
            subtitle: next != null
                ? '${next.fullClassName} • ${next.startTime}'
                : 'No Upcoming',
            icon: Icons.schedule_rounded,
            color: const Color(0xFFD97706),
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            title: 'Free Periods',
            value: '${_provider.freePeriodsCount} Open',
            subtitle: 'This week',
            icon: Icons.spa_outlined,
            color: const Color(0xFF7C3AED),
          ),
        ],
      ),
    );
  }

  Widget _buildProxyDutiesBanner() {
    final proxies = _provider.myProxyDuties;
    if (proxies.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF059669).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.sync_alt_rounded,
                  size: 15,
                  color: Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Assigned Proxy / Substitute Classes (${proxies.length})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF059669),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...proxies.map(
            (proxy) => Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        proxy.fullClassName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: AppColors.deepForest,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${proxy.startTime} - ${proxy.endTime}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Subject: ${proxy.subjectName ?? "General"} • Covering for: ${proxy.originalTeacherName}${proxy.room != null && proxy.room!.isNotEmpty ? " [Room: ${proxy.room}]" : ""}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (proxy.notes != null && proxy.notes!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      '"${proxy.notes}"',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 12, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- 2. Filter Row ---
  Widget _buildFilterRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.tune_rounded, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (_provider.uniquePrograms.length > 2) ...[
                    _buildDropdown(
                      label: 'Program',
                      value: _provider.selectedProgram,
                      items: _provider.uniquePrograms,
                      onChanged: (val) => _provider.setProgram(val!),
                    ),
                    const SizedBox(width: 6),
                  ],
                  _buildDropdown(
                    label: 'Class',
                    value: _provider.selectedClass,
                    items: _provider.uniqueClasses,
                    onChanged: (val) => _provider.setClass(val!),
                  ),
                  if (_provider.selectedClass != 'All Classes') ...[
                    const SizedBox(width: 6),
                    _buildDropdown(
                      label: 'Section',
                      value: _provider.selectedSection,
                      items: _provider.uniqueSections,
                      onChanged: (val) => _provider.setSection(val!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isDense: true,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          icon: const Icon(
            Icons.arrow_drop_down,
            size: 16,
            color: AppColors.textMuted,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // --- 3. View Switcher ---
  Widget _buildViewSwitcher() {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TabBar(
        controller: _tabController,
        onTap: (_) => setState(() {}),
        indicator: BoxDecoration(
          color: AppColors.deepForest,
          borderRadius: BorderRadius.circular(6),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'Daily Schedule'),
          Tab(text: 'Weekly Grid'),
        ],
      ),
    );
  }

  // --- 4A. Daily Timeline View with Free Periods ---
  Widget _buildDailyTimelineView() {
    final assignedPeriods = _provider.selectedDayPeriods;
    final now = DateTime.now();

    final maxPeriods = _provider.allPeriods.isEmpty
        ? 8
        : _provider.allPeriods
              .map((p) => p.periodNumber)
              .fold(8, (prev, elem) => elem > prev ? elem : prev);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weekday Strip
        _buildWeekdayStrip(),
        const SizedBox(height: 12),

        // Day Subheader
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_dayNames[_provider.selectedDay]}\'s Timeline',
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${assignedPeriods.length} Teaching • ${maxPeriods - assignedPeriods.length} Free',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Full Sequential Timeline (Periods 1..maxPeriods + Breaks + Free Periods)
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: maxPeriods,
          separatorBuilder: (context, index) {
            final periodNum = index + 1;
            if (periodNum == 2) {
              return _buildBreakDivider('Short Break (10 mins)');
            } else if (periodNum == 4) {
              return _buildBreakDivider('Lunch Break (30 mins)');
            }
            return const SizedBox(height: 8);
          },
          itemBuilder: (context, index) {
            final periodNum = index + 1;
            final match = assignedPeriods.firstWhere(
              (p) => p.periodNumber == periodNum,
              orElse: () => const TeacherTimetablePeriodModel(
                id: '',
                dayOfWeek: -1,
                periodNumber: -1,
                startTime: '',
                endTime: '',
                teacherAssignmentId: '',
                classId: '',
                className: '',
              ),
            );

            if (match.id.isNotEmpty) {
              final isCurrent = match.isCurrent(now);
              final isNext = _provider.nextClass?.id == match.id;
              return _buildAssignedPeriodCard(
                period: match,
                isCurrent: isCurrent,
                isNext: isNext,
              );
            } else {
              return _buildFreePeriodCard(periodNum);
            }
          },
        ),
      ],
    );
  }

  Widget _buildWeekdayStrip() {
    final curDayIndex = _provider.currentDayIndex;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(7, (idx) {
          final isSelected = _provider.selectedDay == idx;
          final isToday = curDayIndex == idx;
          final dayPeriods = _provider.filteredPeriods
              .where((p) => p.dayOfWeek == idx)
              .length;

          return Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _provider.selectDay(idx),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.deepForest : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.deepForest
                        : (isToday
                              ? AppColors.successGreen
                              : const Color(0xFFE2E8F0)),
                    width: isToday && !isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _dayNamesShort[idx],
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isToday
                                  ? AppColors.successGreen
                                  : AppColors.textMuted),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : (isToday
                                  ? AppColors.successGreen.withValues(
                                      alpha: 0.1,
                                    )
                                  : const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$dayPeriods',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isToday
                                    ? AppColors.successGreen
                                    : AppColors.deepForest),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBreakDivider(String label) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.coffee_rounded, size: 12, color: AppColors.tealDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // --- Assigned Period Card ---
  Widget _buildAssignedPeriodCard({
    required TeacherTimetablePeriodModel period,
    required bool isCurrent,
    required bool isNext,
  }) {
    final subjectColor = _getSubjectColor(period.displaySubject);

    return InkWell(
      onTap: () => _showPeriodDetailSheet(period),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCurrent
                ? AppColors.successGreen
                : (isNext ? const Color(0xFFD97706) : const Color(0xFFE2E8F0)),
            width: isCurrent || isNext ? 1.5 : 1.0,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Period Badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: subjectColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: subjectColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    'P${period.periodNumber}',
                    style: TextStyle(
                      color: subjectColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Middle info: Subject & Class
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            period.displaySubject,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successGreen,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        else if (isNext)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'NEXT',
                              style: TextStyle(
                                color: Color(0xFFD97706),
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          period.fullClassName,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (period.room != null && period.room!.isNotEmpty) ...[
                          const Text(
                            ' • ',
                            style: TextStyle(color: Color(0xFFCBD5E1)),
                          ),
                          Text(
                            period.room!,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Right info: Time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    period.startTime,
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    period.endTime,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Free Period Card (Visible, High-Contrast & Sleek) ---
  Widget _buildFreePeriodCard(int periodNum) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9.0),
        child: Row(
          children: [
            // Period Number Badge
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Center(
                child: Text(
                  'P$periodNum',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Free Period Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Free Period',
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 1),
                  Text(
                    'No teaching assigned • Lesson prep or mentoring',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Visible "FREE" Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                'FREE',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 4B. Highly Polished Weekly Grid Matrix ---
  Widget _buildWeeklyGridView() {
    final periods = _provider.filteredPeriods;
    final maxPer = periods.isEmpty
        ? 8
        : periods
              .map((p) => p.periodNumber)
              .fold(8, (prev, elem) => elem > prev ? elem : prev);
    final curDayIndex = _provider.currentDayIndex;
    const double colWidth = 110.0;
    const double periodColWidth = 42.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grid Header Row (Days of week)
              Container(
                color: const Color(0xFFF8FAFC),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: periodColWidth,
                      child: const Center(
                        child: Text(
                          'PER',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ...List.generate(7, (d) {
                      final isToday = d == curDayIndex;
                      return Container(
                        width: colWidth,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppColors.deepForest
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _dayNamesShort[d],
                              style: TextStyle(
                                color: isToday
                                    ? Colors.white
                                    : AppColors.deepForest,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (isToday)
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: AppColors.successGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // Grid Body Rows (Period 1..maxPer + Breaks)
              ...List.generate(maxPer, (pIdx) {
                final periodNum = pIdx + 1;
                final isShortBreakAfter = periodNum == 2;
                final isLunchBreakAfter = periodNum == 4;

                return Column(
                  children: [
                    // Period Row
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 8,
                      ),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Row(
                        children: [
                          // Period Number Left Column
                          SizedBox(
                            width: periodColWidth,
                            child: Center(
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'P$periodNum',
                                    style: const TextStyle(
                                      color: Color(0xFF334155),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // 7 Day Cells
                          ...List.generate(7, (d) {
                            final p = periods.firstWhere(
                              (fp) =>
                                  fp.dayOfWeek == d &&
                                  fp.periodNumber == periodNum,
                              orElse: () => const TeacherTimetablePeriodModel(
                                id: '',
                                dayOfWeek: -1,
                                periodNumber: -1,
                                startTime: '',
                                endTime: '',
                                teacherAssignmentId: '',
                                classId: '',
                                className: '',
                              ),
                            );

                            if (p.id.isEmpty) {
                              // Clear "Free" slot
                              return Container(
                                width: colWidth,
                                height: 62,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(
                                        Icons.pause_circle_outline_rounded,
                                        size: 13,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Free',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final subjectColor = _getSubjectColor(
                              p.displaySubject,
                            );

                            return InkWell(
                              onTap: () => _showPeriodDetailSheet(p),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                width: colWidth,
                                height: 62,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: subjectColor.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: subjectColor.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      p.displaySubject,
                                      style: TextStyle(
                                        color: subjectColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          p.fullClassName,
                                          style: const TextStyle(
                                            color: Color(0xFF334155),
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (p.room != null &&
                                            p.room!.isNotEmpty)
                                          Text(
                                            p.room!,
                                            style: const TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 9,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                      ],
                                    ),
                                    Text(
                                      p.startTime,
                                      style: TextStyle(
                                        color: subjectColor,
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w700,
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
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),

                    // Short Break Banner in Grid
                    if (isShortBreakAfter)
                      Container(
                        width: periodColWidth + 6 + (colWidth + 6) * 7,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.coffee_rounded,
                              size: 12,
                              color: AppColors.deepForest,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'SHORT BREAK (10 MINS)',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Lunch Break Banner in Grid
                    if (isLunchBreakAfter)
                      Container(
                        width: periodColWidth + 6 + (colWidth + 6) * 7,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.restaurant_rounded,
                              size: 12,
                              color: AppColors.deepForest,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'LUNCH BREAK (30 MINS)',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
