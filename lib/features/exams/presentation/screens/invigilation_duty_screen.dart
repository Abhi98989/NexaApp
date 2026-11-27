import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';

class InvigilationDutyScreen extends StatefulWidget {
  const InvigilationDutyScreen({super.key});

  @override
  State<InvigilationDutyScreen> createState() => _InvigilationDutyScreenState();
}

class _InvigilationDutyScreenState extends State<InvigilationDutyScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final allDuties = provider.duties;

    final upcomingDuties = allDuties.where((d) => !d.isCompleted).toList();
    final completedDuties = allDuties.where((d) => d.isCompleted).toList();

    final tabs = [
      'Assigned (${upcomingDuties.length})',
      'Completed (${completedDuties.length})',
      'All (${allDuties.length})',
    ];

    final List<InvigilationDutyModel> displayDuties;
    if (_selectedTabIndex == 0) {
      displayDuties = upcomingDuties;
    } else if (_selectedTabIndex == 1) {
      displayDuties = completedDuties;
    } else {
      displayDuties = allDuties;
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
          'Invigilation Duties',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<ExamProvider>().fetchExams(),
        color: AppColors.deepForest,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(tabs.length, (index) {
                  final isSelected = _selectedTabIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTabIndex = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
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
                          fontSize: 12.5,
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
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 8),
            Expanded(
              child: displayDuties.isEmpty
                  ? Center(
                      child: Text(
                        _selectedTabIndex == 0
                            ? 'No pending invigilation duties assigned.'
                            : 'No duties found in this tab.',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: displayDuties.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final duty = displayDuties[index];
                        return _buildDutyCard(context, duty, provider);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDutyCard(
    BuildContext context,
    InvigilationDutyModel duty,
    ExamProvider provider,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: duty.isCompleted
                      ? Colors.green.shade50
                      : AppColors.tealDark.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  duty.isCompleted ? 'COMPLETED' : 'ASSIGNED GUARD',
                  style: TextStyle(
                    color: duty.isCompleted
                        ? Colors.green.shade800
                        : AppColors.tealDark,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  duty.formattedDualDate,
                  style: const TextStyle(
                    color: AppColors.tealDark,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${duty.displayClass} • ${duty.subjectName}',
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            duty.examName,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                duty.timeRange,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.deepForest,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.room_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                duty.room,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.deepForest,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!duty.isCompleted)
            SizedBox(
              width: double.infinity,
              height: 34,
              child: ElevatedButton.icon(
                onPressed: provider.isSaving
                    ? null
                    : () async {
                        final ok = await provider.completeDuty(duty.id);
                        if (context.mounted) {
                          if (ok) {
                            AppSnackbar.showSuccess(
                              context,
                              'Guard duty marked completed!',
                            );
                          } else {
                            AppSnackbar.showError(
                              context,
                              'Failed to update duty',
                            );
                          }
                        }
                      },
                icon: const Icon(Icons.check_circle_outline, size: 15),
                label: const Text(
                  'Mark Duty Completed',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
