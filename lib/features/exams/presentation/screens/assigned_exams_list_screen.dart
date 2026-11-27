import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../provider/exam_provider.dart';
import 'exam_details_screen.dart';

class AssignedExamsListScreen extends StatefulWidget {
  final bool isEmbedded;
  const AssignedExamsListScreen({super.key, this.isEmbedded = false});

  @override
  State<AssignedExamsListScreen> createState() =>
      _AssignedExamsListScreenState();
}

class _AssignedExamsListScreenState extends State<AssignedExamsListScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final allExams = provider.assignedExams;

    // Calculate counts
    final allCount = allExams.length;
    final notStartedCount = allExams
        .where((e) => e.status == 'Not Started')
        .length;
    final inProgressCount = allExams
        .where((e) => e.status == 'In Progress')
        .length;
    final submittedCount = allExams
        .where((e) => e.status != 'Not Started' && e.status != 'In Progress')
        .length;

    final List<String> tabs = [
      'All ($allCount)',
      'Not Started ($notStartedCount)',
      'In Progress ($inProgressCount)',
      'Submitted ($submittedCount)',
    ];

    final bodyContent = Column(
      children: [
        if (widget.isEmbedded)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Text(
                  'Assigned Exams',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        // Custom Tab Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(tabs.length, (index) {
              final tabTitles = [
                'All',
                'Not Started',
                'In Progress',
                'Submitted',
              ];
              final isSelected =
                  provider.examTab == tabTitles[index] ||
                  (provider.examTab == 'Submitted' &&
                      tabTitles[index] == 'Submitted');
              return GestureDetector(
                onTap: () {
                  provider.setExamTab(tabTitles[index]);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isSelected
                            ? AppColors.tealDark
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.tealDark
                          : AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: provider.filteredAssignedExams.isEmpty
              ? const Center(
                  child: Text(
                    'No exams found.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: provider.filteredAssignedExams.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final exam = provider.filteredAssignedExams[index];
                    Color statusColor;
                    bool isSubmitted = false;

                    switch (exam.status) {
                      case 'Not Started':
                        statusColor = Colors.grey;
                        break;
                      case 'In Progress':
                        statusColor = Colors.orange;
                        break;
                      default:
                        statusColor = AppColors.tealDark;
                        isSubmitted = true;
                    }

                    return _buildAssignedExamCard(
                      exam.examName,
                      '${exam.className} • ${exam.subjectName}',
                      exam.status,
                      exam.totalStudents,
                      exam.totalMarks,
                      exam.entryProgress,
                      DateFormat('dd MMM yyyy').format(exam.submissionDeadline),
                      statusColor,
                      isSubmitted: isSubmitted,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExamDetailsScreen(exam: exam),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );

    if (widget.isEmbedded) {
      return Scaffold(backgroundColor: Colors.white, body: bodyContent);
    }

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
          icon: const Icon(Icons.arrow_back, color: AppColors.deepForest),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assigned Exams',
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
              Icons.filter_alt_outlined,
              color: AppColors.deepForest,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: bodyContent,
    );
  }

  Widget _buildAssignedExamCard(
    String examName,
    String classSubj,
    String status,
    int students,
    int marks,
    int entryProgress,
    String deadline,
    Color statusColor, {
    bool isSubmitted = false,
    VoidCallback? onTap,
  }) {
    final double progressPercent = students > 0
        ? entryProgress / students
        : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSubmitted
                        ? AppColors.tealDark.withValues(alpha: 0.1)
                        : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.science_outlined,
                    color: isSubmitted ? AppColors.tealDark : Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        examName,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        classSubj,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Students',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        students.toString(),
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Marks',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        marks.toString(),
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Entry Progress',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${(progressPercent * 100).toInt()}%',
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progressPercent,
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.successGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.textMuted, size: 14),
                const SizedBox(width: 6),
                Text(
                  isSubmitted
                      ? 'Submitted On: $deadline'
                      : 'Submission Deadline: $deadline',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
