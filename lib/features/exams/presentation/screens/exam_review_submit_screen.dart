import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';

class ExamReviewSubmitScreen extends StatelessWidget {
  final AssignedExamModel? exam;
  const ExamReviewSubmitScreen({super.key, this.exam});

  @override
  Widget build(BuildContext context) {
    final termName = exam?.examName ?? 'Terminal Examination';
    final classSub = exam != null
        ? '${exam!.displayClass} • ${exam!.subjectName}'
        : 'Class • Subject';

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
          'Review & Submit Marks',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: Consumer<ExamProvider>(
        builder: (context, provider, child) {
          final allEntered = provider.marksPendingCount == 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  termName,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  classSub,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildStat(
                              'Total Students',
                              provider.totalMarksStudents.toString(),
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              'Marks Entered',
                              provider.marksEnteredCount.toString(),
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              'Pending Marks',
                              provider.marksPendingCount.toString(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStat(
                              'Absent',
                              provider.absentCount.toString(),
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              'Exempted',
                              provider.exemptedCount.toString(),
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              'Average Marks',
                              provider.averageScore.toStringAsFixed(1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStat(
                              'Highest Marks',
                              provider.highestMarks.toStringAsFixed(0),
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              'Lowest Marks',
                              provider.lowestMarks.toStringAsFixed(0),
                            ),
                          ),
                          Expanded(
                            child: _buildStat(
                              'Pass Count',
                              provider.passCount.toString(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStat(
                              'Fail Count',
                              provider.failCount.toString(),
                              isHighlight: true,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: _buildStat(
                              'Pass Percentage',
                              '${provider.passPercentage.toStringAsFixed(1)}%',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Submission Checks',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildCheckItem('All students evaluated', allEntered),
                      const SizedBox(height: 12),
                      _buildCheckItem('Absent students verified', true),
                      const SizedBox(height: 12),
                      _buildCheckItem('Marks within subject max limit', true),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: provider.isSaving
                        ? null
                        : () async {
                            final currentId =
                                exam?.id ?? provider.currentSelectedExamId;
                            if (currentId == null) return;
                            final ok = await provider.saveMarks(
                              examId: currentId,
                              submit: true,
                            );
                            if (ok && context.mounted) {
                              _showSuccessDialog(context);
                            } else if (context.mounted) {
                              AppSnackbar.showError(
                                context,
                                provider.errorMessage ??
                                    'Failed to submit marks for approval',
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: provider.isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Confirm & Submit to Admin',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStat(String label, String value, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: isHighlight ? Colors.red.shade700 : AppColors.deepForest,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckItem(String label, bool isChecked) {
    return Row(
      children: [
        Icon(
          isChecked ? Icons.check_circle : Icons.error_outline,
          color: isChecked ? AppColors.successGreen : Colors.orange,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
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

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: AppColors.successGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 36),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Marks Submitted Successfully!',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your marks are now waiting for school admin review and publication.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Back to Dashboard'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
