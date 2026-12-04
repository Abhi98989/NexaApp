import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/widgets/app_avatar.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../model/exam_models.dart';
import '../../provider/exam_provider.dart';

class ExamAttendanceScreen extends StatefulWidget {
  final InvigilationDutyModel duty;

  const ExamAttendanceScreen({super.key, required this.duty});

  @override
  State<ExamAttendanceScreen> createState() => _ExamAttendanceScreenState();
}

class _ExamAttendanceScreenState extends State<ExamAttendanceScreen> {
  List<StudentExamMarkModel> _students = [];

  @override
  void initState() {
    super.initState();
    // Initialize mock students for this specific duty class
    _students = [
      StudentExamMarkModel(
        id: 's1',
        name: 'Aarav Sharma',
        rollNo: '1',
        imageUrl: 'https://i.pravatar.cc/150?img=11',
      ),
      StudentExamMarkModel(
        id: 's2',
        name: 'Aarya Patel',
        rollNo: '2',
        imageUrl: 'https://i.pravatar.cc/150?img=5',
      ),
      StudentExamMarkModel(
        id: 's3',
        name: 'Bikash Thapa',
        rollNo: '3',
        imageUrl: 'https://i.pravatar.cc/150?img=12',
      ),
      StudentExamMarkModel(
        id: 's4',
        name: 'Chanda Rai',
        rollNo: '4',
        imageUrl: 'https://i.pravatar.cc/150?img=9',
      ),
      StudentExamMarkModel(
        id: 's5',
        name: 'Dipesh Shrestha',
        rollNo: '5',
        imageUrl: 'https://i.pravatar.cc/150?img=13',
      ),
      StudentExamMarkModel(
        id: 's6',
        name: 'Esha Karki',
        rollNo: '6',
        imageUrl: 'https://i.pravatar.cc/150?img=14',
      ),
      StudentExamMarkModel(
        id: 's7',
        name: 'Gaurav Magar',
        rollNo: '7',
        imageUrl: 'https://i.pravatar.cc/150?img=15',
      ),
      StudentExamMarkModel(
        id: 's8',
        name: 'Hari Bista',
        rollNo: '8',
        imageUrl: 'https://i.pravatar.cc/150?img=16',
      ),
      StudentExamMarkModel(
        id: 's9',
        name: 'Isha Gurung',
        rollNo: '9',
        imageUrl: 'https://i.pravatar.cc/150?img=17',
      ),
      StudentExamMarkModel(
        id: 's10',
        name: 'Janak Joshi',
        rollNo: '10',
        imageUrl: 'https://i.pravatar.cc/150?img=18',
      ),
    ];
  }

  void _setStatus(int index, String status) {
    setState(() {
      final student = _students[index];
      bool isAbsent = status == 'Absent';
      bool isLate = status == 'Late';

      _students[index] = student.copyWith(
        isAbsent: isAbsent,
        isLate: isLate,
        nullifyMarks: isAbsent, // only nullify marks if completely absent
      );
    });
  }

  void _submitAttendance() {
    final provider = context.read<ExamProvider>();
    provider.submitExamAttendance(widget.duty.id);

    AppSnackbar.showSuccess(
      context,
      'Attendance submitted for ${widget.duty.className}',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // By default they are present (isAbsent == false && isLate == false)
    int presentCount = _students.where((s) => !s.isAbsent && !s.isLate).length;
    int lateCount = _students.where((s) => s.isLate).length;
    int absentCount = _students.where((s) => s.isAbsent).length;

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Exam Attendance',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
            Text(
              '${widget.duty.className} • ${widget.duty.subjectName}',
              style: const TextStyle(
                color: AppColors.tealDark,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryStat(
                  'Total',
                  _students.length.toString(),
                  Colors.blue,
                ),
                _buildSummaryStat(
                  'Present',
                  presentCount.toString(),
                  AppColors.tealDark,
                ),
                _buildSummaryStat('Late', lateCount.toString(), Colors.orange),
                _buildSummaryStat('Absent', absentCount.toString(), Colors.red),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: ListView.separated(
              itemCount: _students.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                color: AppColors.border,
                indent: 72,
                endIndent: 16,
              ),
              itemBuilder: (context, index) {
                final student = _students[index];

                String currentStatus = 'Present';
                if (student.isAbsent) {
                  currentStatus = 'Absent';
                } else if (student.isLate) {
                  currentStatus = 'Late';
                }

                return Material(
                  color: student.isAbsent
                      ? Colors.red.withValues(alpha: 0.04)
                      : (student.isLate
                            ? Colors.orange.withValues(alpha: 0.04)
                            : Colors.white),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: AppAvatar(
                      imageUrl: student.imageUrl,
                      fallbackText: student.name,
                      radius: 20,
                    ),
                    title: Text(
                      student.name,
                      style: TextStyle(
                        color: student.isAbsent
                            ? Colors.red.shade900
                            : AppColors.deepForest,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: student.isAbsent
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        'Roll No: ${student.rollNo}',
                        style: TextStyle(
                          color: student.isAbsent
                              ? Colors.red.shade700
                              : AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildMiniChip(
                          'P',
                          currentStatus == 'Present',
                          () => _setStatus(index, 'Present'),
                          AppColors.tealDark,
                        ),
                        const SizedBox(width: 8),
                        _buildMiniChip(
                          'L',
                          currentStatus == 'Late',
                          () => _setStatus(index, 'Late'),
                          Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        _buildMiniChip(
                          'A',
                          currentStatus == 'Absent',
                          () => _setStatus(index, 'Absent'),
                          Colors.red,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _submitAttendance,
              child: const Text(
                'Submit Attendance',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniChip(
    String label,
    bool isSelected,
    VoidCallback onTap,
    Color activeColor,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.white,
          border: Border.all(
            color: isSelected ? activeColor : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textMuted,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
