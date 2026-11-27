import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/router/app_router.dart';
import '../../model/student_timetable_model.dart';
import '../../provider/student_timetable_provider.dart';

class StudentTimetableScreen extends StatefulWidget {
  const StudentTimetableScreen({super.key});

  @override
  State<StudentTimetableScreen> createState() => _StudentTimetableScreenState();
}

class _StudentTimetableScreenState extends State<StudentTimetableScreen> {
  DateTime _currentTime = DateTime.now();
  Timer? _clockTimer;
  bool _isWeeklyView =
      false; // false = Daily Routine (default), true = Weekly Matrix

  static const List<String> _daysStr = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<String> _daysShort = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _currentTime = DateTime.now());
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentTimetableProvider>().fetchTimetable();
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Color _getSubjectColor(String subjectName) {
    final s = subjectName.toLowerCase();
    if (s.contains('physics') || s.contains('sci') || s.contains('bio')) {
      return AppColors.successGreen;
    }
    if (s.contains('math')) {
      return AppColors.tealDark;
    }
    if (s.contains('chem') || s.contains('art')) {
      return const Color(0xFF7C3AED);
    }
    if (s.contains('comp') || s.contains('tech')) {
      return const Color(0xFF0284C7);
    }
    if (s.contains('nep') || s.contains('soc')) {
      return AppColors.mustardGold;
    }
    if (s.contains('eng')) {
      return const Color(0xFFEA580C);
    }
    return AppColors.deepForest;
  }

  IconData _getSubjectIcon(String subjectName) {
    final s = subjectName.toLowerCase();
    if (s.contains('physics') ||
        s.contains('sci') ||
        s.contains('bio') ||
        s.contains('chem')) {
      return Icons.science_rounded;
    }
    if (s.contains('math')) return Icons.calculate_rounded;
    if (s.contains('comp') || s.contains('tech')) {
      return Icons.laptop_chromebook_rounded;
    }
    if (s.contains('eng')) return Icons.menu_book_rounded;
    if (s.contains('nep') || s.contains('soc')) return Icons.public_rounded;
    if (s.contains('art')) return Icons.palette_rounded;
    return Icons.auto_stories_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentTimetableProvider>();
    final currentDayIndex = _currentTime.weekday % 7;
    final currentTimeStr = DateFormat('hh:mm a').format(_currentTime);
    final totalPeriods = provider.allPeriods.length;
    final nextClass = provider.nextClass;
    final maxPeriods = provider.distinctPeriodCount < 6
        ? 6
        : provider.distinctPeriodCount;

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
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Class Timetable',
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
              size: 21,
            ),
            tooltip: 'Refresh',
            onPressed: () => provider.fetchTimetable(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.fetchTimetable(),
          color: AppColors.deepForest,
          child: provider.isLoading && provider.allPeriods.isEmpty
              ? _buildLoadingSkeleton()
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header Card with Class info & Live Time
                      _buildHeaderCard(provider, currentTimeStr),
                      const SizedBox(height: 10),

                      // 2. Summary Stats Row
                      _buildSummaryStatsRow(totalPeriods, nextClass),
                      const SizedBox(height: 10),

                      // 3. Class Teacher Card (if assigned)
                      if (provider.classTeacher != null &&
                          provider.classTeacher!.name.trim().isNotEmpty) ...[
                        _buildClassTeacherCard(provider.classTeacher!),
                        const SizedBox(height: 10),
                      ],

                      // 4. View Switcher (Daily Routine vs Weekly Schedule)
                      _buildViewSwitcher(),
                      const SizedBox(height: 12),

                      // 5. Active View (Daily Routine vs Weekly Matrix)
                      if (_isWeeklyView)
                        _buildWeeklyMatrix(
                          provider,
                          currentDayIndex,
                          maxPeriods,
                        )
                      else
                        _buildDailyRoutine(provider, currentDayIndex),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // 1. HEADER CARD
  // -------------------------------------------------------------
  Widget _buildHeaderCard(
    StudentTimetableProvider provider,
    String currentTimeStr,
  ) {
    final studentInfo = provider.studentInfo;
    final classText = studentInfo?.fullClassName ?? 'Class Routine';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                classText,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _isWeeklyView
                    ? 'All scheduled periods for the week'
                    : 'Showing ${_daysStr[provider.selectedDay]}\'s routine',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currentTimeStr,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Live Time',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 2. STATS ROW
  // -------------------------------------------------------------
  Widget _buildSummaryStatsRow(
    int totalPeriods,
    StudentTimetablePeriodModel? nextClass,
  ) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.tealDark.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.tealDark.withValues(alpha: 0.15),
                    ),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.tealDark,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Weekly Classes',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$totalPeriods Classes',
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.mustardGold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.mustardGold.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.mustardGold,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Next Up',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        nextClass?.displaySubject ?? 'None',
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // 3. CLASS TEACHER CARD
  // -------------------------------------------------------------
  Widget _buildClassTeacherCard(ClassTeacherModel teacher) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.deepForest.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColors.deepForest.withValues(alpha: 0.15),
              ),
            ),
            child: Center(
              child: Text(
                teacher.name.isNotEmpty ? teacher.name[0].toUpperCase() : 'T',
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.name,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  teacher.roleSubtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (teacher.phone != null && teacher.phone!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.phone_rounded,
                    size: 12,
                    color: AppColors.tealDark,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    teacher.phone!,
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 4. VIEW SWITCHER
  // -------------------------------------------------------------
  Widget _buildViewSwitcher() {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _isWeeklyView = false),
              borderRadius: BorderRadius.circular(6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !_isWeeklyView
                      ? AppColors.deepForest
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.view_agenda_rounded,
                      size: 13,
                      color: !_isWeeklyView
                          ? Colors.white
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Daily Routine',
                      style: TextStyle(
                        color: !_isWeeklyView
                            ? Colors.white
                            : AppColors.textMuted,
                        fontSize: 11.5,
                        fontWeight: !_isWeeklyView
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _isWeeklyView = true),
              borderRadius: BorderRadius.circular(6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _isWeeklyView
                      ? AppColors.deepForest
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_view_week_rounded,
                      size: 14,
                      color: _isWeeklyView ? Colors.white : AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Weekly Schedule',
                      style: TextStyle(
                        color: _isWeeklyView
                            ? Colors.white
                            : AppColors.textMuted,
                        fontSize: 11.5,
                        fontWeight: _isWeeklyView
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 5. DAILY ROUTINE VIEW
  // -------------------------------------------------------------
  Widget _buildDailyRoutine(
    StudentTimetableProvider provider,
    int currentDayIndex,
  ) {
    final selectedDay = provider.selectedDay;
    final periods = provider.selectedDayPeriods;
    final today = _currentTime.weekday % 7;
    final maxPeriods = provider.distinctPeriodCount < 8
        ? 8
        : provider.distinctPeriodCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Day selector horizontal strip
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: List.generate(7, (d) {
              final isSelected = selectedDay == d;
              final isToday = today == d;
              final dayPeriodsCount = provider.allPeriods
                  .where((p) => p.dayOfWeek == d)
                  .length;

              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: GestureDetector(
                  onTap: () => provider.setSelectedDay(d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.deepForest : Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.deepForest
                            : (isToday
                                  ? AppColors.tealDark
                                  : const Color(0xFFE2E8F0)),
                        width: isToday && !isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _daysShort[d],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isToday
                                      ? AppColors.tealDark
                                      : AppColors.deepForest),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$dayPeriodsCount class${dayPeriodsCount == 1 ? '' : 'es'}',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white70
                                : (isToday
                                      ? AppColors.tealDark
                                      : AppColors.textMuted),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),

        // Scheduled Classes List
        if (periods.isEmpty)
          _buildEmptyDayState(_daysStr[selectedDay])
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: maxPeriods,
            separatorBuilder: (context, index) {
              final periodNum = index + 1;
              if (periodNum == 2) {
                return _buildBreakBanner(
                  'Short Break',
                  '10 min',
                  Icons.free_breakfast_outlined,
                );
              }
              if (periodNum == 4) {
                return _buildBreakBanner(
                  'Lunch Break',
                  '30 min',
                  Icons.restaurant_outlined,
                );
              }
              return const SizedBox(height: 8);
            },
            itemBuilder: (context, index) {
              final periodNum = index + 1;
              final p = periods.firstWhere(
                (item) => item.periodNumber == periodNum,
                orElse: () => StudentTimetablePeriodModel(
                  id: '',
                  dayOfWeek: selectedDay,
                  periodNumber: periodNum,
                  startTime: '',
                  endTime: '',
                  subjectName: '',
                ),
              );

              final hasClass =
                  p.subjectName != null && p.subjectName!.isNotEmpty;
              if (hasClass) {
                return _buildPeriodCard(
                  p,
                  isCurrent: p.isCurrent(_currentTime),
                );
              } else {
                return _buildFreePeriodCard(periodNum);
              }
            },
          ),
      ],
    );
  }

  Widget _buildFreePeriodCard(int periodNum) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Free Period',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Text(
              'Free',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakBanner(String title, String duration, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: AppColors.tealDark),
          const SizedBox(width: 6),
          Text(
            '$title ($duration)',
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodCard(
    StudentTimetablePeriodModel p, {
    required bool isCurrent,
  }) {
    final color = _getSubjectColor(p.displaySubject);
    final icon = _getSubjectIcon(p.displaySubject);

    return InkWell(
      onTap: () => _showPeriodDetailSheet(p),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCurrent ? AppColors.tealDark : const Color(0xFFE2E8F0),
            width: isCurrent ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            // Period Number Badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Center(child: Icon(icon, color: color, size: 20)),
            ),
            const SizedBox(width: 12),

            // Subject & Teacher info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.displaySubject,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrent)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(
                              color: AppColors.successGreen,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 12,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          p.displayTeacher,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (p.room != null && p.room!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            'Room ${p.room}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Period Time
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Period ${p.periodNumber}',
                    style: TextStyle(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    p.formattedTimeRange,
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyDayState(String dayName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_available_rounded,
            size: 30,
            color: AppColors.tealDark,
          ),
          const SizedBox(height: 8),
          Text(
            'No Classes on $dayName',
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'No periods are scheduled for this day.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 6. WEEKLY MATRIX VIEW
  // -------------------------------------------------------------
  Widget _buildWeeklyMatrix(
    StudentTimetableProvider provider,
    int currentDayIndex,
    int maxPeriods,
  ) {
    const double perColWidth = 42;
    const double dayColWidth = 100;
    const double cellHeight = 58;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Container(
                    width: perColWidth,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      border: Border(
                        right: BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    child: const Text(
                      'PER',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ...List.generate(7, (d) {
                    final isToday = d == currentDayIndex;
                    return Container(
                      width: dayColWidth,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isToday
                            ? AppColors.deepForest
                            : const Color(0xFFF8FAFC),
                        border: const Border(
                          right: BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Text(
                        _daysStr[d],
                        style: TextStyle(
                          color: isToday ? Colors.white : AppColors.deepForest,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Period Rows
            ...List.generate(maxPeriods, (pIdx) {
              final periodNum = pIdx + 1;
              final rows = <Widget>[];

              rows.add(
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: perColWidth,
                        height: cellHeight,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          border: Border(
                            right: BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          '$periodNum',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      ...List.generate(7, (d) {
                        final p = provider.allPeriods.firstWhere(
                          (item) =>
                              item.dayOfWeek == d &&
                              item.periodNumber == periodNum,
                          orElse: () => StudentTimetablePeriodModel(
                            id: '',
                            dayOfWeek: d,
                            periodNumber: periodNum,
                            startTime: '',
                            endTime: '',
                            subjectName: '',
                          ),
                        );

                        final hasClass =
                            p.subjectName != null && p.subjectName!.isNotEmpty;
                        final color = _getSubjectColor(p.displaySubject);

                        return Container(
                          width: dayColWidth,
                          height: cellHeight,
                          padding: const EdgeInsets.all(2.5),
                          decoration: const BoxDecoration(
                            border: Border(
                              right: BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                          ),
                          child: hasClass
                              ? InkWell(
                                  onTap: () => _showPeriodDetailSheet(p),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: color.withValues(alpha: 0.2),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          p.displaySubject,
                                          style: TextStyle(
                                            color: color,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          p.formattedTimeRange,
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 7.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Container(
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: const Text(
                                    'Free',
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                        );
                      }),
                    ],
                  ),
                ),
              );

              if (periodNum == 2) {
                rows.add(
                  Container(
                    width: perColWidth + (dayColWidth * 7),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    child: const Text(
                      'SHORT BREAK (10 MIN)',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                );
              }

              if (periodNum == 4) {
                rows.add(
                  Container(
                    width: perColWidth + (dayColWidth * 7),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    child: const Text(
                      'LONG BREAK (30 MIN)',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rows,
              );
            }),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // DETAIL BOTTOM SHEET
  // -------------------------------------------------------------
  void _showPeriodDetailSheet(StudentTimetablePeriodModel period) {
    final color = _getSubjectColor(period.displaySubject);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: color.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    'Period ${period.periodNumber}',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _daysStr[period.dayOfWeek],
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              period.displaySubject,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              Icons.schedule_rounded,
              'Class Timing',
              period.formattedTimeRange,
            ),
            const SizedBox(height: 6),
            _buildDetailRow(
              Icons.person_outline_rounded,
              'Subject Teacher',
              period.displayTeacher,
            ),
            const SizedBox(height: 6),
            _buildDetailRow(
              Icons.meeting_room_outlined,
              'Classroom / Venue',
              period.displayRoom,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pushNamed(
                        context,
                        AppRouter.studentAssignments,
                      );
                    },
                    icon: const Icon(
                      Icons.assignment_turned_in_outlined,
                      size: 14,
                    ),
                    label: const Text(
                      'Assignments',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepForest,
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pushNamed(
                        context,
                        AppRouter.studyPlanner,
                        arguments: {
                          'initialTab': 1,
                          'subject': period.displaySubject,
                        },
                      );
                    },
                    icon: const Icon(Icons.note_alt_outlined, size: 14),
                    label: const Text(
                      'Study Notes',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          Container(
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(
            3,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              height: 65,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
