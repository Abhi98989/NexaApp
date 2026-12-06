import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/router/app_router.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/lesson_plan_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/my_class_model.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/provider/my_class_provider.dart';

class ViewClassScreen extends StatefulWidget {
  const ViewClassScreen({super.key});

  @override
  State<ViewClassScreen> createState() => _ViewClassScreenState();
}

class _ViewClassScreenState extends State<ViewClassScreen> {
  late final MyClassProvider _provider;
  MyClassModel? _classItem;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _provider = MyClassProvider()..addListener(_onProviderUpdate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is MyClassModel) {
        _classItem = args;
      } else {
        _classItem = const MyClassModel(
          id: 'mock_physics',
          title: 'Physics',
          subject: 'Science',
          className: 'Class 9',
          sectionName: 'A',
          timeSlot: '10:00 AM - 10:45 AM',
          room: 'Room 203',
          studentCount: 28,
          attendanceRate: 0.92,
          status: 'Active',
          iconType: 'physics',
        );
      }
      if (_classItem != null && _classItem!.id.isNotEmpty) {
        _provider.loadLessonPlan(_classItem!.id);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderUpdate);
    _provider.dispose();
    super.dispose();
  }

  void _onProviderUpdate() {
    if (mounted) setState(() {});
  }

  Future<DateTime?> _pickDate(
    BuildContext context, {
    DateTime? initialDate,
  }) async {
    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF005C4A),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  void _showAddChapterDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final periodsCtrl = TextEditingController(text: '4');
    DateTime? startDate;
    DateTime? endDate;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: const Text(
            'Add New Chapter',
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Chapter Title *',
                    hintText: 'e.g. Chapter 5: Gravitation',
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Brief summary of the chapter...',
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    contentPadding: const EdgeInsets.all(10),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: periodsCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Allocated Periods',
                    hintText: 'e.g. 5',
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await _pickDate(
                            context,
                            initialDate: startDate,
                          );
                          if (picked != null) {
                            setDialogState(() => startDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 12),
                        label: Text(
                          startDate != null
                              ? _formatDate(startDate!)
                              : 'Start Date',
                          style: const TextStyle(fontSize: 10.5),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0F172A),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await _pickDate(
                            context,
                            initialDate: endDate,
                          );
                          if (picked != null) {
                            setDialogState(() => endDate = picked);
                          }
                        },
                        icon: const Icon(Icons.event, size: 12),
                        label: Text(
                          endDate != null ? _formatDate(endDate!) : 'End Date',
                          style: const TextStyle(fontSize: 10.5),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0F172A),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) {
                  AppSnackbar.showError(
                    context,
                    'Please enter a chapter title',
                  );
                  return;
                }
                Navigator.pop(ctx);
                final periods = int.tryParse(periodsCtrl.text.trim());
                final success = await _provider.addChapter(
                  _classItem?.id ?? '',
                  title: title,
                  description: descCtrl.text.trim().isNotEmpty
                      ? descCtrl.text.trim()
                      : null,
                  startDate: startDate != null ? _formatDate(startDate!) : null,
                  endDate: endDate != null ? _formatDate(endDate!) : null,
                  allocatedPeriods: periods,
                );
                if (mounted) {
                  if (success) {
                    AppSnackbar.showSuccess(
                      context,
                      'Chapter added successfully!',
                    );
                  } else {
                    AppSnackbar.showError(
                      context,
                      _provider.lessonPlanError ?? 'Failed to add chapter',
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005C4A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'Save Chapter',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { titleCtrl.dispose(); descCtrl.dispose(); periodsCtrl.dispose(); }));
  }

  @override
  Widget build(BuildContext context) {
    final item =
        _classItem ??
        const MyClassModel(
          id: '',
          title: 'Class',
          subject: 'General',
          className: 'Class',
          status: 'Active',
          iconType: 'physics',
        );

    final plan = _provider.currentLessonPlan;
    final studentsCount = plan?.classInfo?.studentsCount ?? item.studentCount;
    final overallProgress = plan?.overallProgress ?? 0.0;
    final chapters = plan?.chapters ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text(
          'View Class',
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
              Icons.refresh,
              color: AppColors.deepForest,
              size: 21,
            ),
            onPressed: () {
              if (item.id.isNotEmpty) {
                _provider.loadLessonPlan(item.id);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF005C4A),
          onRefresh: () async {
            if (item.id.isNotEmpty) {
              await _provider.loadLessonPlan(item.id);
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Class details, syllabus progress & management',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),

                // Class Info Card
                _buildClassInfoCard(item, studentsCount),
                const SizedBox(height: 12),

                // Quick Action Bar
                _buildQuickActionBar(context),
                const SizedBox(height: 12),

                // Teaching Plan / Syllabus Progress
                _buildTeachingPlanCard(context, chapters, overallProgress),
                const SizedBox(height: 12),

                // Today's Plan Schedule
                if (plan != null && plan.todaysPlan.isNotEmpty) ...[
                  _buildTodaysPlanSection(plan.todaysPlan),
                  const SizedBox(height: 12),
                ],

                // Other Subjects Taught
                if (plan != null && plan.otherSubjects.isNotEmpty) ...[
                  _buildOtherSubjectsSection(plan.otherSubjects),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClassInfoCard(MyClassModel item, int studentCount) {
    IconData classIcon = Icons.science;
    if (item.iconType == 'math') classIcon = Icons.calculate;
    if (item.iconType == 'biology') classIcon = Icons.eco;
    if (item.iconType == 'language') classIcon = Icons.menu_book;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF005C4A),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Icon(classIcon, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.subject,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.status,
                        style: const TextStyle(
                          color: Color(0xFF15803D),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.fullClassName,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: Color(0xFF64748B),
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.timeSlot.isNotEmpty
                                  ? item.timeSlot
                                  : 'Set Schedule',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF64748B),
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.room.isNotEmpty
                                  ? item.room
                                  : 'Assigned Room',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            color: Color(0xFF64748B),
                            size: 13,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Subject Teacher',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.people_outline,
                            color: Color(0xFF64748B),
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$studentCount Students',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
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

  Widget _buildQuickActionBar(BuildContext context) {
    return Row(
      children: [
        _buildActionBtn(
          context: context,
          icon: Icons.how_to_reg,
          label: 'Take\nAttendance',
          route: AppRouter.attendance,
        ),
        const SizedBox(width: 6),
        _buildActionBtn(
          context: context,
          icon: Icons.assignment_outlined,
          label: 'Create\nHomework',
          route: AppRouter.createHomework,
        ),
        const SizedBox(width: 6),
        _buildActionBtn(
          context: context,
          icon: Icons.add_circle_outline_rounded,
          label: 'Add\nChapter',
          onTap: _showAddChapterDialog,
        ),
        const SizedBox(width: 6),
        _buildActionBtn(
          context: context,
          icon: Icons.menu_book_rounded,
          label: 'Full\nSyllabus',
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouter.classChapters,
              arguments: _classItem,
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionBtn({
    required BuildContext context,
    required IconData icon,
    required String label,
    String? route,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap:
            onTap ??
            () {
              if (route != null) Navigator.pushNamed(context, route);
            },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF005C4A), size: 18),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeachingPlanCard(
    BuildContext context,
    List<LessonPlanChapterModel> chapters,
    double overallProgress,
  ) {
    final currentChapter = chapters.firstWhere(
      (c) => c.progressPercentage < 1.0,
      orElse: () => chapters.isNotEmpty
          ? chapters.first
          : const LessonPlanChapterModel(
              id: '',
              lessonPlanId: '',
              title: 'No Chapters Yet',
            ),
    );

    LessonPlanTopicModel? nextTopic;
    for (final ch in chapters) {
      for (final top in ch.topics) {
        if (!top.isCompleted) {
          nextTopic = top;
          break;
        }
      }
      if (nextTopic != null) break;
    }

    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    color: Color(0xFF005C4A),
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Lesson Plan & Syllabus',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.classChapters,
                    arguments: _classItem,
                  );
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: Color(0xFF005C4A),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Current Chapter
          const Text(
            'Current Chapter',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  currentChapter.title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${(currentChapter.progressPercentage * 100).toInt()}%',
                style: const TextStyle(
                  color: Color(0xFF16A34A),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: currentChapter.progressPercentage,
              minHeight: 4,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF16A34A),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Next Topic
          if (nextTopic != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFF005C4A).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Color(0xFF005C4A),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Next Topic',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          nextTopic.title,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          // Chapter count and overall progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${chapters.length} Chapters Total',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(overallProgress * 100).toInt()}% Overall Completed',
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodaysPlanSection(List<Map<String, dynamic>> todaysPlan) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.today_rounded, color: Color(0xFF005C4A), size: 16),
              SizedBox(width: 6),
              Text(
                "Today's Schedule & Topics",
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...todaysPlan.map((p) {
            final startTime = (p['start_time'] ?? '').toString();
            final endTime = (p['end_time'] ?? '').toString();
            final sub = (p['subject_name'] ?? '').toString();
            final cName = (p['class_name'] ?? '').toString();
            final secName = (p['section_name'] ?? '').toString();
            final nextTop = (p['next_topic'] ?? 'Topic review').toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Text(
                    '$startTime\n$endTime',
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$sub \u2022 $cName-$secName',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          nextTop,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOtherSubjectsSection(List<Map<String, dynamic>> otherSubjects) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.collections_bookmark_outlined,
                color: Color(0xFF005C4A),
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                'Other Classes Taught',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...otherSubjects.map((s) {
            final subName = (s['subject_name'] ?? '').toString();
            final cName = (s['class_name'] ?? '').toString();
            final secName = (s['section_name'] ?? '').toString();
            final completed =
                int.tryParse(s['completed_topics']?.toString() ?? '0') ?? 0;
            final total =
                int.tryParse(s['total_topics']?.toString() ?? '0') ?? 0;
            final progress = total > 0
                ? (completed / total).clamp(0.0, 1.0)
                : 0.0;

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$subName ($cName-$secName)',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '$completed / $total topics completed',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Color(0xFF16A34A),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
