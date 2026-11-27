import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/router/app_router.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/lesson_plan_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/my_class_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/provider/my_class_provider.dart';

class SyllabusOverviewScreen extends StatefulWidget {
  const SyllabusOverviewScreen({super.key});

  @override
  State<SyllabusOverviewScreen> createState() => _SyllabusOverviewScreenState();
}

class _SyllabusOverviewScreenState extends State<SyllabusOverviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MyClassProvider>();
      if (provider.classes.isEmpty) {
        provider.loadClasses();
      }
    });
  }

  Color _getSubjectColor(String subject) {
    final s = subject.toLowerCase();
    if (s.contains('math')) return const Color(0xFF2563EB); // Royal Blue
    if (s.contains('sci') ||
        s.contains('phys') ||
        s.contains('chem') ||
        s.contains('bio')) {
      return const Color(0xFF059669); // Emerald
    }
    if (s.contains('eng') || s.contains('lit')) {
      return const Color(0xFF7C3AED); // Violet
    }
    if (s.contains('comp') || s.contains('tech') || s.contains('it')) {
      return const Color(0xFFD97706); // Amber
    }
    if (s.contains('nep') || s.contains('soc') || s.contains('his')) {
      return const Color(0xFFDC2626); // Rose
    }
    return const Color(0xFF005C4A);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyClassProvider>();
    final classes = provider.classes;
    final totalClasses = classes.length;
    final totalStudents = classes.fold<int>(
      0,
      (sum, c) => sum + c.studentCount,
    );
    final activeCount = classes
        .where((c) => c.status.toLowerCase() != 'completed')
        .length;
    final cache = provider.lessonPlansCache;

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
            size: 18,
            color: AppColors.deepForest,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Scaffold.maybeOf(context)?.openDrawer();
            }
          },
        ),
        title: const Text(
          'Syllabus Overview',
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
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 21,
            ),
            tooltip: 'Refresh',
            onPressed: () => provider.loadClasses(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.loadClasses(),
          color: const Color(0xFF005C4A),
          child: provider.isLoading && classes.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF005C4A),
                    strokeWidth: 2.5,
                  ),
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary metrics row
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              label: 'Assigned Classes',
                              value: '$totalClasses',
                              icon: Icons.class_outlined,
                              color: const Color(0xFF005C4A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricCard(
                              label: 'Students',
                              value: totalStudents > 0
                                  ? '$totalStudents'
                                  : '--',
                              icon: Icons.people_outline_rounded,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricCard(
                              label: 'Active',
                              value: '$activeCount',
                              icon: Icons.check_circle_outline_rounded,
                              color: const Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Section Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Assigned Subjects',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '$totalClasses Classes',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Classes List
                      if (classes.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 36,
                            horizontal: 20,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 36,
                                color: Color(0xFF94A3B8),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No classes assigned yet',
                                style: TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Your assigned class syllabuses will appear here.',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...classes.map((c) {
                          final plan = cache[c.id];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildClassSyllabusCard(context, c, plan),
                          );
                        }),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 15),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassSyllabusCard(
    BuildContext context,
    MyClassModel data,
    ClassLessonPlanResponse? plan,
  ) {
    final subjectColor = _getSubjectColor(data.subject);

    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, AppRouter.classChapters, arguments: data);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: subjectColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: subjectColor,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.subject,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.fullClassName,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: subjectColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    data.status.toUpperCase(),
                    style: TextStyle(
                      color: subjectColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (data.studentCount > 0) ...[
                  _buildPill(
                    Icons.people_outline_rounded,
                    '${data.studentCount} Students',
                  ),
                  const SizedBox(width: 6),
                ],
                if (data.room.isNotEmpty) ...[
                  _buildPill(Icons.room_outlined, 'Room ${data.room}'),
                  const SizedBox(width: 6),
                ],
                if (data.timeSlot.isNotEmpty)
                  _buildPill(
                    Icons.access_time_rounded,
                    data.timeSlot.replaceAll(RegExp(r':00(?=[ -]|$)'), ''),
                  ),
              ],
            ),
            if (plan != null && plan.chapters.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(plan.overallProgress * 100).toInt()}% Covered',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    '${plan.completedTopicsCount}/${plan.totalTopicsCount} Topics • ${plan.chapters.length} Ch',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: plan.overallProgress.clamp(0.0, 1.0),
                  minHeight: 3.5,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    plan.overallProgress >= 1.0
                        ? const Color(0xFF16A34A)
                        : subjectColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.5, color: const Color(0xFF64748B)),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
