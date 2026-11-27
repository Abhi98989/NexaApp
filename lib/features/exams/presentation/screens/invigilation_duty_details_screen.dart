import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import 'package:intl/intl.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';
import 'exam_attendance_screen.dart';

class InvigilationDutyDetailsScreen extends StatelessWidget {
  final InvigilationDutyModel duty;

  const InvigilationDutyDetailsScreen({super.key, required this.duty});

  @override
  Widget build(BuildContext context) {
    // We watch the provider so the UI updates when we confirm duty or mark attendance
    final provider = context.watch<ExamProvider>();
    final currentDuty = provider.duties.firstWhere(
      (d) => d.id == duty.id,
      orElse: () => duty,
    );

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
          'Duty Details',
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
              Icons.report_problem_outlined,
              color: Colors.orange,
            ),
            onPressed: () {
              _showReportIssueBottomSheet(context);
            },
            tooltip: 'Report Issue',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(currentDuty),
            const SizedBox(height: 24),
            const Text(
              'Location & Logistics',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildLogisticsCard(currentDuty),
            const SizedBox(height: 24),
            const Text(
              'Duty Instructions',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInstructionsCard(currentDuty),
            const SizedBox(height: 32),
            _buildActionButtons(context, provider, currentDuty),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(InvigilationDutyModel duty) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  duty.status.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              if (duty.isDutyConfirmed)
                const Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.successGreen,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Confirmed',
                      style: TextStyle(
                        color: AppColors.successGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            duty.examName,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            duty.subjectName,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.teacherDeepForest,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE, dd MMM yyyy (AD)').format(duty.date),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      duty.formattedBsDate,
                      style: const TextStyle(
                        color: AppColors.teacherCream,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      duty.timeRange,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.7),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogisticsCard(InvigilationDutyModel duty) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            Icons.access_time_rounded,
            'Reporting Time',
            duty.reportingTime,
            isHighlight: true,
          ),
          const Divider(color: AppColors.border, height: 24),
          _buildInfoRow(Icons.meeting_room_outlined, 'Exam Room', duty.room),
          const Divider(color: AppColors.border, height: 24),
          _buildInfoRow(Icons.class_outlined, 'Assigned Class', duty.className),
          const Divider(color: AppColors.border, height: 24),
          _buildInfoRow(
            Icons.groups_outlined,
            'Student Count',
            '${duty.studentCount} Students',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isHighlight
                ? AppColors.teacherDeepForest
                : AppColors.deepForest,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInstructionsCard(InvigilationDutyModel duty) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        duty.dutyInstructions,
        style: const TextStyle(
          color: AppColors.deepForest,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    ExamProvider provider,
    InvigilationDutyModel duty,
  ) {
    return Column(
      children: [
        if (!duty.isDutyConfirmed) ...[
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
              icon: const Icon(Icons.check_circle_outline),
              label: const Text(
                'Confirm Duty',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                provider.confirmDuty(duty.id);
                AppSnackbar.showSuccess(
                  context,
                  'Duty confirmed successfully.',
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (duty.isDutyConfirmed) ...[
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: duty.isAttendanceTaken
                    ? Colors.white
                    : AppColors.teacherDeepForest,
                foregroundColor: duty.isAttendanceTaken
                    ? AppColors.successGreen
                    : Colors.white,
                side: duty.isAttendanceTaken
                    ? const BorderSide(
                        color: AppColors.successGreen,
                        width: 1.5,
                      )
                    : BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              icon: Icon(
                duty.isAttendanceTaken
                    ? Icons.how_to_reg
                    : Icons.fact_check_outlined,
              ),
              label: Text(
                duty.isAttendanceTaken
                    ? 'Attendance Submitted'
                    : 'Take Exam Attendance',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: duty.isAttendanceTaken
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExamAttendanceScreen(duty: duty),
                        ),
                      );
                    },
            ),
          ),
        ],
      ],
    );
  }

  void _showReportIssueBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 16,
            right: 16,
            top: 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Report Issue',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Describe the issue you are facing with this duty assignment:',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'E.g., I have a conflicting class at this time...',
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.teacherDeepForest,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    AppSnackbar.showInfo(
                      context,
                      'Issue reported to administration.',
                    );
                  },
                  child: const Text(
                    'Submit Report',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
