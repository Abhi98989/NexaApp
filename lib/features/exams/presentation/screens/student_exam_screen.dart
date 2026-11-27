import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_image.dart';
import '../../../../../core/router/app_router.dart';
import '../../model/exam_models.dart';
import '../../model/student_exam_models.dart';
import '../../provider/student_exam_provider.dart';
import '../../service/student_exam_pdf_service.dart';

class StudentExamScreen extends StatefulWidget {
  final int initialTabIndex;
  const StudentExamScreen({super.key, this.initialTabIndex = 0});

  @override
  State<StudentExamScreen> createState() => _StudentExamScreenState();
}

class _StudentExamScreenState extends State<StudentExamScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const List<String> _tabs = [
    'Exam Routine',
    'Admit Card',
    'Results',
    'Grade Sheet',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentExamProvider>().fetchExams();
    });
  }

  String? _downloadingDocId;

  Future<void> _handleDownloadAdmitCard(
    StudentExamDocumentModel admitDoc,
  ) async {
    if (_downloadingDocId != null) return;
    setState(() => _downloadingDocId = admitDoc.documentNumber);
    try {
      await StudentExamPdfService.generateAndDownloadAdmitCard(
        context,
        termId: admitDoc.examTermId,
        documentNumber: admitDoc.documentNumber,
      );
    } finally {
      if (mounted) {
        setState(() => _downloadingDocId = null);
      }
    }
  }

  Future<void> _handleDownloadDocument(StudentExamDocumentModel doc) async {
    if (_downloadingDocId != null) return;
    setState(() => _downloadingDocId = doc.documentNumber);
    try {
      if (doc.documentType.toUpperCase() == 'ADMIT_CARD') {
        await StudentExamPdfService.generateAndDownloadAdmitCard(
          context,
          termId: doc.examTermId,
          documentNumber: doc.documentNumber,
        );
      } else {
        await StudentExamPdfService.generateAndDownloadGradeSheet(
          context,
          termId: doc.examTermId,
          documentType: doc.documentType,
          documentNumber: doc.documentNumber,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _downloadingDocId = null);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentExamProvider>();
    final terms = provider.terms;
    final selectedTermId = provider.selectedTermId;
    final student = provider.student;
    final selectedTerm = provider.selectedTerm;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 16,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Exams & Results',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        actions: [
          if (terms.isNotEmpty)
            Container(
              height: 30,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: terms.any((t) => t.id == selectedTermId)
                      ? selectedTermId
                      : terms.first.id,
                  isDense: true,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  items: terms.map((term) {
                    return DropdownMenuItem<String>(
                      value: term.id,
                      child: Text(term.name, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      provider.selectTerm(val);
                      provider.fetchExams();
                    }
                  },
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchExams(),
        color: AppColors.deepForest,
        child: provider.loading && terms.isEmpty
            ? const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepForest,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  // Slim Inline Summary Ribbon (Current Term, Class, Status)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildHeaderRibbonItem(
                            label: 'Term',
                            value: selectedTerm?.name ?? 'No published term',
                            icon: Icons.calendar_today_outlined,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: _buildHeaderRibbonItem(
                            label: 'Class',
                            value:
                                student != null && student.className.isNotEmpty
                                ? student.displayClass
                                : 'Not enrolled',
                            icon: Icons.school_outlined,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: _buildHeaderRibbonItem(
                            label: 'Status',
                            value: student?.membershipStatus ?? 'ACTIVE',
                            icon: Icons.check_circle_outline,
                            isStatus: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tabs Segmented Bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_tabs.length, (index) {
                        final isSelected = _tabController.index == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: GestureDetector(
                            onTap: () => _tabController.animateTo(index),
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.deepForest
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.deepForest
                                      : AppColors.border,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  _tabs[index],
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Active Tab Content
                  AnimatedBuilder(
                    animation: _tabController,
                    builder: (context, _) {
                      switch (_tabController.index) {
                        case 0:
                          return _buildRoutineTab(provider);
                        case 1:
                          return _buildAdmitCardTab(provider);
                        case 2:
                          return _buildResultsTab(provider);
                        case 3:
                          return _buildGradeSheetTab(provider);
                        default:
                          return _buildRoutineTab(provider);
                      }
                    },
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHeaderRibbonItem({
    required IconData icon,
    required String label,
    required String value,
    bool isStatus = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 10, color: AppColors.tealDark),
              const SizedBox(width: 3),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: TextStyle(
              color: isStatus ? AppColors.tealDark : AppColors.deepForest,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: EXAM ROUTINE
  // ==========================================
  Widget _buildRoutineTab(StudentExamProvider provider) {
    final routines = provider.routines;
    final nextExam = provider.nextExam;
    final student = provider.student;
    final results = provider.results;

    final totalObtained = results.fold<double>(
      0.0,
      (sum, r) => sum + (r.marksObtained ?? 0),
    );
    final totalFull = results.fold<double>(0.0, (sum, r) => sum + r.totalMarks);
    final pct = totalFull > 0 ? (totalObtained / totalFull * 100) : null;
    final hasFailed = results.any((r) => !r.isPassed);
    final overallGrade = (results.isNotEmpty && pct != null)
        ? provider.gradeScales
              .firstWhere(
                (s) => pct >= s.minPercentage && pct <= s.maxPercentage,
                orElse: () => const ExamGradeScaleModel(
                  grade: 'B+',
                  minPercentage: 0,
                  maxPercentage: 100,
                ),
              )
              .grade
        : '-';

    double totalGradePoints = 0.0;
    int validSubjectCount = 0;
    for (final r in results) {
      if (!r.isAbsent && r.marksObtained != null && r.totalMarks > 0) {
        final subPerc = (r.marksObtained! / r.totalMarks) * 100;
        final scale = provider.gradeScales.firstWhere(
          (s) => subPerc >= s.minPercentage && subPerc <= s.maxPercentage,
          orElse: () => ExamGradeScaleModel(
            grade: r.grade ?? 'B',
            minPercentage: 0,
            maxPercentage: 100,
          ),
        );
        final gp =
            scale.gradePoint ??
            (subPerc >= 90
                ? 4.0
                : subPerc >= 80
                ? 3.6
                : subPerc >= 70
                ? 3.2
                : subPerc >= 60
                ? 2.8
                : subPerc >= 50
                ? 2.4
                : subPerc >= 40
                ? 2.0
                : subPerc >= 35
                ? 1.6
                : 0.0);
        totalGradePoints += gp;
        validSubjectCount++;
      }
    }
    final gpaStr = validSubjectCount > 0
        ? (totalGradePoints / validSubjectCount).toStringAsFixed(2)
        : (results.isNotEmpty && provider.summary.gpa != null
              ? provider.summary.gpa!.toStringAsFixed(2)
              : '-');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section: Upcoming Exams (Routine Table)
        _buildSectionContainer(
          title: 'Upcoming Exam Routine',
          child: routines.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'No published routine for this term.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    horizontalMargin: 10,
                    columnSpacing: 14,
                    headingRowHeight: 28,
                    dataRowMinHeight: 32,
                    dataRowMaxHeight: 40,
                    headingRowColor: WidgetStateProperty.all(Colors.white),
                    headingTextStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                    columns: const [
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Time')),
                      DataColumn(label: Text('Subject')),
                      DataColumn(label: Text('Duration')),
                      DataColumn(label: Text('Venue')),
                    ],
                    rows: routines.map((r) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.formattedAdDate,
                                  style: const TextStyle(
                                    color: AppColors.deepForest,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (r.formattedBsDate.isNotEmpty)
                                  Text(
                                    r.formattedBsDate,
                                    style: const TextStyle(
                                      color: AppColors.tealDark,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              r.formattedTime,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.subjectName,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.durationLabel,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tealDark.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                r.roomName?.isNotEmpty == true
                                    ? r.roomName!
                                    : 'Hall',
                                style: const TextStyle(
                                  color: AppColors.tealDark,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
        const SizedBox(height: 8),

        // Section: Next Exam
        _buildSectionContainer(
          title: 'Next Scheduled Exam',
          child: nextExam != null
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tealDark.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.tealDark.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              DateFormat(
                                'MMM',
                              ).format(nextExam.date).toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.tealDark,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              DateFormat('dd').format(nextExam.date),
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nextExam.subjectName,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${nextExam.formattedDate} • ${nextExam.formattedTime}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 9.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tealDark.withValues(
                                      alpha: 0.08,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Room: ${nextExam.roomName?.isNotEmpty == true ? nextExam.roomName! : "Not Assigned"}',
                                    style: const TextStyle(
                                      color: AppColors.tealDark,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRouter.studyPlanner,
                                      arguments: {
                                        'initialTab': 0,
                                        'subject': nextExam.subjectName,
                                      },
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.deepForest,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.edit_calendar_rounded,
                                          size: 10,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Plan Revision',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const Padding(
                  padding: EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      'No upcoming exam in this term.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),

        // Section: Student Details (2x2 Grid)
        _buildSectionContainer(
          title: 'Student Details',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Roll no.',
                      value: student?.rollNumber?.isNotEmpty == true
                          ? student!.rollNumber!
                          : '-',
                      borderRight: true,
                      borderBottom: true,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Admission no.',
                      value: student?.admissionNumber?.isNotEmpty == true
                          ? student!.admissionNumber!
                          : '-',
                      borderBottom: true,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Class',
                      value: student?.className.isNotEmpty == true
                          ? student!.className
                          : '-',
                      borderRight: true,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Section',
                      value: student?.sectionName?.isNotEmpty == true
                          ? student!.sectionName!
                          : '-',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Section: Results Summary
        _buildSectionContainer(
          title: 'Results Summary',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Total marks',
                      value: results.isNotEmpty
                          ? '${totalObtained.toInt()} / ${totalFull.toInt()}'
                          : '-',
                      borderRight: true,
                      borderBottom: true,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Percentage',
                      value: results.isNotEmpty && pct != null
                          ? '${pct.toStringAsFixed(2)}%'
                          : '-',
                      borderBottom: true,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailCell(
                      label: 'GPA (4.0 Scale)',
                      value: gpaStr,
                      borderRight: true,
                      borderBottom: true,
                      isSuccess: gpaStr != '-',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Overall grade',
                      value: results.isNotEmpty ? overallGrade : '-',
                      borderBottom: true,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailCell(
                      label: 'Result',
                      value: results.isNotEmpty
                          ? (hasFailed ? 'Needs Review' : 'Pass')
                          : '-',
                      isSuccess: results.isNotEmpty && !hasFailed,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: ADMIT CARD
  // ==========================================
  Widget _buildAdmitCardTab(StudentExamProvider provider) {
    final admitDoc = provider.admitCardDocument;
    final student = provider.student;
    final institution = provider.institution;
    final term = provider.selectedTerm;
    final docTerm = admitDoc != null
        ? provider.terms
                  .where((t) => t.id == admitDoc.examTermId)
                  .firstOrNull ??
              term
        : term;
    final routines = provider.routines;

    if (admitDoc == null) {
      return _buildSectionContainer(
        title: 'Official Admit Card',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.tealDark.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.badge_outlined,
                    size: 22,
                    color: AppColors.tealDark,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'No Admit Card Issued',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Admit card has not been published for ${term?.name ?? "this term"} yet.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section: Admit Card Preview
        _buildSectionContainer(
          title: 'Official Admit Card',
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                // Branded Border Card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(color: AppColors.deepForest, width: 1.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header with School Logo & ADMIT CARD Badge
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.deepForest,
                              width: 0.8,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.deepForest,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.school,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    institution?.name ?? 'School',
                                    style: const TextStyle(
                                      color: AppColors.deepForest,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (institution?.address != null &&
                                      institution!.address!.isNotEmpty)
                                    Text(
                                      institution.address!,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 8.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.deepForest,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: const Text(
                                    'ADMIT CARD',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  docTerm?.name ?? 'Terminal Exam',
                                  style: const TextStyle(
                                    color: AppColors.deepForest,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Student Info 2-Column & Photo
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildAdmitField(
                                          'STUDENT NAME',
                                          student?.fullName ?? '-',
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildAdmitField(
                                          'ROLL NUMBER',
                                          student?.rollNumber?.isNotEmpty ==
                                                  true
                                              ? student!.rollNumber!
                                              : '-',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildAdmitField(
                                          'CLASS / SECTION',
                                          student != null
                                              ? student.displayClass
                                              : '-',
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildAdmitField(
                                          'ADMISSION NUMBER',
                                          student
                                                      ?.admissionNumber
                                                      ?.isNotEmpty ==
                                                  true
                                              ? student!.admissionNumber!
                                              : '-',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildAdmitField(
                                          'DOCUMENT NO.',
                                          admitDoc.documentNumber,
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildAdmitField(
                                          'ACADEMIC YEAR',
                                          student?.academicYearName ?? '',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Photo
                            Container(
                              width: 52,
                              height: 62,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child:
                                  student?.profileImageUrl != null &&
                                      student!.profileImageUrl!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: AppNetworkImage(
                                        imageUrl: student.profileImageUrl!,
                                        fit: BoxFit.cover,
                                        memCacheWidth: 150,
                                        memCacheHeight: 180,
                                        errorWidget: const Icon(
                                          Icons.person,
                                          color: AppColors.textMuted,
                                          size: 28,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person,
                                      color: AppColors.textMuted,
                                      size: 28,
                                    ),
                            ),
                          ],
                        ),
                      ),

                      // Bottom Info Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Color(0xFFF1F5F9)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.phone_outlined,
                                  size: 10,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  institution?.officialPhone ?? '-',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 8.5,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              admitDoc.generatedAt.isNotEmpty
                                  ? 'Issued ${DateFormat('dd MMM yyyy').format(DateTime.tryParse(admitDoc.generatedAt) ?? DateTime.now())}'
                                  : '',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 8.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Download Admit Card Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _downloadingDocId != null
                        ? null
                        : () => _handleDownloadAdmitCard(admitDoc),
                    icon: _downloadingDocId == admitDoc.documentNumber
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.download_rounded, size: 14),
                    label: Text(
                      _downloadingDocId == admitDoc.documentNumber
                          ? 'Downloading Admit Card...'
                          : 'Download Admit Card',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Section: Exam Schedule Summary
        _buildSectionContainer(
          title: 'Schedule Summary',
          child: routines.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      'No schedule published.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    horizontalMargin: 10,
                    columnSpacing: 14,
                    headingRowHeight: 26,
                    dataRowMinHeight: 30,
                    dataRowMaxHeight: 36,
                    headingRowColor: WidgetStateProperty.all(Colors.white),
                    headingTextStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                    columns: const [
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Time')),
                      DataColumn(label: Text('Subject')),
                    ],
                    rows: routines.map((r) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.formattedAdDate,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForest,
                                  ),
                                ),
                                if (r.formattedBsDate.isNotEmpty)
                                  Text(
                                    r.formattedBsDate,
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: AppColors.tealDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              r.formattedTime,
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.subjectName,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepForest,
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildAdmitField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 7.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ==========================================
  // TAB 3: RESULTS
  // ==========================================
  Widget _buildResultsTab(StudentExamProvider provider) {
    final results = provider.results;
    final gradeScales = provider.gradeScales;

    final totalObtained = results.fold<double>(
      0.0,
      (sum, r) => sum + (r.marksObtained ?? 0),
    );
    final totalFull = results.fold<double>(0.0, (sum, r) => sum + r.totalMarks);
    final pct = totalFull > 0 ? (totalObtained / totalFull * 100) : null;
    final hasFailed = results.any((r) => !r.isPassed);
    final overallGrade = (results.isNotEmpty && pct != null)
        ? gradeScales
              .firstWhere(
                (s) => pct >= s.minPercentage && pct <= s.maxPercentage,
                orElse: () => const ExamGradeScaleModel(
                  grade: 'B+',
                  minPercentage: 0,
                  maxPercentage: 100,
                ),
              )
              .grade
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section 1: Results Summary Ribbon
        _buildSectionContainer(
          title: 'Official Results Summary',
          child: Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  label: 'Total marks',
                  value: results.isNotEmpty
                      ? '${totalObtained.toInt()} / ${totalFull.toInt()}'
                      : '-',
                  borderRight: true,
                ),
              ),
              Expanded(
                child: _buildSummaryMetric(
                  label: 'Percentage',
                  value: results.isNotEmpty && pct != null
                      ? '${pct.toStringAsFixed(2)}%'
                      : '-',
                  borderRight: true,
                ),
              ),
              Expanded(
                child: _buildSummaryMetric(
                  label: 'Overall grade',
                  value: results.isNotEmpty ? overallGrade : '-',
                  borderRight: true,
                ),
              ),
              Expanded(
                child: _buildSummaryMetric(
                  label: 'Result',
                  value: results.isNotEmpty
                      ? (hasFailed ? 'Review' : 'Pass')
                      : '-',
                  isGood: results.isNotEmpty && !hasFailed,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Section 2: Published Subject Results Table
        _buildSectionContainer(
          title: 'Subject Results',
          child: results.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'Results have not been published for this term.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    horizontalMargin: 10,
                    columnSpacing: 12,
                    headingRowHeight: 28,
                    dataRowMinHeight: 32,
                    dataRowMaxHeight: 38,
                    headingRowColor: WidgetStateProperty.all(Colors.white),
                    headingTextStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                    columns: const [
                      DataColumn(label: Text('Subject')),
                      DataColumn(label: Text('Full')),
                      DataColumn(label: Text('Obtained')),
                      DataColumn(label: Text('%')),
                      DataColumn(label: Text('Grade')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Remarks')),
                    ],
                    rows: results.map((r) {
                      final passed = r.isPassed;
                      final p = r.percentage;
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              r.subjectName,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.totalMarks.toStringAsFixed(0),
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.isAbsent
                                  ? 'Absent'
                                  : (r.marksObtained?.toStringAsFixed(1) ??
                                        '-'),
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.isAbsent || r.marksObtained == null
                                  ? '-'
                                  : '${p.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tealDark.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                r.grade ?? 'B',
                                style: const TextStyle(
                                  color: AppColors.tealDark,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: passed
                                    ? AppColors.successGreen.withValues(
                                        alpha: 0.1,
                                      )
                                    : const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                passed ? 'Pass' : 'Review',
                                style: TextStyle(
                                  color: passed
                                      ? AppColors.successGreen
                                      : const Color(0xFFDC2626),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              r.remarks?.isNotEmpty == true ? r.remarks! : '-',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
        const SizedBox(height: 8),

        // Section 3: Grading Scale Matrix
        if (gradeScales.isNotEmpty)
          _buildSectionContainer(
            title: 'Grading Scale Matrix',
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: gradeScales.map((scale) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tealDark.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            scale.grade,
                            style: const TextStyle(
                              color: AppColors.tealDark,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${scale.minPercentage.toInt()}%-${scale.maxPercentage.toInt()}%',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 8.5,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        if (results.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              icon: _downloadingDocId == 'RESULT_GRADE_SHEET'
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded, size: 16),
              label: Text(
                _downloadingDocId == 'RESULT_GRADE_SHEET'
                    ? 'Downloading Grade Sheet...'
                    : 'Download Official Grade Sheet',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              onPressed: _downloadingDocId != null
                  ? null
                  : () async {
                      final termId =
                          provider.selectedTermId ??
                          (provider.terms.isNotEmpty
                              ? provider.terms.first.id
                              : null);
                      if (termId == null) return;
                      final matchedDoc = provider.documents.firstWhere(
                        (d) =>
                            d.examTermId == termId &&
                            d.documentType.toUpperCase() != 'ADMIT_CARD',
                        orElse: () => StudentExamDocumentModel(
                          id: 'temp_$termId',
                          documentType: 'GRADE_SHEET',
                          documentNumber:
                              'GS-${termId.length > 6 ? termId.substring(0, 6) : termId}',
                          examTermId: termId,
                          termName:
                              provider.selectedTerm?.name ?? 'Terminal Exam',
                          generatedAt: DateTime.now().toIso8601String(),
                        ),
                      );
                      setState(() => _downloadingDocId = 'RESULT_GRADE_SHEET');
                      try {
                        await StudentExamPdfService.generateAndDownloadGradeSheet(
                          context,
                          termId: matchedDoc.examTermId,
                          documentType: matchedDoc.documentType,
                          documentNumber: matchedDoc.documentNumber,
                        );
                      } finally {
                        if (mounted) {
                          setState(() => _downloadingDocId = null);
                        }
                      }
                    },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryMetric({
    required String label,
    required String value,
    bool borderRight = false,
    bool isGood = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      decoration: BoxDecoration(
        border: Border(
          right: borderRight
              ? const BorderSide(color: Color(0xFFF1F5F9))
              : BorderSide.none,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: isGood ? AppColors.tealDark : AppColors.deepForest,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 4: GRADE SHEET
  // ==========================================
  Widget _buildGradeSheetTab(StudentExamProvider provider) {
    final gradeSheets = provider.gradeSheetDocuments;
    final otherDocs = provider.otherDocuments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section: Issued Grade Sheets
        _buildSectionContainer(
          title: 'Official Grade Sheets',
          child: gradeSheets.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 24,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'No grade sheet has been issued for this term.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: gradeSheets.map((doc) {
                    return _buildDocItem(doc);
                  }).toList(),
                ),
        ),
        const SizedBox(height: 8),

        // Section: Other Issued Documents
        _buildSectionContainer(
          title: 'Other Issued Exam Documents',
          child: otherDocs.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_open_outlined,
                          size: 24,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'No other official documents issued.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: otherDocs.map((doc) {
                    return _buildDocItem(doc);
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildDocItem(StudentExamDocumentModel doc) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.tealDark.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 14,
              color: AppColors.tealDark,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.displayTitle,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  doc.generatedAt.isNotEmpty
                      ? '${doc.documentNumber} • ${DateFormat('dd MMM yyyy').format(DateTime.tryParse(doc.generatedAt) ?? DateTime.now())}'
                      : doc.documentNumber,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 8.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: _downloadingDocId == doc.documentNumber
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepForest,
                    ),
                  )
                : const Icon(
                    Icons.download_rounded,
                    size: 16,
                    color: AppColors.deepForest,
                  ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Download Official PDF',
            onPressed: _downloadingDocId != null
                ? null
                : () => _handleDownloadDocument(doc),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SHARED SECTION CARD & CELL HELPERS
  // ==========================================
  Widget _buildSectionContainer({
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildDetailCell({
    required String label,
    required String value,
    bool borderRight = false,
    bool borderBottom = false,
    bool isSuccess = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          right: borderRight
              ? const BorderSide(color: Color(0xFFF1F5F9))
              : BorderSide.none,
          bottom: borderBottom
              ? const BorderSide(color: Color(0xFFF1F5F9))
              : BorderSide.none,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 1.5),
          Text(
            value,
            style: TextStyle(
              color: isSuccess ? AppColors.tealDark : AppColors.deepForest,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
