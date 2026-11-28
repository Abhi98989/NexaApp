import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/lesson_plan_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/my_class_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/presentation/widgets/chapter_form_sheet.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/presentation/widgets/topic_form_sheet.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/provider/my_class_provider.dart';

class ClassChapterListScreen extends StatefulWidget {
  const ClassChapterListScreen({super.key});

  @override
  State<ClassChapterListScreen> createState() => _ClassChapterListScreenState();
}

class _ClassChapterListScreenState extends State<ClassChapterListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final MyClassProvider _provider;

  String? _classId;
  String _screenTitle = 'Class Syllabus';
  bool _initialized = false;
  String _statusFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _provider = MyClassProvider()..addListener(_onProviderUpdate);
  }

  String? get _effectiveClassId {
    if (_classId != null &&
        _classId!.isNotEmpty &&
        _classId != 'mock_physics') {
      return _classId;
    }
    final infoId = _provider.currentLessonPlan?.classInfo?.assignmentId;
    if (infoId != null && infoId.isNotEmpty) {
      return infoId;
    }
    return _classId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is MyClassModel) {
        _classId = args.id;
        _screenTitle = '${args.fullClassName} • ${args.subject}';
      } else if (args is ClassDetailedInfoModel) {
        _classId = args.assignmentId.isNotEmpty
            ? args.assignmentId
            : args.classId;
        _screenTitle = '${args.fullClassName} • ${args.subjectName}';
      } else if (args is Map) {
        _classId =
            args['assignment_id']?.toString() ??
            args['assignmentId']?.toString() ??
            args['id']?.toString() ??
            args['classId']?.toString();
        _screenTitle = args['title']?.toString() ?? 'Class Syllabus';
      }

      if (_effectiveClassId != null && _effectiveClassId!.isNotEmpty) {
        _provider.loadLessonPlan(_effectiveClassId!);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _provider.removeListener(_onProviderUpdate);
    _provider.dispose();
    super.dispose();
  }

  void _onProviderUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    final targetId = _effectiveClassId;
    if (targetId != null && targetId.isNotEmpty) {
      await _provider.loadLessonPlan(targetId);
    }
  }

  // ==========================
  // Chapter Actions
  // ==========================

  Future<void> _openAddChapterSheet() async {
    final chapters = _provider.currentLessonPlan?.chapters ?? [];
    final result = await ChapterFormSheet.show(
      context,
      existingChapters: chapters,
    );
    if (result == null) return;

    final targetId = _effectiveClassId;
    if (targetId == null || targetId.isEmpty) {
      if (mounted) {
        AppSnackbar.showError(context, 'Unable to identify class assignment');
      }
      return;
    }

    final success = await _provider.addChapter(
      targetId,
      title: result.title,
      description: result.description,
      startDate: result.startDate,
      endDate: result.endDate,
      allocatedPeriods: result.allocatedPeriods,
    );

    if (mounted) {
      if (success) {
        AppSnackbar.showSuccess(context, 'Chapter added successfully');
      } else {
        AppSnackbar.showError(
          context,
          _provider.lessonPlanError ?? 'Failed to add chapter',
        );
      }
    }
  }

  Future<void> _openEditChapterSheet(LessonPlanChapterModel chapter) async {
    final chapters = _provider.currentLessonPlan?.chapters ?? [];
    final result = await ChapterFormSheet.show(
      context,
      chapter: chapter,
      existingChapters: chapters,
    );
    if (result == null) return;

    final targetId = _effectiveClassId;
    if (targetId == null || targetId.isEmpty) return;

    final success = await _provider.updateChapter(
      targetId,
      chapterId: chapter.id,
      title: result.title,
      description: result.description,
      startDate: result.startDate,
      endDate: result.endDate,
      allocatedPeriods: result.allocatedPeriods,
    );

    if (mounted) {
      if (success) {
        AppSnackbar.showSuccess(context, 'Chapter updated successfully');
      } else {
        AppSnackbar.showError(
          context,
          _provider.lessonPlanError ?? 'Failed to update chapter',
        );
      }
    }
  }

  Future<void> _confirmDeleteChapter(LessonPlanChapterModel chapter) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text(
          'Delete Chapter',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${chapter.title}" and its ${chapter.topics.length} topics?',
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    final targetId = _effectiveClassId;
    if (confirm == true && targetId != null) {
      final success = await _provider.deleteChapter(targetId, chapter.id);
      if (mounted) {
        if (success) {
          AppSnackbar.showSuccess(context, 'Chapter deleted');
        } else {
          AppSnackbar.showError(
            context,
            _provider.lessonPlanError ?? 'Failed to delete chapter',
          );
        }
      }
    }
  }

  // ==========================
  // Topic Actions
  // ==========================

  Future<void> _openAddTopicSheet(LessonPlanChapterModel chapter) async {
    final result = await TopicFormSheet.show(
      context,
      chapterTitle: chapter.title,
    );
    final targetId = _effectiveClassId;
    if (result == null || targetId == null) return;

    final success = await _provider.addTopic(
      targetId,
      chapterId: chapter.id,
      title: result.title,
      description: result.description,
      plannedDate: result.plannedDate,
      actualDate: result.actualDate,
      allocatedPeriods: result.allocatedPeriods,
    );

    if (mounted) {
      if (success) {
        AppSnackbar.showSuccess(context, 'Topic added successfully');
      } else {
        AppSnackbar.showError(
          context,
          _provider.lessonPlanError ?? 'Failed to add topic',
        );
      }
    }
  }

  Future<void> _openEditTopicSheet(
    String chapterTitle,
    LessonPlanTopicModel topic,
  ) async {
    final result = await TopicFormSheet.show(
      context,
      chapterTitle: chapterTitle,
      topic: topic,
    );
    final targetId = _effectiveClassId;
    if (result == null || targetId == null) return;

    final success = await _provider.updateTopic(
      targetId,
      topicId: topic.id,
      title: result.title,
      description: result.description,
      plannedDate: result.plannedDate,
      actualDate: result.actualDate,
      allocatedPeriods: result.allocatedPeriods,
    );

    if (mounted) {
      if (success) {
        AppSnackbar.showSuccess(context, 'Topic updated successfully');
      } else {
        AppSnackbar.showError(
          context,
          _provider.lessonPlanError ?? 'Failed to update topic',
        );
      }
    }
  }

  Future<void> _confirmDeleteTopic(LessonPlanTopicModel topic) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text(
          'Delete Topic',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Are you sure you want to remove "${topic.title}"?',
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    final targetId = _effectiveClassId;
    if (confirm == true && targetId != null) {
      final success = await _provider.deleteTopic(targetId, topic.id);
      if (mounted) {
        if (success) {
          AppSnackbar.showSuccess(context, 'Topic deleted');
        } else {
          AppSnackbar.showError(
            context,
            _provider.lessonPlanError ?? 'Failed to delete topic',
          );
        }
      }
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF16A34A);
      case 'in_progress':
      case 'in-progress':
        return const Color(0xFF2563EB);
      case 'delayed':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _provider.currentLessonPlan;
    final chapters = plan?.chapters ?? [];
    final overallProgress = plan?.overallProgress ?? 0.0;
    final showFab = chapters.isNotEmpty && _tabController.index == 0;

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
        title: Text(
          _screenTitle,
          style: const TextStyle(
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
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: _openAddChapterSheet,
              backgroundColor: const Color(0xFF005C4A),
              foregroundColor: Colors.white,
              elevation: 0,
              highlightElevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Add Chapter',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            )
          : null,
      body: SafeArea(
        child: _provider.isLoadingLessonPlan
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF005C4A)),
              )
            : chapters.isEmpty
            ? _buildEmptyState()
            : Column(
                children: [
                  const SizedBox(height: 12),
                  // Syllabus Progress & Summary Card
                  _buildHeaderProgressCard(chapters, overallProgress),
                  const SizedBox(height: 10),

                  // Clean Segmented Tabs
                  _buildTabBar(),
                  const SizedBox(height: 10),

                  // Status Filter Chips
                  _buildFilterChips(chapters),
                  const SizedBox(height: 8),

                  // Tab View
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildChapterListTab(chapters),
                        _buildTopicsOverviewTab(chapters),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ==========================
  // Header Progress Card
  // ==========================

  Widget _buildHeaderProgressCard(
    List<LessonPlanChapterModel> chapters,
    double overallProgress,
  ) {
    int totalTopics = 0;
    int completedTopics = 0;
    int totalPeriods = 0;

    for (final c in chapters) {
      totalTopics += c.topics.length;
      completedTopics += c.completedTopicsCount;
      totalPeriods += c.allocatedPeriods ?? 0;
    }

    final percentInt = (overallProgress * 100).toInt();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Syllabus Coverage',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2.5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$percentInt% Completed',
                  style: const TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: overallProgress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF16A34A),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Chapters', '${chapters.length}'),
              _buildStatItem('Topics', '$completedTopics / $totalTopics'),
              _buildStatItem('Total Periods', '$totalPeriods'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  // ==========================
  // Tab Bar
  // ==========================

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      height: 34,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: const Color(0xFF005C4A),
          borderRadius: BorderRadius.circular(5),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF64748B),
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        tabs: const [
          Tab(height: 28, text: 'Chapters'),
          Tab(height: 28, text: 'Topics Overview'),
        ],
      ),
    );
  }

  // ==========================
  // Status Filter Chips
  // ==========================

  Widget _buildFilterChips(List<LessonPlanChapterModel> chapters) {
    final inProgressCount = chapters
        .where((c) => c.derivedStatus == 'in-progress')
        .length;
    final upcomingCount = chapters
        .where((c) => c.derivedStatus == 'upcoming')
        .length;
    final completedCount = chapters
        .where((c) => c.derivedStatus == 'completed')
        .length;

    final filters = [
      {'key': 'ALL', 'label': 'All', 'count': chapters.length},
      {'key': 'in-progress', 'label': 'In Progress', 'count': inProgressCount},
      {'key': 'upcoming', 'label': 'Upcoming', 'count': upcomingCount},
      {'key': 'completed', 'label': 'Completed', 'count': completedCount},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: filters.map((f) {
          final isSelected = _statusFilter == f['key'];
          final count = f['count'] as int;

          return Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () {
                setState(() => _statusFilter = f['key'] as String);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF005C4A) : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF005C4A)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      f['label'] as String,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF0F172A),
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF64748B),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================
  // Tab 1: Chapter List
  // ==========================

  Widget _buildChapterListTab(List<LessonPlanChapterModel> chapters) {
    final filtered = _statusFilter == 'ALL'
        ? chapters
        : chapters.where((c) => c.derivedStatus == _statusFilter).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.filter_list_off_rounded,
                size: 36,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(height: 8),
              Text(
                'No ${_statusFilter.replaceAll('-', ' ')} chapters found',
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => setState(() => _statusFilter = 'ALL'),
                child: const Text(
                  'Clear Filter',
                  style: TextStyle(color: Color(0xFF005C4A)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
      itemCount: filtered.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) =>
          _buildChapterCard(filtered[index], index + 1),
    );
  }

  String _formatFriendlyDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    try {
      final trimmed = raw.trim();
      final dt = DateTime.tryParse(trimmed);
      if (dt == null) return trimmed.split('T').first;
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw.split('T').first;
    }
  }

  String _formatDateRange(String? start, String? end) {
    if (start == null || start.trim().isEmpty) return '';
    if (end == null || end.trim().isEmpty) return _formatFriendlyDate(start);

    final sDt = DateTime.tryParse(start.trim());
    final eDt = DateTime.tryParse(end.trim());

    if (sDt != null && eDt != null) {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final sMonth = months[sDt.month - 1];
      final eMonth = months[eDt.month - 1];
      if (sDt.year == eDt.year) {
        if (sDt.month == eDt.month && sDt.day == eDt.day) {
          return '${sDt.day} $sMonth ${sDt.year}';
        }
        return '${sDt.day} $sMonth → ${eDt.day} $eMonth ${sDt.year}';
      }
      return '${sDt.day} $sMonth ${sDt.year} → ${eDt.day} $eMonth ${eDt.year}';
    }

    final s = _formatFriendlyDate(start);
    final e = _formatFriendlyDate(end);
    return s == e ? s : '$s → $e';
  }

  Widget _buildChapterCard(LessonPlanChapterModel chapter, int index) {
    final percent = (chapter.progressPercentage * 100).toInt();
    final isDone = percent == 100;
    final statusColor = isDone
        ? const Color(0xFF16A34A)
        : (percent > 0 ? const Color(0xFF2563EB) : const Color(0xFF64748B));

    final dateInfo = _formatDateRange(chapter.startDate, chapter.endDate);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isDone ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              '$index',
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          title: Text(
            chapter.title,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$percent%',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz,
                  size: 18,
                  color: Color(0xFF94A3B8),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                onSelected: (val) {
                  if (val == 'add_topic') {
                    _openAddTopicSheet(chapter);
                  } else if (val == 'edit') {
                    _openEditChapterSheet(chapter);
                  } else if (val == 'delete') {
                    _confirmDeleteChapter(chapter);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'add_topic',
                    height: 34,
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          size: 15,
                          color: Color(0xFF005C4A),
                        ),
                        SizedBox(width: 8),
                        Text('Add Topic', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    height: 34,
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 15,
                          color: Color(0xFF005C4A),
                        ),
                        SizedBox(width: 8),
                        Text('Edit Chapter', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    height: 34,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 15,
                          color: Color(0xFFDC2626),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Delete Chapter',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 2,
                children: [
                  Text(
                    '${chapter.topics.length} topics • ${chapter.allocatedPeriods ?? 4} periods',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (dateInfo.isNotEmpty)
                    Text(
                      '• $dateInfo',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: chapter.progressPercentage,
                  minHeight: 3,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              ),
            ],
          ),
          children: [
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Description if available
            if (chapter.description != null && chapter.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    chapter.description!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Topics (${chapter.topics.length})',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            if (chapter.topics.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                child: InkWell(
                  onTap: () => _openAddTopicSheet(chapter),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 14,
                          color: Color(0xFF005C4A),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Add Topic',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF005C4A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...chapter.topics.map((t) => _buildTopicTile(chapter, t)),

            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicTile(
    LessonPlanChapterModel chapter,
    LessonPlanTopicModel topic,
  ) {
    String timing = '';
    if (topic.actualDate != null && topic.actualDate!.isNotEmpty) {
      timing = 'Started: ${_formatFriendlyDate(topic.actualDate)}';
    } else if (topic.plannedDate != null && topic.plannedDate!.isNotEmpty) {
      timing = 'Planned: ${_formatFriendlyDate(topic.plannedDate)}';
    }
    if (topic.allocatedPeriods != null) {
      timing += timing.isNotEmpty
          ? ' • ${topic.allocatedPeriods} periods'
          : '${topic.allocatedPeriods} periods';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              final targetId = _effectiveClassId;
              if (targetId != null) {
                _provider.toggleTopicCompletion(
                  targetId,
                  topic.id,
                  topic.isCompleted,
                );
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Icon(
                topic.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: topic.isCompleted
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF94A3B8),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic.title,
                  style: TextStyle(
                    color: const Color(0xFF0F172A),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    decoration: topic.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (timing.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    timing,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            decoration: BoxDecoration(
              color: _statusColor(topic.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              topic.status.toUpperCase(),
              style: TextStyle(
                color: _statusColor(topic.status),
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_horiz,
              size: 16,
              color: Color(0xFF94A3B8),
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            onSelected: (val) {
              if (val == 'edit') {
                _openEditTopicSheet(chapter.title, topic);
              } else if (val == 'delete') {
                _confirmDeleteTopic(topic);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                height: 32,
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: Color(0xFF005C4A),
                    ),
                    SizedBox(width: 6),
                    Text('Edit Topic', style: TextStyle(fontSize: 11.5)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                height: 32,
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 14,
                      color: Color(0xFFDC2626),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Delete Topic',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFDC2626),
                      ),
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

  // ==========================
  // Tab 2: Topics Overview
  // ==========================

  Widget _buildTopicsOverviewTab(List<LessonPlanChapterModel> chapters) {
    final filteredChapters = _statusFilter == 'ALL'
        ? chapters
        : chapters.where((c) => c.derivedStatus == _statusFilter).toList();

    final allTopics = <Map<String, dynamic>>[];
    for (final ch in filteredChapters) {
      for (final t in ch.topics) {
        allTopics.add({'chapter': ch, 'topic': t});
      }
    }

    if (allTopics.isEmpty) {
      return const Center(
        child: Text(
          'No topics found.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
      itemCount: allTopics.length,
      separatorBuilder: (context, index) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final item = allTopics[index];
        final chapter = item['chapter'] as LessonPlanChapterModel;
        final topic = item['topic'] as LessonPlanTopicModel;

        String timing = '';
        if (topic.actualDate != null && topic.actualDate!.isNotEmpty) {
          timing = 'Started: ${_formatFriendlyDate(topic.actualDate)}';
        } else if (topic.plannedDate != null && topic.plannedDate!.isNotEmpty) {
          timing = 'Planned: ${_formatFriendlyDate(topic.plannedDate)}';
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  final targetId = _effectiveClassId;
                  if (targetId != null) {
                    _provider.toggleTopicCompletion(
                      targetId,
                      topic.id,
                      topic.isCompleted,
                    );
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Icon(
                    topic.isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: topic.isCompleted
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF94A3B8),
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: TextStyle(
                        color: const Color(0xFF0F172A),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        decoration: topic.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      timing.isNotEmpty
                          ? '${chapter.title} • $timing'
                          : chapter.title,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(topic.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  topic.status.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor(topic.status),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz,
                  size: 16,
                  color: Color(0xFF94A3B8),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                onSelected: (val) {
                  if (val == 'edit') {
                    _openEditTopicSheet(chapter.title, topic);
                  } else if (val == 'delete') {
                    _confirmDeleteTopic(topic);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    height: 32,
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: Color(0xFF005C4A),
                        ),
                        SizedBox(width: 6),
                        Text('Edit Topic', style: TextStyle(fontSize: 11.5)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    height: 32,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 14,
                          color: Color(0xFFDC2626),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Delete Topic',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================
  // Empty State
  // ==========================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF005C4A).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.menu_book_rounded,
                size: 28,
                color: Color(0xFF005C4A),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Chapters Added Yet',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Start building your syllabus and lesson plan by adding the first chapter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _openAddChapterSheet,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Add First Chapter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005C4A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
