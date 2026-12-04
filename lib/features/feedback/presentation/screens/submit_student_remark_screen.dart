import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../provider/feedback_provider.dart';

class SubmitStudentRemarkScreen extends StatefulWidget {
  const SubmitStudentRemarkScreen({super.key});

  @override
  State<SubmitStudentRemarkScreen> createState() =>
      _SubmitStudentRemarkScreenState();
}

class _SubmitStudentRemarkScreenState extends State<SubmitStudentRemarkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _category = 'COMPLIMENT'; // COMPLIMENT, FEEDBACK, COMPLAINT
  String? _selectedClassId = 'ALL';
  String? _selectedSectionId = 'ALL';
  String? _selectedStudentId;
  final String _topic = 'ACADEMIC';
  String _priority = 'MEDIUM';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedbackProvider>().loadOptions();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStudentId == null || _selectedStudentId!.isEmpty) {
      AppSnackbar.showError(context, 'Please select a student');
      return;
    }

    final provider = context.read<FeedbackProvider>();
    final success = await provider.submitFeedback(
      targetType: 'STUDENT',
      targetUserId: _selectedStudentId,
      category: _category,
      topic: _topic,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      priority: _priority,
    );

    if (!mounted) return;
    if (success) {
      AppSnackbar.showSuccess(
        context,
        _category == 'COMPLAINT'
            ? 'Student concern reported to School Admin'
            : 'Feedback submitted to student',
      );
      Navigator.pop(context);
    } else {
      AppSnackbar.showError(context, 'Failed to submit. Please try again.');
    }
  }

  void _openStudentSearchDialog(BuildContext context, List filteredStudents) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final query = searchQuery.trim().toLowerCase();
            final results = filteredStudents.where((s) {
              if (query.isEmpty) return true;
              final name = (s['student_name'] ?? '').toString().toLowerCase();
              final roll = (s['roll_number'] ?? '').toString().toLowerCase();
              final cls = (s['class_name'] ?? '').toString().toLowerCase();
              final sec = (s['section_name'] ?? '').toString().toLowerCase();
              return name.contains(query) ||
                  roll.contains(query) ||
                  cls.contains(query) ||
                  sec.contains(query);
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: AppColors.border),
              ),
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Dialog Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select Student',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${results.length} students found',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.deepForest,
                          ),
                          onPressed: () => Navigator.pop(dialogCtx),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Search input
                    TextField(
                      autofocus: true,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Search by name or roll number...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withValues(alpha: 0.4),
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: AppColors.deepForest,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 16),
                                onPressed: () =>
                                    setDialogState(() => searchQuery = ''),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.deepForest,
                          ),
                        ),
                      ),
                      onChanged: (val) =>
                          setDialogState(() => searchQuery = val),
                    ),
                    const SizedBox(height: 12),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    const SizedBox(height: 8),

                    // Student items list
                    Flexible(
                      child: results.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 32,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_off_outlined,
                                      size: 36,
                                      color: Colors.black.withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'No students match "$searchQuery"',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: results.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: AppColors.border,
                                  ),
                              itemBuilder: (context, index) {
                                final st = results[index];
                                final studentId = st['user_id']?.toString();
                                final isSelected =
                                    studentId == _selectedStudentId;
                                final name = st['student_name'] ?? 'Student';
                                final cls = st['class_name'] ?? 'Class';
                                final sec =
                                    st['section_name'] != null &&
                                        st['section_name'].toString().isNotEmpty
                                    ? 'Sec ${st['section_name']}'
                                    : '';
                                final roll =
                                    st['roll_number'] != null &&
                                        st['roll_number'].toString().isNotEmpty
                                    ? 'Roll ${st['roll_number']}'
                                    : '';

                                return ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  leading: CircleAvatar(
                                    radius: 15,
                                    backgroundColor: isSelected
                                        ? AppColors.deepForest
                                        : AppColors.deepForest.withValues(
                                            alpha: 0.08,
                                          ),
                                    child: Text(
                                      name.isNotEmpty
                                          ? name[0].toUpperCase()
                                          : 'S',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.deepForest,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  subtitle: Text(
                                    [
                                      cls,
                                      sec,
                                      roll,
                                    ].where((e) => e.isNotEmpty).join(' • '),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.black.withValues(
                                        alpha: 0.55,
                                      ),
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.deepForest,
                                          size: 20,
                                        )
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _selectedStudentId = studentId;
                                    });
                                    Navigator.pop(dialogCtx);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FeedbackProvider>();
    final rawStudents = (provider.options['students'] as List?) ?? [];
    final classesList = (provider.options['classes'] as List?) ?? [];
    final sectionsList = (provider.options['sections'] as List?) ?? [];

    // Filter sections by selected class
    final filteredSections = sectionsList.where((sec) {
      if (_selectedClassId == null || _selectedClassId == 'ALL') return true;
      return sec['class_id'] == _selectedClassId;
    }).toList();

    // Filter students by class and section
    final filteredStudents = rawStudents.where((st) {
      if (_selectedClassId != null &&
          _selectedClassId != 'ALL' &&
          st['class_id'] != _selectedClassId) {
        return false;
      }
      if (_selectedSectionId != null &&
          _selectedSectionId != 'ALL' &&
          st['section_id'] != _selectedSectionId) {
        return false;
      }
      return true;
    }).toList();

    final effectiveStudentId = (_selectedStudentId != null &&
            filteredStudents.any(
              (s) => s['user_id']?.toString() == _selectedStudentId,
            ))
        ? _selectedStudentId
        : null;

    final selectedStudent = filteredStudents.cast<dynamic>().firstWhere(
      (s) => s['user_id']?.toString() == effectiveStudentId,
      orElse: () => null,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Student Feedback & Remarks',
          style: TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w900,
            fontSize: 19,
            letterSpacing: 0,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Switcher
              const Text(
                'Feedback Type *',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildCategoryBtn(
                      'COMPLIMENT',
                      'Praise',
                      Icons.thumb_up_alt_outlined,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildCategoryBtn(
                      'FEEDBACK',
                      'Suggestion',
                      Icons.lightbulb_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildCategoryBtn(
                      'COMPLAINT',
                      'Concern',
                      Icons.warning_amber_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter by Class & Section Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filter by Class & Section',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Class Filter
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedClassId,
                                isExpanded: true,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.deepForest,
                                  fontWeight: FontWeight.w600,
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: 'ALL',
                                    child: Text('All Classes'),
                                  ),
                                  ...classesList.map<DropdownMenuItem<String>>((
                                    c,
                                  ) {
                                    return DropdownMenuItem(
                                      value: c['id']?.toString(),
                                      child: Text(
                                        c['name']?.toString() ?? 'Class',
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (val) {
                                  setState(() {
                                    _selectedClassId = val;
                                    _selectedSectionId = 'ALL';
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Section Filter
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedSectionId,
                                isExpanded: true,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.deepForest,
                                  fontWeight: FontWeight.w600,
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: 'ALL',
                                    child: Text('All Sections'),
                                  ),
                                  ...filteredSections
                                      .map<DropdownMenuItem<String>>((sec) {
                                        return DropdownMenuItem(
                                          value: sec['id']?.toString(),
                                          child: Text('Sec ${sec['name']}'),
                                        );
                                      }),
                                ],
                                onChanged: (val) {
                                  setState(() => _selectedSectionId = val);
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Student Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Student *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                    ),
                  ),
                  Text(
                    '${filteredStudents.length} available',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (filteredStudents.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'No students match this class/section filter.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.amber.shade900,
                    ),
                  ),
                )
              else
                InkWell(
                  onTap: () =>
                      _openStudentSearchDialog(context, filteredStudents),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selectedStudent != null
                            ? AppColors.deepForest
                            : AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: selectedStudent != null
                              ? AppColors.deepForest
                              : AppColors.deepForest.withValues(alpha: 0.08),
                          child: selectedStudent != null
                              ? Text(
                                  (selectedStudent['student_name'] ?? 'S')[0]
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_search_rounded,
                                  size: 18,
                                  color: AppColors.deepForest,
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: selectedStudent != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      selectedStudent['student_name'] ??
                                          'Student',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${selectedStudent['class_name'] ?? 'Class'}${selectedStudent['section_name'] != null && selectedStudent['section_name'].toString().isNotEmpty ? ' - ${selectedStudent['section_name']}' : ''}${selectedStudent['roll_number'] != null && selectedStudent['roll_number'].toString().isNotEmpty ? ' • Roll ${selectedStudent['roll_number']}' : ''}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Tap to search & select student...',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black.withValues(alpha: 0.45),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.deepForest.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Select',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.search_rounded,
                                size: 14,
                                color: AppColors.deepForest,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 14),

              // Subject / Title
              const Text(
                'Subject / Title *',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText:
                      'e.g. Great improvement in Mathematics problem solving',
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.35),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Description
              const Text(
                'Remarks Details *',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Required' : null,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Write constructive remarks or specify details...',
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.35),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (_category == 'COMPLAINT') ...[
                const Text(
                  'Priority Level *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _priority,
                      isExpanded: true,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.deepForest,
                        fontWeight: FontWeight.w600,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'LOW',
                          child: Text('Low Priority'),
                        ),
                        DropdownMenuItem(
                          value: 'MEDIUM',
                          child: Text('Medium Priority'),
                        ),
                        DropdownMenuItem(
                          value: 'HIGH',
                          child: Text('High Priority'),
                        ),
                        DropdownMenuItem(
                          value: 'URGENT',
                          child: Text(
                            'Urgent (Requires Immediate Admin Attention)',
                          ),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _priority = val ?? 'MEDIUM'),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              const SizedBox(height: 10),

              // Submit Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                onPressed:
                    (provider.isSubmitting ||
                        filteredStudents.isEmpty ||
                        _selectedStudentId == null)
                    ? null
                    : _submit,
                child: provider.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Submit Remark',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBtn(String key, String label, IconData icon) {
    final isSelected = _category == key;
    final fgColor = isSelected
        ? Colors.white
        : Colors.black.withValues(alpha: 0.7);
    return GestureDetector(
      onTap: () => setState(() => _category = key),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.deepForest : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fgColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
