import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/ui_helpers.dart';
import '../../model/homework_model.dart';
import '../../provider/homework_provider.dart';
import 'create_homework_screen.dart';

class HomeworkDetailsScreen extends StatelessWidget {
  final TeacherHomeworkModel homework;

  const HomeworkDetailsScreen({super.key, required this.homework});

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

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PUBLISHED':
        return const Color(0xFF0F766E);
      case 'DRAFT':
        return const Color(0xFFD97706);
      case 'CLOSED':
        return const Color(0xFFB91C1C);
      case 'ARCHIVED':
        return const Color(0xFF4B5563);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeworkProvider>(
      builder: (context, provider, child) {
        final latestHomework = provider.assignments.firstWhere(
          (h) => h.id == homework.id,
          orElse: () => homework,
        );
        return _buildScaffold(context, latestHomework);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, TeacherHomeworkModel homework) {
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
          'Assignment Details',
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
              Icons.edit_rounded,
              color: AppColors.deepForest,
              size: 20,
            ),
            tooltip: 'Edit Assignment',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateHomeworkScreen(editModel: homework),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatusBadge(homework.status),
                      if (homework.dueDate != null)
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: homework.isOverdue
                                  ? const Color(0xFFDC2626)
                                  : (homework.isDueSoon
                                        ? const Color(0xFFD97706)
                                        : const Color(0xFF6B7280)),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(homework.dueDate),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: homework.isOverdue
                                    ? const Color(0xFFDC2626)
                                    : (homework.isDueSoon
                                          ? const Color(0xFFD97706)
                                          : const Color(0xFF6B7280)),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    homework.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.class_outlined,
                          size: 16,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          homework.targetClassDisplay,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 16,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          homework.subjectName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (homework.totalMarks != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.military_tech_rounded,
                            size: 16,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${homework.totalMarks} Marks',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Description
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.deepForest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Text(
                homework.description.isNotEmpty
                    ? homework.description
                    : 'No description provided.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Settings
            const Text(
              'Submission Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.deepForest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _buildSettingRow(
                    icon: Icons.access_time_rounded,
                    label: 'Allow Late Submissions',
                    value: homework.allowLateSubmission ? 'Yes' : 'No',
                  ),
                  if (homework.allowLateSubmission &&
                      homework.latePenaltyPercent > 0) ...[
                    const Divider(height: 24, color: Color(0xFFF3F4F6)),
                    _buildSettingRow(
                      icon: Icons.money_off_rounded,
                      label: 'Late Penalty',
                      value: '${homework.latePenaltyPercent}%',
                    ),
                  ],
                  if (homework.allowedFileTypes.isNotEmpty) ...[
                    const Divider(height: 24, color: Color(0xFFF3F4F6)),
                    _buildSettingRow(
                      icon: Icons.file_present_rounded,
                      label: 'Allowed File Types',
                      value: homework.allowedFileTypes.join(', '),
                    ),
                  ],
                  if (homework.maxFileSizeMb > 0) ...[
                    const Divider(height: 24, color: Color(0xFFF3F4F6)),
                    _buildSettingRow(
                      icon: Icons.sd_storage_rounded,
                      label: 'Max File Size',
                      value: '${homework.maxFileSizeMb} MB',
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Attachments
            if (homework.attachments.isNotEmpty) ...[
              const Text(
                'Attachments',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: homework.attachments.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  itemBuilder: (context, index) {
                    final file = homework.attachments[index];
                    return Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        onTap: file.fileUrl.isNotEmpty
                            ? () {
                                UiHelpers.viewFileUrl(
                                  file.fileUrl,
                                  context: context,
                                );
                              }
                            : null,
                        leading: const Icon(
                          Icons.insert_drive_file_rounded,
                          color: Color(0xFF0F766E),
                          size: 24,
                        ),
                        title: Text(
                          file.fileName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepForest,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(
                          Icons.open_in_new_rounded,
                          size: 20,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettingRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF6B7280)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4B5563),
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.deepForest,
          ),
        ),
      ],
    );
  }
}
