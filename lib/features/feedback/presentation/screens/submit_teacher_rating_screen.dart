import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../provider/feedback_provider.dart';

class SubmitTeacherRatingScreen extends StatefulWidget {
  const SubmitTeacherRatingScreen({super.key});

  @override
  State<SubmitTeacherRatingScreen> createState() =>
      _SubmitTeacherRatingScreenState();
}

class _SubmitTeacherRatingScreenState extends State<SubmitTeacherRatingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _category = 'COMPLIMENT'; // COMPLIMENT, FEEDBACK, COMPLAINT
  String _targetType = 'TEACHER'; // TEACHER, SCHOOL_ADMIN
  String? _selectedTeacherId;
  double _rating = 5.0;
  final String _priority = 'MEDIUM';
  bool _isAnonymous = false;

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
    if (_targetType == 'TEACHER' &&
        (_selectedTeacherId == null || _selectedTeacherId!.isEmpty)) {
      AppSnackbar.showError(context, 'Please select a teacher or staff member');
      return;
    }

    final provider = context.read<FeedbackProvider>();
    final success = await provider.submitFeedback(
      targetType: _targetType,
      targetUserId: _targetType == 'TEACHER' ? _selectedTeacherId : null,
      category: _category,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      rating: _category == 'COMPLIMENT' ? _rating : null,
      priority: _priority,
      isAnonymous: _isAnonymous,
    );

    if (success && mounted) {
      AppSnackbar.showSuccess(
        context,
        _category == 'COMPLAINT'
            ? 'Issue reported successfully'
            : 'Thank you for your feedback!',
      );
      Navigator.pop(context);
    } else {
      if (mounted) {
        AppSnackbar.showError(context, 'Failed to submit. Please try again.');
      }
    }
  }

  void _openTeacherSearchDialog(BuildContext context, List teachersList) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final query = searchQuery.trim().toLowerCase();
            final results = teachersList.where((t) {
              if (query.isEmpty) return true;
              final name = (t['teacher_name'] ?? '').toString().toLowerCase();
              final sub = (t['subject_name'] ?? '').toString().toLowerCase();
              return name.contains(query) || sub.contains(query);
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
                              'Select Teacher or Staff',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${results.length} teachers & staff available',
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
                        hintText: 'Search by name, subject, or role...',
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

                    // Teacher items list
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
                                      'No teachers match "$searchQuery"',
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
                                final t = results[index];
                                final teacherId = t['user_id']?.toString();
                                final isSelected =
                                    teacherId == _selectedTeacherId;
                                final name = t['teacher_name'] ?? 'Teacher';
                                final sub = t['subject_name'] ?? '';
                                final isMyTeacher =
                                    t['is_my_teacher'] == true ||
                                    sub.contains('(My Teacher)');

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
                                          : 'T',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.deepForest,
                                      ),
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w700,
                                            color: AppColors.deepForest,
                                          ),
                                        ),
                                      ),
                                      if (isMyTeacher) ...[
                                        const SizedBox(width: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFECFDF5),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            border: Border.all(
                                              color: AppColors.deepForest
                                                  .withValues(alpha: 0.2),
                                            ),
                                          ),
                                          child: const Text(
                                            'My Teacher',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.deepForest,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  subtitle: sub.isNotEmpty
                                      ? Text(
                                          sub,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.black.withValues(
                                              alpha: 0.55,
                                            ),
                                          ),
                                        )
                                      : null,
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.deepForest,
                                          size: 20,
                                        )
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _selectedTeacherId = teacherId;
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
    final teachersList = (provider.options['teachers'] as List?) ?? [];

    final effectiveTeacherId = (_selectedTeacherId != null &&
            teachersList.any(
              (t) => t['user_id']?.toString() == _selectedTeacherId,
            ))
        ? _selectedTeacherId
        : null;

    final selectedTeacher = teachersList.cast<dynamic>().firstWhere(
      (t) => t['user_id']?.toString() == effectiveTeacherId,
      orElse: () => null,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Give Feedback / Compliment',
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
                      'Compliment',
                      Icons.star_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildCategoryBtn(
                      'FEEDBACK',
                      'Feedback',
                      Icons.lightbulb_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildCategoryBtn(
                      'COMPLAINT',
                      'Complaint',
                      Icons.warning_amber_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Target Selector
              const Text(
                'Send To *',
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
                    value: _targetType,
                    isExpanded: true,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.deepForest,
                      fontWeight: FontWeight.w600,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'TEACHER',
                        child: Text('Teacher / Faculty / Staff'),
                      ),
                      DropdownMenuItem(
                        value: 'SCHOOL_ADMIN',
                        child: Text('School Administration'),
                      ),
                    ],
                    onChanged: (val) =>
                        setState(() => _targetType = val ?? 'TEACHER'),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (_targetType == 'TEACHER') ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Teacher or Staff *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      '${teachersList.length} available',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: teachersList.isEmpty
                      ? null
                      : () => _openTeacherSearchDialog(context, teachersList),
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
                        color: selectedTeacher != null
                            ? AppColors.deepForest
                            : AppColors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: selectedTeacher != null
                              ? AppColors.deepForest
                              : AppColors.deepForest.withValues(alpha: 0.08),
                          child: selectedTeacher != null
                              ? Text(
                                  (selectedTeacher['teacher_name'] ?? 'T')[0]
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
                          child: selectedTeacher != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      selectedTeacher['teacher_name'] ??
                                          'Teacher',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      selectedTeacher['subject_name'] ??
                                          'Faculty / Staff',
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
                                  teachersList.isEmpty
                                      ? 'No teachers found'
                                      : 'Tap to search & select teacher or staff...',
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
              ],

              // Star Rating for Compliments
              if (_category == 'COMPLIMENT') ...[
                const Text(
                  'Rating *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ...List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < _rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 32,
                          color: Colors.amber.shade700,
                        ),
                        onPressed: () => setState(() => _rating = index + 1.0),
                      );
                    }),
                    Text(
                      '${_rating.toInt()} / 5',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],

              // Subject / Title
              const Text(
                'Subject / Summary *',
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
                  hintText: 'e.g. Great Science laboratory session!',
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
                'Detailed Message *',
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
                  hintText:
                      'Write your compliments, feedback, or report details here...',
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

              // Anonymous Checkbox
              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  value: _isAnonymous,
                  activeColor: AppColors.deepForest,
                  title: const Text(
                    'Submit Anonymously',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepForest,
                    ),
                  ),
                  subtitle: Text(
                    'Hides your identity from the recipient',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                  onChanged: (val) =>
                      setState(() => _isAnonymous = val ?? false),
                ),
              ),
              const SizedBox(height: 24),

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
                        (_targetType == 'TEACHER' &&
                            _selectedTeacherId == null))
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
                        'Submit Feedback',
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
