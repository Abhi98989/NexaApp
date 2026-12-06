import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';
import 'exam_review_submit_screen.dart';

class ExamMarksEntryScreen extends StatefulWidget {
  final AssignedExamModel? exam;
  const ExamMarksEntryScreen({super.key, this.exam});

  @override
  State<ExamMarksEntryScreen> createState() => _ExamMarksEntryScreenState();
}

class _ExamMarksEntryScreenState extends State<ExamMarksEntryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final examId =
          widget.exam?.id ??
          context.read<ExamProvider>().assignedExams.firstOrNull?.id;
      if (examId != null && examId.isNotEmpty) {
        context.read<ExamProvider>().loadMarksEntryStudents(examId);
      }
    });
  }

  void _showRemarksDialog(BuildContext context, StudentExamMarkModel student) {
    final controller = TextEditingController(text: student.remarks ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Remarks for ${student.name}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter teacher observations or feedback...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ExamProvider>().updateRemarks(
                student.id,
                controller.text.trim(),
              );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { controller.dispose(); })).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final exam = widget.exam;
    final totalMarks = exam?.totalMarks ?? 100;
    final double? theoryMax = exam?.theoryMarks;
    final double? practicalMax = exam?.practicalMarks;
    final bool hasTheory = theoryMax != null && theoryMax > 0;
    final bool hasPractical = practicalMax != null && practicalMax > 0;
    final bool hasBoth = hasTheory && hasPractical;
    final termTitle = exam?.examName ?? 'Terminal Examination';
    final classSub = exam != null
        ? '${exam.displayClass} • ${exam.subjectName}'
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
          'Enter Marks',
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
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.deepForest),
            );
          }

          final students = provider.marksEntryStudents;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      termTitle,
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          classSub,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Total Marks: $totalMarks',
                          style: const TextStyle(
                            color: AppColors.tealDark,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Total',
                        provider.totalMarksStudents.toString(),
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Entered',
                        provider.marksEnteredCount.toString(),
                        isHighlight: true,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Pending',
                        provider.marksPendingCount.toString(),
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Absent',
                        provider.absentCount.toString(),
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Avg Score',
                        provider.averageScore.toStringAsFixed(1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                color: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 24,
                      child: Text(
                        '#',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Expanded(
                      flex: 3,
                      child: Text(
                        'Student Name\nRoll No.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (hasBoth) ...[
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Theory\n(${theoryMax.toInt()})',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Prac\n(${practicalMax.toInt()})',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(
                        width: 36,
                        child: Text(
                          'Total',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else if (hasTheory) ...[
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Theory\n(${theoryMax.toInt()})',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else if (hasPractical) ...[
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Practical\n(${practicalMax.toInt()})',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Marks\nObtained',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    const SizedBox(
                      width: 36,
                      child: Text(
                        'Att',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(
                      width: 34,
                      child: Text(
                        'Grade',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(
                      width: 30,
                      child: Text(
                        'Note',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: students.isEmpty
                    ? const Center(
                        child: Text(
                          'No students enrolled in this register.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.separated(
                        itemCount: students.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1, color: AppColors.border),
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return Container(
                            color: student.isAbsent
                                ? Colors.red.shade50.withValues(alpha: 0.5)
                                : AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 13,
                                        backgroundColor: AppColors.tealDark
                                            .withValues(alpha: 0.1),
                                        child: Text(
                                          student.name.isNotEmpty
                                              ? student.name[0]
                                              : 'S',
                                          style: const TextStyle(
                                            color: AppColors.tealDark,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student.name,
                                              style: const TextStyle(
                                                color: AppColors.deepForest,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              'Roll: ${student.rollNo}',
                                              style: const TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 9.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (hasBoth) ...[
                                  // Theory Input
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: TextFormField(
                                        key: ValueKey(
                                          'th_${student.id}_${student.isAbsent}',
                                        ),
                                        initialValue: student.isAbsent
                                            ? ''
                                            : (student.theoryMarks
                                                      ?.toString() ??
                                                  ''),
                                        enabled: !student.isAbsent,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: student.isAbsent
                                              ? '-'
                                              : '0-${theoryMax.toInt()}',
                                          hintStyle: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 9.5,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 2,
                                                vertical: 4,
                                              ),
                                          filled: true,
                                          fillColor: student.isAbsent
                                              ? Colors.grey.shade200
                                              : Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            borderSide: BorderSide(
                                              color: student.theoryMarks != null
                                                  ? AppColors.tealDark
                                                  : AppColors.border,
                                            ),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          final th = double.tryParse(val);
                                          provider.updateTheoryPracticalMark(
                                            student.id,
                                            th,
                                            student.practicalMarks,
                                            totalMax: totalMarks.toDouble(),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  // Practical Input
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: TextFormField(
                                        key: ValueKey(
                                          'pr_${student.id}_${student.isAbsent}',
                                        ),
                                        initialValue: student.isAbsent
                                            ? ''
                                            : (student.practicalMarks
                                                      ?.toString() ??
                                                  ''),
                                        enabled: !student.isAbsent,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: student.isAbsent
                                              ? '-'
                                              : '0-${practicalMax.toInt()}',
                                          hintStyle: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 9.5,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 2,
                                                vertical: 4,
                                              ),
                                          filled: true,
                                          fillColor: student.isAbsent
                                              ? Colors.grey.shade200
                                              : Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  student.practicalMarks != null
                                                  ? AppColors.tealDark
                                                  : AppColors.border,
                                            ),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          final pr = double.tryParse(val);
                                          provider.updateTheoryPracticalMark(
                                            student.id,
                                            student.theoryMarks,
                                            pr,
                                            totalMax: totalMarks.toDouble(),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  // Total Marks Display
                                  SizedBox(
                                    width: 36,
                                    child: Center(
                                      child: Text(
                                        student.isAbsent
                                            ? '-'
                                            : (student.obtainedMarks != null
                                                  ? (student.obtainedMarks! %
                                                                1 ==
                                                            0
                                                        ? student.obtainedMarks!
                                                              .toInt()
                                                              .toString()
                                                        : student.obtainedMarks!
                                                              .toStringAsFixed(
                                                                1,
                                                              ))
                                                  : '--'),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.deepForest,
                                        ),
                                      ),
                                    ),
                                  ),
                                ] else if (hasTheory) ...[
                                  // Only Theory Input
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: TextFormField(
                                        key: ValueKey(
                                          'th_${student.id}_${student.isAbsent}',
                                        ),
                                        initialValue: student.isAbsent
                                            ? ''
                                            : ((student.theoryMarks ??
                                                          student.obtainedMarks)
                                                      ?.toString() ??
                                                  ''),
                                        enabled: !student.isAbsent,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: student.isAbsent
                                              ? '-'
                                              : '0-${theoryMax.toInt()}',
                                          hintStyle: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 9.5,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: 6,
                                              ),
                                          filled: true,
                                          fillColor: student.isAbsent
                                              ? Colors.grey.shade200
                                              : Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  student.theoryMarks != null ||
                                                      student.obtainedMarks !=
                                                          null
                                                  ? AppColors.tealDark
                                                  : AppColors.border,
                                            ),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          final th = double.tryParse(val);
                                          provider.updateTheoryPracticalMark(
                                            student.id,
                                            th,
                                            null,
                                            totalMax: totalMarks.toDouble(),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ] else if (hasPractical) ...[
                                  // Only Practical Input
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: TextFormField(
                                        key: ValueKey(
                                          'pr_${student.id}_${student.isAbsent}',
                                        ),
                                        initialValue: student.isAbsent
                                            ? ''
                                            : ((student.practicalMarks ??
                                                          student.obtainedMarks)
                                                      ?.toString() ??
                                                  ''),
                                        enabled: !student.isAbsent,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: student.isAbsent
                                              ? '-'
                                              : '0-${practicalMax.toInt()}',
                                          hintStyle: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 9.5,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                vertical: 4,
                                                horizontal: 6,
                                              ),
                                          filled: true,
                                          fillColor: student.isAbsent
                                              ? Colors.grey.shade200
                                              : Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  student.practicalMarks !=
                                                          null ||
                                                      student.obtainedMarks !=
                                                          null
                                                  ? AppColors.tealDark
                                                  : AppColors.border,
                                            ),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          final pr = double.tryParse(val);
                                          provider.updateTheoryPracticalMark(
                                            student.id,
                                            null,
                                            pr,
                                            totalMax: totalMarks.toDouble(),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  // General Marks Input
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: TextFormField(
                                        key: ValueKey(
                                          'marks_${student.id}_${student.isAbsent}',
                                        ),
                                        initialValue: student.isAbsent
                                            ? ''
                                            : (student.obtainedMarks
                                                      ?.toString() ??
                                                  ''),
                                        enabled: !student.isAbsent,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: student.isAbsent
                                              ? 'ABS'
                                              : '0-$totalMarks',
                                          hintStyle: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 10,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: 6,
                                              ),
                                          filled: true,
                                          fillColor: student.isAbsent
                                              ? Colors.grey.shade200
                                              : Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            borderSide: BorderSide(
                                              color:
                                                  student.obtainedMarks != null
                                                  ? AppColors.tealDark
                                                  : AppColors.border,
                                            ),
                                          ),
                                        ),
                                        onChanged: (val) {
                                          final mark = double.tryParse(val);
                                          provider.updateMark(
                                            student.id,
                                            mark,
                                            totalMax: totalMarks.toDouble(),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                                SizedBox(
                                  width: 36,
                                  child: Center(
                                    child: InkWell(
                                      onTap: () {
                                        provider.toggleAbsent(student.id);
                                      },
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: student.isAbsent
                                              ? Colors.red.shade50
                                              : AppColors.tealDark.withValues(
                                                  alpha: 0.12,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: student.isAbsent
                                                ? Colors.red.shade400
                                                : AppColors.tealDark.withValues(
                                                    alpha: 0.4,
                                                  ),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          student.isAbsent ? 'A' : 'P',
                                          style: TextStyle(
                                            color: student.isAbsent
                                                ? Colors.red.shade700
                                                : AppColors.tealDark,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 34,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: student.grade != null
                                            ? AppColors.tealDark.withValues(
                                                alpha: 0.1,
                                              )
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        student.isAbsent
                                            ? 'ABS'
                                            : (student.grade ?? '--'),
                                        style: TextStyle(
                                          color: student.isAbsent
                                              ? Colors.red
                                              : AppColors.tealDark,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 30,
                                  child: IconButton(
                                    icon: Icon(
                                      student.remarks?.isNotEmpty == true
                                          ? Icons.comment
                                          : Icons.mode_comment_outlined,
                                      color: student.remarks?.isNotEmpty == true
                                          ? AppColors.tealDark
                                          : AppColors.textMuted,
                                      size: 15,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () =>
                                        _showRemarksDialog(context, student),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: provider.isSaving
                            ? null
                            : () async {
                                final currentId =
                                    exam?.id ?? provider.currentSelectedExamId;
                                if (currentId != null) {
                                  final ok = await provider.saveMarks(
                                    examId: currentId,
                                    submit: false,
                                  );
                                  if (context.mounted) {
                                    if (ok) {
                                      AppSnackbar.showSuccess(
                                        context,
                                        'Draft marks saved successfully!',
                                      );
                                    } else {
                                      AppSnackbar.showError(
                                        context,
                                        provider.errorMessage ??
                                            'Failed to save marks',
                                      );
                                    }
                                  }
                                }
                              },
                        icon: provider.isSaving
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined, size: 16),
                        label: const Text(
                          'Save Draft',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepForest,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ExamReviewSubmitScreen(exam: exam),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Review & Submit',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: isHighlight ? AppColors.tealDark : AppColors.deepForest,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
