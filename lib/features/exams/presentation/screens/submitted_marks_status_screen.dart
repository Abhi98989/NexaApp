import 'package:material_ui/material_ui.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import 'package:intl/intl.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../model/exam_models.dart';
import 'exam_marks_entry_screen.dart';

class SubmittedMarksStatusScreen extends StatelessWidget {
  final AssignedExamModel exam;

  const SubmittedMarksStatusScreen({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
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
          'Submission Status',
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
            _buildStatusBanner(),
            const SizedBox(height: 24),
            _buildHeaderCard(),
            const SizedBox(height: 24),
            _buildOverviewRow(),
            if (exam.adminRemarks != null ||
                exam.correctionMessage != null) ...[
              const SizedBox(height: 24),
              _buildFeedbackSection(),
            ],
            const SizedBox(height: 24),
            const Text(
              'Approval History',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildApprovalHistory(),
            const SizedBox(height: 32),
            _buildActionButtons(context),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    Color bannerColor;
    IconData bannerIcon;
    String bannerTitle;
    String bannerSubtitle;

    switch (exam.status) {
      case 'Returned for Correction':
        bannerColor = Colors.red;
        bannerIcon = Icons.error_outline;
        bannerTitle = 'Returned for Correction';
        bannerSubtitle = 'Please review the admin remarks and resubmit.';
        break;
      case 'Approved':
      case 'Published':
        bannerColor = AppColors.successGreen;
        bannerIcon = Icons.check_circle_outline;
        bannerTitle = exam.status;
        bannerSubtitle = 'Marks have been successfully verified.';
        break;
      case 'Waiting for Approval':
      case 'Submitted':
      default:
        bannerColor = AppColors.mustardGold;
        bannerIcon = Icons.hourglass_empty;
        bannerTitle = 'Waiting for Approval';
        bannerSubtitle = 'Marks are currently under review.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bannerColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: bannerColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(bannerIcon, color: bannerColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bannerTitle,
                  style: TextStyle(
                    color: bannerColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bannerSubtitle,
                  style: TextStyle(
                    color: bannerColor.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exam.examName,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Class', exam.className),
          const SizedBox(height: 8),
          _buildInfoRow('Subject', exam.subjectName),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Submitted On',
            exam.submissionDate != null
                ? DateFormat(
                    'dd MMM yyyy, hh:mm a',
                  ).format(exam.submissionDate!)
                : 'Not Available',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total\nStudents',
            exam.totalStudents.toString(),
            Icons.groups_outlined,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Marks\nEntered',
            exam.entryProgress.toString(),
            Icons.edit_note,
            AppColors.tealDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Absent\nStudents',
            exam.absentStudentsCount.toString(),
            Icons.person_off_outlined,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.feedback_outlined, color: Colors.red, size: 20),
              SizedBox(width: 8),
              Text(
                'Admin Remarks',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (exam.correctionMessage != null) ...[
            Text(
              exam.correctionMessage!,
              style: TextStyle(
                color: Colors.red.shade900,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (exam.adminRemarks != null)
            Text(
              exam.adminRemarks!,
              style: TextStyle(
                color: Colors.red.shade800,
                fontSize: 14,
                height: 1.4,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildApprovalHistory() {
    final history = exam.approvalHistory ?? [];
    if (history.isEmpty) {
      return const Text(
        'No history available.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final item = history[index];
          final isLast = index == history.length - 1;

          Color dotColor;
          if (item.status == 'Returned for Correction') {
            dotColor = Colors.red;
          } else if (item.status == 'Approved' || item.status == 'Published') {
            dotColor = AppColors.successGreen;
          } else {
            dotColor = AppColors.tealDark;
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Container(width: 2, height: 40, color: AppColors.border),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.status,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            NepaliDateHelper.formatDual(item.date),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                      if (item.actor != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'By ${item.actor}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        if (exam.status == 'Returned for Correction') ...[
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.edit_note),
              label: const Text(
                'Edit Marks',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExamMarksEntryScreen(exam: exam),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.deepForest,
              side: const BorderSide(color: AppColors.border, width: 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.download_rounded),
            label: const Text(
              'Download Submitted Marks Sheet',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              AppSnackbar.showInfo(context, 'Downloading marks sheet...');
            },
          ),
        ),
      ],
    );
  }
}
