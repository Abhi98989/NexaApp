import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/utils/ui_helpers.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import '../../../../../core/constants/app_colors.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import '../../../../../core/utils/file_picker_helper.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../model/homework_model.dart';
import '../../provider/homework_provider.dart';

class CreateHomeworkScreen extends StatefulWidget {
  final TeacherHomeworkModel? editModel;

  const CreateHomeworkScreen({super.key, this.editModel});

  @override
  State<CreateHomeworkScreen> createState() => _CreateHomeworkScreenState();
}

class _CreateHomeworkScreenState extends State<CreateHomeworkScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedTeacherAssignmentId;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _marksController = TextEditingController();

  DateTime _dueDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _dueTime = const TimeOfDay(hour: 23, minute: 59);

  bool _allowLateSubmission = true;
  String _status = 'PUBLISHED';
  final List<PlatformFile> _pickedFiles = [];
  List<HomeworkAttachmentModel> _existingAttachments = [];

  @override
  void initState() {
    super.initState();
    if (widget.editModel != null) {
      final m = widget.editModel!;
      _titleController.text = m.title;
      _descriptionController.text = m.description;
      if (m.totalMarks != null) {
        _marksController.text = m.totalMarks.toString();
      }
      _selectedTeacherAssignmentId = m.teacherAssignmentId;
      _allowLateSubmission = m.allowLateSubmission;
      _status = m.status;
      if (m.dueDate != null) {
        final parsed = DateTime.tryParse(m.dueDate!);
        if (parsed != null) {
          _dueDate = parsed;
          _dueTime = TimeOfDay(hour: parsed.hour, minute: parsed.minute);
        }
      }
      if (m.attachments.isNotEmpty) {
        _existingAttachments = List.from(m.attachments);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _marksController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepForest,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: _dueTime,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.deepForest,
                onPrimary: AppColors.white,
                surface: AppColors.white,
                onSurface: AppColors.deepForest,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          _dueDate = pickedDate;
          _dueTime = pickedTime;
        });
      } else {
        setState(() {
          _dueDate = pickedDate;
        });
      }
    }
  }

  Future<void> _handleSubmit(HomeworkProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedTeacherAssignmentId == null ||
        _selectedTeacherAssignmentId!.isEmpty) {
      AppSnackbar.showError(context, 'Please select a class and subject');
      return;
    }

    final dueDateTime = DateTime(
      _dueDate.year,
      _dueDate.month,
      _dueDate.day,
      _dueTime.hour,
      _dueTime.minute,
    );

    final payload = {
      'teacherAssignmentId': _selectedTeacherAssignmentId,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'dueDate': dueDateTime.toIso8601String(),
      'totalMarks': int.tryParse(_marksController.text.trim()),
      'status': _status,
      'allowLateSubmission': _allowLateSubmission,
      'attachments': [
        ..._existingAttachments.map((e) => e.toJson()),
        ..._pickedFiles.map((f) => {'name': f.name, 'path': f.path ?? ''}),
      ],
    };

    bool success;
    if (widget.editModel != null) {
      success = await provider.updateAssignment(widget.editModel!.id, payload);
    } else {
      success = await provider.createAssignment(payload);
    }

    if (!mounted) return;
    if (success) {
      AppSnackbar.showSuccess(
        context,
        provider.successMessage ?? 'Assignment saved!',
      );
      Navigator.pop(context);
    } else {
      AppSnackbar.showError(
        context,
        provider.error ?? 'Failed to save assignment',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeworkProvider>();
    final options = provider.options;

    if (_selectedTeacherAssignmentId == null && options.isNotEmpty) {
      _selectedTeacherAssignmentId = options.first.teacherAssignmentId;
    }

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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.editModel != null ? 'Edit Homework' : 'Create Homework',
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Target Class & Subject Dropdown
              _buildSectionHeader(
                'Assign To Class & Subject',
                Icons.school_rounded,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value:
                        options.any(
                          (o) =>
                              o.teacherAssignmentId ==
                              _selectedTeacherAssignmentId,
                        )
                        ? _selectedTeacherAssignmentId
                        : (options.isNotEmpty
                              ? options.first.teacherAssignmentId
                              : null),
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.deepForest,
                    ),
                    hint: const Text(
                      'Select Class & Subject',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    items: options.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt.teacherAssignmentId,
                        child: Text(
                          opt.displayName,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedTeacherAssignmentId = val;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title Field
              _buildSectionHeader('Assignment Title', Icons.title_rounded),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _titleController,
                hintText: 'e.g. Chapter 4 Practice Exercises',
                maxLength: 100,
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Title is required'
                    : null,
              ),
              const SizedBox(height: 20),

              // Description & Instructions
              _buildSectionHeader(
                'Instructions / Details',
                Icons.description_outlined,
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _descriptionController,
                hintText:
                    'Provide guidelines, reference chapters, or questions...',
                maxLines: 4,
                maxLength: 1000,
              ),
              const SizedBox(height: 20),

              // Due Date & Time Picker
              _buildSectionHeader(
                'Submission Deadline',
                Icons.calendar_today_rounded,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDueDate,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE6F4EA),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          size: 18,
                          color: Color(0xFF0F766E),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Due Date & Time',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_dueDate.day}/${_dueDate.month}/${_dueDate.year} at ${_dueTime.format(context)}',
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.edit_calendar_rounded,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Total Marks & Late Submission Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          'Total Marks',
                          Icons.star_border_rounded,
                        ),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: _marksController,
                          hintText: 'e.g. 100',
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader('Status', Icons.publish_rounded),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _status,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                  value: 'PUBLISHED',
                                  child: Text(
                                    'Publish Now',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'DRAFT',
                                  child: Text(
                                    'Save Draft',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _status = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Attachments
              _buildSectionHeader('Attachments', Icons.attach_file_rounded),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  FilePickerHelper.showAttachmentOptions(
                    context: context,
                    onFilesPicked: (files) {
                      final validFiles = files
                          .where((f) => f.size <= 100 * 1024 * 1024)
                          .toList();
                      if (validFiles.length < files.length) {
                        AppSnackbar.showError(
                          context,
                          'Some files exceed the 100MB limit',
                        );
                      }
                      if (validFiles.isNotEmpty) {
                        setState(() {
                          _pickedFiles.addAll(validFiles);
                        });
                      }
                    },
                    onPhotoTaken: (photo) {
                      if (photo.size <= 100 * 1024 * 1024) {
                        setState(() {
                          _pickedFiles.add(photo);
                        });
                      } else {
                        AppSnackbar.showError(
                          context,
                          'Photo exceeds the 100MB limit',
                        );
                      }
                    },
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.upload_file_rounded,
                        color: AppColors.deepForest,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Upload Reference Files (Optional)',
                          style: TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_existingAttachments.isNotEmpty ||
                  _pickedFiles.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    children: [
                      if (_existingAttachments.isNotEmpty)
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _existingAttachments.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFFF3F4F6),
                          ),
                          itemBuilder: (context, index) {
                            final file = _existingAttachments[index];
                            return Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                dense: true,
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
                                  size: 20,
                                ),
                                title: Text(
                                  file.fileName,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepForest,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _existingAttachments.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      if (_existingAttachments.isNotEmpty &&
                          _pickedFiles.isNotEmpty)
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                      if (_pickedFiles.isNotEmpty)
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _pickedFiles.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFFF3F4F6),
                          ),
                          itemBuilder: (context, index) {
                            final file = _pickedFiles[index];
                            return Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                dense: true,
                                onTap: file.path != null
                                    ? () => OpenFile.open(file.path)
                                    : null,
                                leading: const Icon(
                                  Icons.insert_drive_file_rounded,
                                  color: Color(0xFF0F766E),
                                  size: 20,
                                ),
                                title: Text(
                                  file.name,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepForest,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _pickedFiles.removeAt(index);
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Allow Late Submission Switch
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Allow Late Submission',
                          style: TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Students can submit after due date',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _allowLateSubmission,
                      activeThumbColor: AppColors.deepForest,
                      activeTrackColor: const Color(0xFFE6F4EA),
                      onChanged: (val) =>
                          setState(() => _allowLateSubmission = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: provider.saving
                      ? null
                      : () => _handleSubmit(provider),
                  icon: provider.saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    provider.saving
                        ? 'Saving...'
                        : (widget.editModel != null
                              ? 'Update Homework'
                              : 'Post Homework'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF0F766E)),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
