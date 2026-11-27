import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import '../../model/student_progress_model.dart';
import '../../provider/student_progress_provider.dart';

class AcademicProgressScreen extends StatefulWidget {
  final bool isEmbedded;
  const AcademicProgressScreen({super.key, this.isEmbedded = false});

  @override
  State<AcademicProgressScreen> createState() => _AcademicProgressScreenState();
}

class _AcademicProgressScreenState extends State<AcademicProgressScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All'; // 'All', 'In Progress', 'Completed'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProgressProvider>().fetchProgress();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _getSubjectIcon(String subjectName) {
    final s = subjectName.toLowerCase();
    if (s.contains('physics') ||
        s.contains('sci') ||
        s.contains('bio') ||
        s.contains('chem')) {
      return Icons.science_rounded;
    }
    if (s.contains('math') || s.contains('alg') || s.contains('geom')) {
      return Icons.calculate_rounded;
    }
    if (s.contains('comp') ||
        s.contains('tech') ||
        s.contains('it') ||
        s.contains('code')) {
      return Icons.laptop_chromebook_rounded;
    }
    if (s.contains('eng') ||
        s.contains('lit') ||
        s.contains('read') ||
        s.contains('gram')) {
      return Icons.menu_book_rounded;
    }
    if (s.contains('nep') ||
        s.contains('soc') ||
        s.contains('his') ||
        s.contains('civ')) {
      return Icons.public_rounded;
    }
    if (s.contains('art') ||
        s.contains('health') ||
        s.contains('draw') ||
        s.contains('music')) {
      return Icons.palette_rounded;
    }
    return Icons.auto_stories_rounded;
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

  List<MySubjectModel> _filterSubjects(List<MySubjectModel> subjects) {
    var list = subjects;
    if (_searchController.text.trim().isNotEmpty) {
      final q = _searchController.text.toLowerCase().trim();
      list = list.where((s) => s.name.toLowerCase().contains(q)).toList();
    }
    if (_selectedFilter == 'Completed') {
      return list.where((s) => s.percent >= 100).toList();
    }
    if (_selectedFilter == 'In Progress') {
      return list.where((s) => s.percent > 0 && s.percent < 100).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProgressProvider>();
    final data = provider.data;
    final subjects = _filterSubjects(data?.mySubjects ?? []);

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
        automaticallyImplyLeading: !widget.isEmbedded,
        leading: widget.isEmbedded
            ? null
            : IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppColors.deepForest,
                ),
                onPressed: () => Navigator.maybePop(context),
              ),
        title: const Text(
          'My Courses',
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
            onPressed: () => provider.fetchProgress(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.fetchProgress(),
          color: AppColors.deepForest,
          child: provider.isLoading && data == null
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
                      // 1. Overall Progress Card (No redundant greetings)
                      if (data != null) _buildOverviewCard(data),
                      if (data?.nextTopic != null) ...[
                        const SizedBox(height: 10),
                        _buildNextTopicCard(data!.nextTopic!),
                      ],
                      if (data?.todaySchedule.isNotEmpty == true) ...[
                        const SizedBox(height: 10),
                        _buildTodaySchedule(data!.todaySchedule),
                      ],
                      const SizedBox(height: 12),

                      // 2. Search & Filter Bar
                      _buildSearchAndFilters(),
                      const SizedBox(height: 12),

                      // 3. Enrolled Courses Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Enrolled Courses',
                            style: TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${subjects.length} Subjects',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // 4. Unified Courses List
                      if (subjects.isEmpty)
                        _buildEmptyState()
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: subjects.length,
                          itemBuilder: (context, index) {
                            final sub = subjects[index];
                            final color = _getSubjectColor(sub.name);
                            final icon = _getSubjectIcon(sub.name);

                            return _buildCourseCard(
                              subjectName: sub.name,
                              grade: sub.grade,
                              percent: sub.percent,
                              topicsText: sub.topics,
                              color: color,
                              icon: icon,
                            );
                          },
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // 1. OVERALL PROGRESS CARD
  // -------------------------------------------------------------
  Widget _buildOverviewCard(StudentProgressDataModel data) {
    final percent = data.overallProgress;
    final isGood = percent >= 75;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
              const Text(
                'Syllabus Overview',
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
                    color: isGood ? AppColors.successGreen : AppColors.tealDark,
                  ),
                ),
                child: Text(
                  isGood
                      ? 'On Track'
                      : (percent >= 30 ? 'In Progress' : 'Getting Started'),
                  style: TextStyle(
                    color: isGood ? AppColors.successGreen : AppColors.tealDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: percent > 0
                            ? (percent / 100).clamp(0.0, 1.0)
                            : 0.0,
                        strokeWidth: 6,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.tealDark,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const Text(
                          'Overall',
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
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    _buildMetricRow(
                      icon: Icons.check_circle_rounded,
                      label: 'Completed Topics',
                      value: '${data.completedTopics}',
                      color: AppColors.successGreen,
                    ),
                    const SizedBox(height: 5),
                    _buildMetricRow(
                      icon: Icons.hourglass_top_rounded,
                      label: 'In Progress',
                      value: '${data.inProgressTopics}',
                      color: AppColors.mustardGold,
                    ),
                    const SizedBox(height: 5),
                    _buildMetricRow(
                      icon: Icons.schedule_rounded,
                      label: 'Upcoming Topics',
                      value: '${data.upcomingTopics}',
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 2. NEXT TOPIC & TODAY'S SCHEDULE (COMPACT & UN-SQUISHED)
  // -------------------------------------------------------------
  Widget _buildNextTopicCard(NextTopicModel nextTopic) {
    return Container(
      width: double.infinity,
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
              Row(
                children: const [
                  Icon(
                    Icons.auto_stories_rounded,
                    size: 14,
                    color: AppColors.tealDark,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'UPCOMING TOPIC',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              if (nextTopic.dateStr.isNotEmpty)
                Text(
                  nextTopic.dateStr,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${nextTopic.subject}: ${nextTopic.topic}',
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (nextTopic.chapter.isNotEmpty) ...[
            const SizedBox(height: 1),
            Text(
              nextTopic.chapter,
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTodaySchedule(List<ScheduleItemModel> schedule) {
    return Container(
      width: double.infinity,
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
            children: const [
              Icon(Icons.schedule_rounded, size: 14, color: AppColors.tealDark),
              SizedBox(width: 6),
              Text(
                "TODAY'S CLASSES",
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...schedule.take(3).map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.subject,
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    item.period,
                    style: const TextStyle(
                      color: AppColors.tealDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 3. SEARCH & FILTER ROW
  // -------------------------------------------------------------
  Widget _buildSearchAndFilters() {
    return Column(
      children: [
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 12.5, color: AppColors.deepForest),
            decoration: InputDecoration(
              hintText: 'Search subjects or courses...',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 16,
                color: AppColors.tealDark,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: ['All', 'In Progress', 'Completed'].map((filter) {
            final isSelected = _selectedFilter == filter;
            return GestureDetector(
              onTap: () => setState(() => _selectedFilter = filter),
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.deepForest : AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected ? AppColors.deepForest : AppColors.border,
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // 4. UNIFIED COURSE CARD (NO TRUNCATION, CLEAR METRICS)
  // -------------------------------------------------------------
  Widget _buildCourseCard({
    required String subjectName,
    required String grade,
    required int percent,
    required String topicsText,
    required Color color,
    required IconData icon,
  }) {
    final frac = (percent / 100).clamp(0.0, 1.0);
    final isCompleted = percent >= 100;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subjectName,
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (grade.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              grade,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          topicsText,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isCompleted ? AppColors.successGreen : color,
                  ),
                ),
                child: Text(
                  '$percent%',
                  style: TextStyle(
                    color: isCompleted ? AppColors.successGreen : color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 5.5,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                isCompleted ? AppColors.successGreen : AppColors.tealDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: const [
          Icon(Icons.search_off_rounded, size: 24, color: AppColors.textMuted),
          SizedBox(height: 6),
          Text(
            'No courses found matching your filter.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // LOADING SKELETON
  // -------------------------------------------------------------
  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(
            3,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              height: 75,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
