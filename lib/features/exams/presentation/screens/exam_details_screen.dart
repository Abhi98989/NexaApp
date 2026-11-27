import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../model/exam_models.dart';
import '../../../../../core/constants/app_colors.dart';
import 'exam_marks_entry_screen.dart';
import 'submitted_marks_status_screen.dart';

class ExamDetailsScreen extends StatelessWidget {
  final AssignedExamModel? exam;

  const ExamDetailsScreen({super.key, this.exam});

  @override
  Widget build(BuildContext context) {
    final title = exam?.examName ?? 'Terminal Examination';
    final className = exam?.className ?? 'Class 9';
    final subject = exam?.subjectName ?? 'Subject';
    final section = exam?.sectionName ?? 'A';
    final status = exam?.status ?? 'In Progress';
    final totalMarks = exam?.totalMarks ?? 100;
    final deadlineStr = exam != null
        ? DateFormat('dd MMM yyyy').format(exam!.submissionDeadline)
        : 'Upcoming';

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
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Exam Details',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.deepForest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tealDark,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMeta('Class', className),
                      _buildMeta('Subject', subject),
                      _buildMeta('Section', section),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildDetailRow(
              Icons.event,
              'Marks Submission Deadline',
              deadlineStr,
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              Icons.grade_outlined,
              'Total Marks',
              '$totalMarks Marks',
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              Icons.people_outline,
              'Total Enrolled Students',
              '${exam?.totalStudents ?? 30} Students',
            ),
            const SizedBox(height: 14),
            _buildDetailRow(
              Icons.check_circle_outline,
              'Evaluated Count',
              '${exam?.entryProgress ?? 0} Students',
            ),
            const SizedBox(height: 24),
            const Text(
              'Teacher Instructions',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildInstructionBullet(
              'Enter marks within the configured total/theory/practical boundaries.',
            ),
            const SizedBox(height: 8),
            _buildInstructionBullet(
              'Toggle absent status for students who did not attend.',
            ),
            const SizedBox(height: 8),
            _buildInstructionBullet(
              'Save drafts as you progress, and submit when all students are marked.',
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child:
              (exam != null &&
                  (exam!.status == 'Approved' ||
                      exam!.status == 'Waiting for Approval'))
              ? ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubmittedMarksStatusScreen(exam: exam!),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'View Submission Status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                )
              : ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExamMarksEntryScreen(exam: exam),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Start / Continue Marks Entry',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildMeta(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isHighlight ? Colors.red : AppColors.deepForest,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionBullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            color: AppColors.tealDark,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
