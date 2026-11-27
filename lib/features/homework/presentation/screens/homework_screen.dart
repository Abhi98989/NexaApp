import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/ui_helpers.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../../../core/widgets/offline_banner.dart';
import '../../../../../core/router/app_router.dart';
import '../../model/homework_model.dart';
import '../../provider/homework_provider.dart';
import 'create_homework_screen.dart';
import 'homework_details_screen.dart';

class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasSearchText = false;
  HomeworkProvider? _provider;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _provider = context.read<HomeworkProvider>();
      final success = await _provider?.fetchAssignments();
      if (success == false && mounted) {
        AppSnackbar.showError(
          context,
          _provider?.error ?? 'Failed to load assignments.',
        );
      }
    });
  }

  void _onSearchChanged() {
    final hasText = _searchController.text.isNotEmpty;
    if (hasText != _hasSearchText) {
      setState(() => _hasSearchText = hasText);
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'No due date';
    try {
      final parsed = DateTime.tryParse(isoDate);
      if (parsed == null) return isoDate;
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
      final month = months[parsed.month - 1];
      final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
      final amPm = parsed.hour >= 12 ? 'PM' : 'AM';
      final minute = parsed.minute.toString().padLeft(2, '0');
      return '${parsed.day} $month ${parsed.year}, $hour:$minute $amPm';
    } catch (_) {
      return isoDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 20,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Homework & Assignments',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          Consumer<HomeworkProvider>(
            builder: (context, provider, _) {
              if (provider.pendingOfflineCount > 0) {
                return Container(
                  margin: const EdgeInsets.only(right: 6),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF3C7),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Color(0xFFFCD34D)),
                      ),
                    ),
                    onPressed: provider.isSyncing
                        ? null
                        : () async {
                            final count = await provider.syncOfflineCreations();
                            if (context.mounted && count > 0) {
                              AppSnackbar.showSuccess(
                                context,
                                'Synced $count homework creations!',
                              );
                            }
                          },
                    icon: provider.isSyncing
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFB45309),
                            ),
                          )
                        : const Icon(
                            Icons.sync_rounded,
                            size: 14,
                            color: Color(0xFFB45309),
                          ),
                    label: Text(
                      'Sync (${provider.pendingOfflineCount})',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 22,
            ),
            tooltip: 'Refresh',
            onPressed: () async {
              final success = await context
                  .read<HomeworkProvider>()
                  .fetchAssignments();
              if (!success && context.mounted) {
                AppSnackbar.showError(
                  context,
                  context.read<HomeworkProvider>().error ??
                      'Failed to refresh.',
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.createHomework);
        },
        backgroundColor: AppColors.deepForest,
        foregroundColor: AppColors.white,
        elevation: 0,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'New Assignment',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
      body: Consumer<HomeworkProvider>(
        builder: (context, provider, child) {
          if (provider.loading && provider.assignments.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.deepForest,
                strokeWidth: 2.5,
              ),
            );
          }

          final list = provider.filteredAssignments;

          return RefreshIndicator(
            color: AppColors.deepForest,
            onRefresh: provider.fetchAssignments,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (provider.isOfflineMode) ...[
                          const OfflineBanner(),
                          const SizedBox(height: 12),
                        ],
                        // KPI Overview Cards
                        _buildSummaryCards(provider),
                        const SizedBox(height: 14),

                        // Search Bar & Filter Options
                        _buildSearchBar(provider),
                        const SizedBox(height: 10),

                        // Status Filter Chips
                        _buildFilterChips(provider),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),

                // Assignment List
                if (list.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    sliver: SliverToBoxAdapter(
                      child: _buildEmptyState(provider),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 80),
                    sliver: SliverList.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildHomeworkCard(
                          context,
                          list[index],
                          provider,
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(HomeworkProvider provider) {
    return Row(
      children: [
        _buildStatTile(
          label: 'Total Active',
          count: '${provider.activeCount}',
          icon: Icons.assignment_turned_in_rounded,
          color: const Color(0xFF0F766E),
          bg: const Color(0xFFE6F4EA),
        ),
        const SizedBox(width: 8),
        _buildStatTile(
          label: 'Due Soon',
          count: '${provider.dueSoonCount}',
          icon: Icons.timer_outlined,
          color: const Color(0xFFD97706),
          bg: const Color(0xFFFEF3C7),
        ),
        const SizedBox(width: 8),
        _buildStatTile(
          label: 'Submissions',
          count: '${provider.totalSubmissionsCount}',
          icon: Icons.people_outline_rounded,
          color: const Color(0xFF0284C7),
          bg: const Color(0xFFE0F2FE),
        ),
      ],
    );
  }

  Widget _buildStatTile({
    required String label,
    required String count,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              count,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(HomeworkProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                provider.setSearchQuery(val);
              },
              style: const TextStyle(fontSize: 13, color: AppColors.deepForest),
              decoration: const InputDecoration(
                hintText: 'Search title, subject, or class...',
                hintStyle: TextStyle(fontSize: 12, color: AppColors.textMuted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          if (_hasSearchText)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                provider.setSearchQuery('');
              },
              child: const Icon(
                Icons.clear_rounded,
                color: AppColors.textMuted,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(HomeworkProvider provider) {
    final filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'PUBLISHED', 'label': 'Published'},
      {'key': 'DRAFT', 'label': 'Draft'},
      {'key': 'CLOSED', 'label': 'Closed'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = provider.filterStatus == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(
                f['label']!,
                style: TextStyle(
                  color: isSelected ? AppColors.white : AppColors.deepForest,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.deepForest,
              backgroundColor: AppColors.white,
              elevation: 0,
              pressElevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.deepForest
                      : const Color(0xFFE5E7EB),
                ),
              ),
              showCheckmark: false,
              onSelected: (selected) {
                if (selected) {
                  provider.setFilterStatus(f['key']!);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHomeworkCard(
    BuildContext context,
    TeacherHomeworkModel item,
    HomeworkProvider provider,
  ) {
    final isPublished = item.status == 'PUBLISHED';
    final isDraft = item.status == 'DRAFT';

    final Color statusColor = isPublished
        ? const Color(0xFF0F766E)
        : isDraft
        ? const Color(0xFFD97706)
        : const Color(0xFF6B7280);

    final Color statusBg = statusColor.withValues(alpha: 0.1);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HomeworkDetailsScreen(homework: item),
            ),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Badges Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4EA),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.subjectName,
                            style: const TextStyle(
                              color: Color(0xFF0F766E),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.targetClassDisplay,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (item.isOfflinePending) ...[
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 10,
                            color: Color(0xFFB45309),
                          ),
                          SizedBox(width: 3),
                          Text(
                            'PENDING SYNC',
                            style: TextStyle(
                              color: Color(0xFFB45309),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Assignment Title
              Text(
                item.title,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
              const SizedBox(height: 10),

              // Metadata row (Due Date & Marks)
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 13,
                    color: item.isOverdue ? Colors.red : AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _formatDate(item.dueDate),
                      style: TextStyle(
                        color: item.isOverdue
                            ? Colors.red
                            : AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: item.isOverdue
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (item.totalMarks != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${item.totalMarks} Marks',
                        style: const TextStyle(
                          color: Color(0xFF7E22CE),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Submission Progress Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Submissions: ${item.submittedCount} / ${item.totalStudents}',
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${(item.submissionRate * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Color(0xFF0F766E),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.submissionRate,
                      minHeight: 5,
                      backgroundColor: const Color(0xFFF3F4F6),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF0F766E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 10),

              // Actions Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _openSubmissionsSheet(context, item, provider),
                      icon: const Icon(Icons.people_outline_rounded, size: 15),
                      label: Text('Submissions (${item.submittedCount})'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F766E),
                        side: const BorderSide(color: Color(0xFF0F766E)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (val) {
                      if (val == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CreateHomeworkScreen(editModel: item),
                          ),
                        );
                      } else if (val == 'archive') {
                        _confirmArchive(context, item, provider);
                      } else if (val == 'delete') {
                        _confirmDelete(context, item, provider);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppColors.deepForest,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Edit',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'archive',
                        child: Row(
                          children: [
                            Icon(
                              Icons.archive_outlined,
                              size: 16,
                              color: AppColors.deepForest,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Archive',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: Colors.red,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String key,
    String label,
    String selectedFilter,
    Function(String) onSelect,
  ) {
    final isSelected = selectedFilter == key;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.white : AppColors.deepForest,
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.deepForest,
      backgroundColor: const Color(0xFFF3F4F6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.deepForest : const Color(0xFFE5E7EB),
        ),
      ),
      onSelected: (_) => onSelect(key),
    );
  }

  void _openEvaluationDialog(
    BuildContext context,
    TeacherHomeworkModel homework,
    TeacherSubmissionModel submission,
    HomeworkProvider provider,
  ) {
    final marksController = TextEditingController(
      text: submission.obtainedMarks != null
          ? (submission.obtainedMarks! % 1 == 0
                ? submission.obtainedMarks!.toInt().toString()
                : submission.obtainedMarks!.toString())
          : '',
    );
    final remarksController = TextEditingController(
      text: submission.teacherRemarks ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            'Evaluate ${submission.studentName}',
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (homework.totalMarks != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Maximum Assignment Marks: ${homework.totalMarks}',
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                TextField(
                  controller: marksController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Obtained Marks',
                    hintText: homework.totalMarks != null
                        ? 'Enter marks (0 - ${homework.totalMarks})'
                        : 'Enter marks',
                    prefixIcon: const Icon(
                      Icons.stars_rounded,
                      size: 20,
                      color: Color(0xFF0F766E),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: remarksController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Teacher Remarks / Feedback',
                    hintText: 'Add feedback for student...',
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 20,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final marksText = marksController.text.trim();
                double? marks;
                if (marksText.isNotEmpty) {
                  marks = double.tryParse(marksText);
                  if (marks == null || marks < 0) {
                    AppSnackbar.showError(
                      dialogCtx,
                      'Please enter a valid positive number for marks.',
                    );
                    return;
                  }
                  if (homework.totalMarks != null &&
                      marks > homework.totalMarks!) {
                    AppSnackbar.showError(
                      dialogCtx,
                      'Marks cannot exceed total marks (${homework.totalMarks}).',
                    );
                    return;
                  }
                }

                Navigator.pop(dialogCtx);

                if (submission.submissionId != null) {
                  final success = await provider.gradeSubmission(
                    homework.id,
                    submission.submissionId!,
                    obtainedMarks: marks,
                    remarks: remarksController.text.trim(),
                  );
                  if (context.mounted) {
                    if (success) {
                      AppSnackbar.showSuccess(
                        context,
                        'Evaluation saved successfully!',
                      );
                    } else {
                      AppSnackbar.showError(
                        context,
                        provider.error ?? 'Failed to evaluate submission.',
                      );
                    }
                  }
                }
              },
              icon: const Icon(
                Icons.check_rounded,
                size: 16,
                color: Colors.white,
              ),
              label: const Text(
                'Save Evaluation',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openSubmissionsSheet(
    BuildContext context,
    TeacherHomeworkModel item,
    HomeworkProvider provider,
  ) {
    provider.fetchSubmissions(item.id).then((success) {
      if (!success && context.mounted) {
        AppSnackbar.showError(
          context,
          provider.error ?? 'Failed to load submissions.',
        );
      }
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String selectedFilter = 'ALL';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: Column(
                children: [
                  // Sheet Handle
                  Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Student Submissions â€¢ ${item.targetClassDisplay}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Filter Bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _buildFilterChip(
                          'ALL',
                          'All Students',
                          selectedFilter,
                          (val) => setSheetState(() => selectedFilter = val),
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'SUBMITTED',
                          'Submitted',
                          selectedFilter,
                          (val) => setSheetState(() => selectedFilter = val),
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'CHECKED',
                          'Checked / Graded',
                          selectedFilter,
                          (val) => setSheetState(() => selectedFilter = val),
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'PENDING',
                          'Pending Submission',
                          selectedFilter,
                          (val) => setSheetState(() => selectedFilter = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  Expanded(
                    child: Consumer<HomeworkProvider>(
                      builder: (context, prov, child) {
                        if (prov.loadingSubmissions) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.deepForest,
                              strokeWidth: 2.5,
                            ),
                          );
                        }

                        final subs = prov.submissions;
                        if (subs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No students enrolled or submissions found.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          );
                        }

                        final filteredSubs = subs.where((s) {
                          if (selectedFilter == 'SUBMITTED') {
                            return s.isSubmitted && !s.isGraded;
                          } else if (selectedFilter == 'CHECKED') {
                            return s.isGraded;
                          } else if (selectedFilter == 'PENDING') {
                            return !s.isSubmitted;
                          }
                          return true;
                        }).toList();

                        if (filteredSubs.isEmpty) {
                          return Center(
                            child: Text(
                              'No students found in "$selectedFilter" category.',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredSubs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final s = filteredSubs[index];
                            final isGraded = s.isGraded;
                            final isSubmitted = s.isSubmitted;

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: const Color(
                                          0xFFE6F4EA,
                                        ),
                                        child: Text(
                                          s.studentName.isNotEmpty
                                              ? s.studentName[0]
                                              : 'S',
                                          style: const TextStyle(
                                            color: Color(0xFF0F766E),
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              s.studentName,
                                              style: const TextStyle(
                                                color: AppColors.deepForest,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              s.rollNumber != null
                                                  ? 'Roll: ${s.rollNumber}'
                                                  : 'No Roll',
                                              style: const TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 10.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isGraded
                                              ? const Color(0xFFE0F2FE)
                                              : (isSubmitted
                                                    ? const Color(0xFFE6F4EA)
                                                    : const Color(0xFFF3F4F6)),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          s.displayStatus,
                                          style: TextStyle(
                                            color: isGraded
                                                ? const Color(0xFF0284C7)
                                                : (isSubmitted
                                                      ? const Color(0xFF0F766E)
                                                      : AppColors.textMuted),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (s.submissionText != null &&
                                      s.submissionText!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      s.submissionText!,
                                      style: const TextStyle(
                                        color: AppColors.deepForest,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                  if (s.submissionAttachments.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: s.submissionAttachments.map((
                                        att,
                                      ) {
                                        return Container(
                                          margin: const EdgeInsets.only(
                                            bottom: 6,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF9FAFB),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFE5E7EB),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.insert_drive_file_rounded,
                                                size: 16,
                                                color: Color(0xFF0F766E),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  att.fileName,
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.deepForest,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              InkWell(
                                                onTap: () =>
                                                    UiHelpers.viewFileUrl(
                                                      att.fileUrl,
                                                      context: context,
                                                    ),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFE0F2FE,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: const Row(
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .visibility_rounded,
                                                        size: 12,
                                                        color: Color(
                                                          0xFF0284C7,
                                                        ),
                                                      ),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        'View',
                                                        style: TextStyle(
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Color(
                                                            0xFF0284C7,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              InkWell(
                                                onTap: () =>
                                                    UiHelpers.downloadFileUrl(
                                                      att.fileUrl,
                                                      context: context,
                                                    ),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFE6F4EA,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: const Row(
                                                    children: [
                                                      Icon(
                                                        Icons.download_rounded,
                                                        size: 12,
                                                        color: Color(
                                                          0xFF0F766E,
                                                        ),
                                                      ),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        'Download',
                                                        style: TextStyle(
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Color(
                                                            0xFF0F766E,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],

                                  // Existing Marks & Remarks Evaluation Card
                                  if (s.obtainedMarks != null ||
                                      (s.teacherRemarks != null &&
                                          s.teacherRemarks!
                                              .trim()
                                              .isNotEmpty)) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0FDF4),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFBBF7D0),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (s.obtainedMarks != null)
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.stars_rounded,
                                                  size: 14,
                                                  color: Color(0xFF16A34A),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Marks: ${s.obtainedMarks! % 1 == 0 ? s.obtainedMarks!.toInt() : s.obtainedMarks}${item.totalMarks != null ? ' / ${item.totalMarks}' : ''}',
                                                  style: const TextStyle(
                                                    color: Color(0xFF15803D),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          if (s.obtainedMarks != null &&
                                              s.teacherRemarks != null &&
                                              s.teacherRemarks!
                                                  .trim()
                                                  .isNotEmpty)
                                            const SizedBox(height: 4),
                                          if (s.teacherRemarks != null &&
                                              s.teacherRemarks!
                                                  .trim()
                                                  .isNotEmpty)
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .chat_bubble_outline_rounded,
                                                  size: 13,
                                                  color: Color(0xFF15803D),
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    'Remarks: ${s.teacherRemarks}',
                                                    style: const TextStyle(
                                                      color: Color(0xFF166534),
                                                      fontSize: 11.5,
                                                      fontStyle:
                                                          FontStyle.italic,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],

                                  if (isSubmitted) ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          _openEvaluationDialog(
                                            context,
                                            item,
                                            s,
                                            prov,
                                          );
                                        },
                                        icon: Icon(
                                          isGraded
                                              ? Icons.edit_note_rounded
                                              : Icons
                                                    .assignment_turned_in_rounded,
                                          size: 14,
                                        ),
                                        label: Text(
                                          isGraded
                                              ? 'Edit Marks / Remarks'
                                              : 'Grade Submission',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isGraded
                                              ? AppColors.adminSkySlate
                                              : const Color(0xFF0F766E),
                                          foregroundColor: AppColors.white,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmArchive(
    BuildContext context,
    TeacherHomeworkModel item,
    HomeworkProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: AppColors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.archive_outlined,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Archive Assignment?',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to archive "${item.title}"? This action can be undone later.',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await provider.archiveAssignment(item.id);
              if (context.mounted) {
                if (success) {
                  AppSnackbar.showSuccess(
                    context,
                    provider.successMessage ??
                        'Assignment archived successfully.',
                  );
                } else {
                  AppSnackbar.showError(
                    context,
                    provider.error ?? 'Failed to archive assignment.',
                  );
                }
              }
            },
            icon: const Icon(Icons.archive_outlined, size: 16),
            label: const Text(
              'Archive',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    TeacherHomeworkModel item,
    HomeworkProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Delete Assignment?',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to permanently delete "${item.title}"? All attachments and student submissions will be permanently removed. This action cannot be undone.',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await provider.deleteAssignment(item.id);
              if (context.mounted) {
                if (success) {
                  AppSnackbar.showSuccess(
                    context,
                    provider.successMessage ??
                        'Assignment deleted permanently.',
                  );
                } else {
                  AppSnackbar.showError(
                    context,
                    provider.error ?? 'Failed to delete assignment.',
                  );
                }
              }
            },
            icon: const Icon(Icons.delete_outline, size: 16),
            label: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(HomeworkProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_outlined,
              color: AppColors.textMuted,
              size: 28,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'No homework assignments found',
            style: TextStyle(
              color: AppColors.deepForest,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap the button below to assign homework to your students.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
