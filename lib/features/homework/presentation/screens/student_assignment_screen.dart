import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/router/app_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import '../../../../../core/utils/file_picker_helper.dart';
import '../../../../../core/utils/ui_helpers.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../../../core/widgets/offline_banner.dart';
import '../../model/student_assignment_model.dart';
import '../../provider/student_assignment_provider.dart';

class StudentAssignmentScreen extends StatefulWidget {
  const StudentAssignmentScreen({super.key});

  @override
  State<StudentAssignmentScreen> createState() =>
      _StudentAssignmentScreenState();
}

class _StudentAssignmentScreenState extends State<StudentAssignmentScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentAssignmentProvider>().fetchAssignments();
    });
  }

  @override
  void dispose() {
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
        backgroundColor: Colors.white,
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
          'My Assignments & Tasks',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          Consumer<StudentAssignmentProvider>(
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
                            final count = await provider
                                .syncOfflineSubmissions();
                            if (context.mounted && count > 0) {
                              AppSnackbar.showSuccess(
                                context,
                                'Synced $count submissions!',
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
            onPressed: () =>
                context.read<StudentAssignmentProvider>().fetchAssignments(),
          ),
        ],
      ),
      body: Consumer<StudentAssignmentProvider>(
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
                        _buildSummaryRow(provider),
                        const SizedBox(height: 14),

                        // Search Bar
                        _buildSearchBar(provider),
                        const SizedBox(height: 10),

                        // Filter Tabs
                        _buildFilterTabs(provider),
                        const SizedBox(height: 14),

                        if (provider.error != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFFCA5A5),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    provider.error!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Assignments List
                if (list.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    sliver: SliverToBoxAdapter(child: _buildEmptyState()),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 30),
                    sliver: SliverList.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildAssignmentCard(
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

  Widget _buildSummaryRow(StudentAssignmentProvider provider) {
    return Row(
      children: [
        _buildStatTile(
          label: 'Total Tasks',
          count: '${provider.totalCount}',
          icon: Icons.assignment_outlined,
          color: const Color(0xFF0F766E),
          bg: const Color(0xFFE6F4EA),
        ),
        const SizedBox(width: 8),
        _buildStatTile(
          label: 'To-Do',
          count: '${provider.todoCount}',
          icon: Icons.pending_actions_rounded,
          color: const Color(0xFFD97706),
          bg: const Color(0xFFFEF3C7),
        ),
        const SizedBox(width: 8),
        _buildStatTile(
          label: 'Completed',
          count: '${provider.submittedCount + provider.gradedCount}',
          icon: Icons.check_circle_outline_rounded,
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
          border: Border.all(color: AppColors.border),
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

  Widget _buildSearchBar(StudentAssignmentProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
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
              onChanged: (val) => provider.setSearchQuery(val),
              style: const TextStyle(fontSize: 13, color: AppColors.deepForest),
              decoration: const InputDecoration(
                hintText: 'Search subject, title, teacher...',
                hintStyle: TextStyle(fontSize: 12, color: AppColors.textMuted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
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

  Widget _buildFilterTabs(StudentAssignmentProvider provider) {
    final filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'TODO', 'label': 'To-Do'},
      {'key': 'SUBMITTED', 'label': 'Submitted'},
      {'key': 'GRADED', 'label': 'Graded'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = provider.filterTab == f['key'];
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
                  color: isSelected ? AppColors.deepForest : AppColors.border,
                ),
              ),
              showCheckmark: false,
              onSelected: (selected) {
                if (selected) {
                  provider.setFilterTab(f['key']!);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAssignmentCard(
    BuildContext context,
    StudentAssignmentModel item,
    StudentAssignmentProvider provider,
  ) {
    final isSubmitted = item.isSubmitted;
    final isGraded = item.isGraded;
    final isOverdue = item.isOverdue;

    final parsedDue = item.dueDate != null
        ? DateTime.tryParse(item.dueDate!)
        : null;
    final isPastDueDate =
        parsedDue != null && DateTime.now().isAfter(parsedDue);
    final canEdit = !item.isGraded && (!item.isSubmitted || !isPastDueDate);
    final Color statusColor = isGraded
        ? const Color(0xFF0284C7)
        : (isSubmitted
              ? const Color(0xFF0F766E)
              : (isOverdue
                    ? const Color(0xFFDC2626)
                    : const Color(0xFFD97706)));

    final Color statusBg = statusColor.withValues(alpha: 0.1);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openSubmitSheet(context, item, provider),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row (Subject Badge, Optional Score Badge & Status Pill)
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F4EA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.subjectName,
                        style: const TextStyle(
                          color: Color(0xFF0F766E),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const Spacer(),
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
                  if (item.obtainedMarks != null) ...[
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Text(
                        'Score: ${item.obtainedMarks! % 1 == 0 ? item.obtainedMarks!.toInt() : item.obtainedMarks}${item.totalMarks != null ? '/${item.totalMarks}' : ''}',
                        style: const TextStyle(
                          color: Color(0xFF166534),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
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
                      item.displayStatus.toUpperCase(),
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

              // Title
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

              // Due date and Total Marks
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 13,
                    color: isOverdue ? Colors.red : AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _formatDate(item.dueDate),
                      style: TextStyle(
                        color: isOverdue ? Colors.red : AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: isOverdue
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
                        borderRadius: BorderRadius.circular(8),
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
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Teacher: ${item.teacherName}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  if (item.attachments.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.attach_file_rounded,
                          size: 13,
                          color: Color(0xFF0F766E),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${item.attachments.length} resource${item.attachments.length > 1 ? 's' : ''}',
                          style: const TextStyle(
                            color: Color(0xFF0F766E),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 10),

              // Action Submit / View Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openSubmitSheet(context, item, provider),
                  icon: Icon(
                    isSubmitted
                        ? (isGraded
                              ? Icons.verified_rounded
                              : Icons.check_circle_outline_rounded)
                        : Icons.upload_file_rounded,
                    size: 15,
                  ),
                  label: Text(
                    !canEdit
                        ? (item.isGraded
                              ? 'View Evaluation & Feedback'
                              : 'View Submission (Locked)')
                        : (isSubmitted
                              ? 'View / Edit Submission (${item.submitCount}/3)'
                              : 'Submit Homework'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSubmitted
                        ? const Color(0xFFF0FDF4)
                        : AppColors.deepForest,
                    foregroundColor: isSubmitted
                        ? const Color(0xFF15803D)
                        : AppColors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSubmitted
                            ? const Color(0xFFBBF7D0)
                            : Colors.transparent,
                      ),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSubmitSheet(
    BuildContext context,
    StudentAssignmentModel item,
    StudentAssignmentProvider provider,
  ) {
    final textController = TextEditingController(
      text: item.submissionText ?? '',
    );
    List<PlatformFile> pickedFiles = [];
    final parsedDue = item.dueDate != null
        ? DateTime.tryParse(item.dueDate!)
        : null;
    final isPastDueDate =
        parsedDue != null && DateTime.now().isAfter(parsedDue);
    final canEdit = !item.isGraded && (!item.isSubmitted || !isPastDueDate);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setStateBottomSheet) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88,
                ),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE6F4EA),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          item.subjectName,
                                          style: const TextStyle(
                                            color: Color(0xFF0F766E),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    if (item.teacherName.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Teacher: ${item.teacherName}',
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 11,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    color: AppColors.deepForest,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Due: ${_formatDate(item.dueDate)}${item.totalMarks != null ? ' • ${item.totalMarks} Marks' : ''}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Plan in Study Planner',
                                icon: const Icon(
                                  Icons.edit_calendar_rounded,
                                  size: 19,
                                  color: AppColors.tealDark,
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                    context,
                                    AppRouter.studyPlanner,
                                    arguments: {
                                      'initialTab': 0,
                                      'subject': item.subjectName,
                                    },
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 20),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Description
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Text(
                            item.description,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 12.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],

                      // Teacher Reference Attachments
                      if (item.attachments.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Teacher Reference Files (${item.attachments.length})',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: item.attachments.map((att) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(8),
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
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () => UiHelpers.viewFileUrl(
                                      att.fileUrl,
                                      context: context,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F2FE),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.visibility_rounded,
                                            size: 12,
                                            color: Color(0xFF0284C7),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'View',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0284C7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () => UiHelpers.downloadFileUrl(
                                      att.fileUrl,
                                      context: context,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6F4EA),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.download_rounded,
                                            size: 12,
                                            color: Color(0xFF0F766E),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Download',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0F766E),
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

                      // Teacher Evaluation Card (if graded/remarks)
                      if (item.obtainedMarks != null ||
                          (item.teacherRemarks != null &&
                              item.teacherRemarks!.trim().isNotEmpty)) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: Color(0xFF15803D),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Teacher Evaluation',
                                    style: TextStyle(
                                      color: Color(0xFF15803D),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (item.obtainedMarks != null) ...[
                                    const Spacer(),
                                    Text(
                                      'Score: ${item.obtainedMarks! % 1 == 0 ? item.obtainedMarks!.toInt() : item.obtainedMarks}${item.totalMarks != null ? ' / ${item.totalMarks}' : ''}',
                                      style: const TextStyle(
                                        color: Color(0xFF166534),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (item.teacherRemarks != null &&
                                  item.teacherRemarks!.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Remarks: ${item.teacherRemarks}',
                                  style: const TextStyle(
                                    color: Color(0xFF166534),
                                    fontSize: 11.5,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 14),
                      Text(
                        canEdit
                            ? 'Your Answer / Work Notes'
                            : 'Submitted Answer / Notes',
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: textController,
                        maxLines: 4,
                        readOnly: !canEdit,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.deepForest,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              'Type your answer, summary, or reference link...',
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                        ),
                      ),
                      // Existing / Previously Uploaded Files (Always Visible)
                      if (item.submissionAttachments.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          canEdit
                              ? 'Previously Uploaded Files (${item.submissionAttachments.length})'
                              : 'Submitted Files (${item.submissionAttachments.length})',
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: item.submissionAttachments.map((att) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(8),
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
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () => UiHelpers.viewFileUrl(
                                      att.fileUrl,
                                      context: context,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F2FE),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.visibility_rounded,
                                            size: 12,
                                            color: Color(0xFF0284C7),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'View',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0284C7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () => UiHelpers.downloadFileUrl(
                                      att.fileUrl,
                                      context: context,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6F4EA),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.download_rounded,
                                            size: 12,
                                            color: Color(0xFF0F766E),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Download',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0F766E),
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

                      const SizedBox(height: 16),
                      if (canEdit) ...[
                        // Pick Files UI
                        InkWell(
                          onTap: () {
                            FilePickerHelper.showAttachmentOptions(
                              context: context,
                              onFilesPicked: (files) {
                                setStateBottomSheet(() {
                                  pickedFiles.addAll(files);
                                });
                              },
                              onPhotoTaken: (photo) {
                                setStateBottomSheet(() {
                                  pickedFiles.add(photo);
                                });
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.upload_file_rounded,
                                  color: AppColors.deepForest,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Attach Files (Optional)',
                                    style: TextStyle(
                                      color: AppColors.deepForest,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 14,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (pickedFiles.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: pickedFiles.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              itemBuilder: (context, index) {
                                final file = pickedFiles[index];
                                return Material(
                                  type: MaterialType.transparency,
                                  child: ListTile(
                                    dense: true,
                                    onTap: file.path != null
                                        ? () => OpenFile.open(file.path)
                                        : null,
                                    leading: const Icon(
                                      Icons.insert_drive_file_rounded,
                                      color: Color(0xFF0F766E),
                                      size: 18,
                                    ),
                                    title: Text(
                                      file.name,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.deepForest,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        setStateBottomSheet(() {
                                          pickedFiles.removeAt(index);
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (!item.allowLateSubmission && item.isOverdue)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.lock_clock_outlined,
                                  color: Colors.red,
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Late submission is closed for this assignment.',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (canEdit && item.submitCount >= 3)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: Color(0xFFB45309),
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Maximum of 3 submissions reached for this task.',
                                    style: TextStyle(
                                      color: Color(0xFFB45309),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (canEdit)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final text = textController.text.trim();
                                    Navigator.pop(sheetContext);
                                    final success = await provider
                                        .submitAssignment(
                                          item.id,
                                          submissionText: text,
                                          isFinal: false,
                                          attachments: pickedFiles
                                              .map(
                                                (f) => {
                                                  'name': f.name,
                                                  'path': f.path ?? '',
                                                },
                                              )
                                              .toList(),
                                        );
                                    if (mounted) {
                                      if (success) {
                                        AppSnackbar.showSuccess(
                                          this.context,
                                          provider.successMessage ??
                                              'Draft saved!',
                                        );
                                      } else {
                                        AppSnackbar.showError(
                                          this.context,
                                          provider.error ??
                                              'Failed to save draft',
                                        );
                                      }
                                    }
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.deepForest,
                                    side: const BorderSide(
                                      color: Color(0xFFE5E7EB),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'Save Draft',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final text = textController.text.trim();
                                    Navigator.pop(sheetContext);
                                    final success = await provider
                                        .submitAssignment(
                                          item.id,
                                          submissionText: text,
                                          isFinal: true,
                                          attachments: pickedFiles
                                              .map(
                                                (f) => {
                                                  'name': f.name,
                                                  'path': f.path ?? '',
                                                },
                                              )
                                              .toList(),
                                        );
                                    if (mounted) {
                                      if (success) {
                                        AppSnackbar.showSuccess(
                                          this.context,
                                          provider.successMessage ??
                                              'Assignment submitted successfully!',
                                        );
                                      } else {
                                        AppSnackbar.showError(
                                          this.context,
                                          provider.error ?? 'Submission failed',
                                        );
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.deepForest,
                                    foregroundColor: AppColors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Submit Final',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: const Column(
        children: [
          Icon(
            Icons.assignment_turned_in_outlined,
            color: AppColors.textMuted,
            size: 28,
          ),
          SizedBox(height: 10),
          Text(
            'No assignments found',
            style: TextStyle(
              color: AppColors.deepForest,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'There are no homework tasks matching this filter.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
