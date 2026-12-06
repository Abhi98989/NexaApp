import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/widgets/app_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import '../../model/create_notice_dto.dart';
import '../../model/notice_model.dart';
import '../../provider/notice_provider.dart';

class CreateNoticeScreen extends StatefulWidget {
  final NoticeModel? editNotice;

  const CreateNoticeScreen({super.key, this.editNotice});

  @override
  State<CreateNoticeScreen> createState() => _CreateNoticeScreenState();
}

class _CreateNoticeScreenState extends State<CreateNoticeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subheadingController = TextEditingController();
  final _bodyController = TextEditingController();

  String _category = 'GENERAL';
  final String _priority = 'NORMAL';
  String _audienceType = 'ALL'; // ALL, STUDENTS, CLASS, TEACHERS
  String? _selectedClass = 'Class 10';
  bool _isPublic = false;
  bool _sendSms = false;
  bool _allowComments = true;
  bool _allowReactions = true;
  bool _isSubmitting = false;
  String _uploadStatus = '';

  File? _pickedImage;
  String? _existingImageUrl;

  PlatformFile? _pickedDocument;
  String? _existingAttachmentUrl;

  final List<Map<String, dynamic>> _categories = [
    {
      'code': 'GENERAL',
      'label': 'General',
      'icon': Icons.campaign_rounded,
      'color': Color(0xFF475569),
    },
    {
      'code': 'EVENT',
      'label': 'Event',
      'icon': Icons.event_rounded,
      'color': Color(0xFFD97706),
    },
    {
      'code': 'MEETING',
      'label': 'Meeting',
      'icon': Icons.groups_rounded,
      'color': Color(0xFF4F46E5),
    },
    {
      'code': 'EXAM',
      'label': 'Exam',
      'icon': Icons.assignment_outlined,
      'color': Color(0xFF2563EB),
    },
    {
      'code': 'HOLIDAY',
      'label': 'Holiday',
      'icon': Icons.beach_access_rounded,
      'color': Color(0xFF059669),
    },
    {
      'code': 'CLASS_UPDATE',
      'label': 'Class Update',
      'icon': Icons.school_rounded,
      'color': Color(0xFF7C3AED),
    },
  ];

  final List<Map<String, dynamic>> _audienceOptions = [
    {'code': 'ALL', 'label': 'Everyone', 'icon': Icons.public_rounded},
    {
      'code': 'STUDENTS',
      'label': 'Students & Parents',
      'icon': Icons.family_restroom_rounded,
    },
    {'code': 'CLASS', 'label': 'Specific Class', 'icon': Icons.class_rounded},
    {
      'code': 'TEACHERS',
      'label': 'Teachers & Staff',
      'icon': Icons.badge_rounded,
    },
  ];

  final List<String> _classes = [
    'Nursery',
    'LKG',
    'UKG',
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
    'Class 11',
    'Class 12',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editNotice != null) {
      final n = widget.editNotice!;
      _titleController.text = n.title;
      _subheadingController.text = n.subheading ?? '';
      _bodyController.text = n.description;
      _category = n.category.toUpperCase().replaceAll(' ', '_');
      _audienceType = n.audienceType;
      _isPublic = n.isPublic;
      _existingImageUrl = n.imageUrl;
      _existingAttachmentUrl = n.attachmentUrl;
      if (n.className != null && n.className!.isNotEmpty) {
        _selectedClass = n.className;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subheadingController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null && mounted) {
      setState(() {
        _pickedImage = File(picked.path);
        _existingImageUrl = null;
      });
    }
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'doc', 'xlsx', 'txt'],
    );
    if (result != null && result.files.isNotEmpty && mounted) {
      setState(() {
        _pickedDocument = result.files.first;
        _existingAttachmentUrl = null;
      });
    }
  }

  Future<void> _submitNotice() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _uploadStatus = 'Preparing announcement...';
    });

    final provider = context.read<NoticeProvider>();
    String? uploadedImageUrl = _existingImageUrl;
    String? uploadedAttachmentUrl = _existingAttachmentUrl;

    try {
      // 1. Upload Image if newly picked
      if (_pickedImage != null) {
        if (mounted) setState(() => _uploadStatus = 'Uploading image...');
        final url = await provider.uploadNoticeFile(_pickedImage!.path);
        if (!mounted) return;
        if (url != null && url.isNotEmpty) {
          uploadedImageUrl = url;
        }
      }

      // 2. Upload Document if newly picked
      if (_pickedDocument != null && _pickedDocument!.path != null) {
        if (mounted) setState(() => _uploadStatus = 'Uploading document...');
        final url = await provider.uploadNoticeFile(_pickedDocument!.path!);
        if (!mounted) return;
        if (url != null && url.isNotEmpty) {
          uploadedAttachmentUrl = url;
        }
      }

      if (!mounted) return;
      setState(
        () => _uploadStatus = widget.editNotice != null
            ? 'Updating notice...'
            : 'Publishing notice...',
      );

      final dto = CreateNoticeDto(
        title: _titleController.text.trim(),
        subheading: _subheadingController.text.trim().isNotEmpty
            ? _subheadingController.text.trim()
            : null,
        body: _bodyController.text.trim(),
        category: _category,
        priority: _priority,
        audienceType: _audienceType,
        classId: _audienceType == 'CLASS' ? _selectedClass : null,
        isPublic: _isPublic,
        sendSms: _sendSms,
        imageUrl: uploadedImageUrl,
        attachmentUrl: uploadedAttachmentUrl,
      );

      bool success;
      if (widget.editNotice != null) {
        success = await provider.updateNotice(widget.editNotice!.id, dto);
      } else {
        success = await provider.createNotice(dto);
      }

      if (mounted) {
        setState(() => _isSubmitting = false);
        if (success) {
          AppSnackbar.showSuccess(
            context,
            widget.editNotice != null
                ? 'Announcement updated successfully.'
                : 'Announcement published successfully.',
          );
          Navigator.pop(context);
        } else {
          AppSnackbar.showError(
            context,
            'Unable to publish notice. Please verify connection and retry.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppSnackbar.showError(
          context,
          'Error: ${e.toString().replaceAll('Exception: ', '')}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editNotice != null;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.deepForest,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Edit Announcement' : 'Post Announcement',
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(12.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Notice Information Card
                      buildSectionCard(
                        title: 'Notice Information',
                        icon: Icons.edit_note_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildFieldLabel('Title *'),
                            TextFormField(
                              controller: _titleController,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter a notice title'
                                  : null,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepForest,
                              ),
                              decoration: inputDecoration(
                                hint: 'e.g. Annual Sports Meet & Schedule',
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Category Selector Chips
                            buildFieldLabel('Category *'),
                            SizedBox(
                              height: 32,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _categories.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 6),
                                itemBuilder: (context, index) {
                                  final cat = _categories[index];
                                  final isSelected = _category == cat['code'];
                                  final color = cat['color'] as Color;

                                  return GestureDetector(
                                    onTap: () =>
                                        setState(() => _category = cat['code']),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.deepForest
                                            : AppColors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.deepForest
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            cat['icon'] as IconData,
                                            size: 13,
                                            color: isSelected
                                                ? Colors.white
                                                : color,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            cat['label'] as String,
                                            style: TextStyle(
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppColors.deepForest,
                                              fontSize: 11,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Short Summary (Optional)
                            buildFieldLabel('Summary / Subtitle (Optional)'),
                            TextFormField(
                              controller: _subheadingController,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF334155),
                              ),
                              decoration: inputDecoration(
                                hint:
                                    'Brief preview line shown on notification banners',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 2. Audience & Scope Card
                      buildSectionCard(
                        title: 'Audience & Scope',
                        icon: Icons.groups_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildFieldLabel('Who should receive this?'),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _audienceOptions.map((opt) {
                                final isSelected = _audienceType == opt['code'];
                                return GestureDetector(
                                  onTap: () => setState(
                                    () => _audienceType = opt['code'],
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.deepForest
                                          : const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.deepForest
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          opt['icon'] as IconData,
                                          size: 13,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.textMuted,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          opt['label'] as String,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.deepForest,
                                            fontSize: 11.5,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            // Class Picker if "Specific Class" is chosen
                            if (_audienceType == 'CLASS') ...[
                              const SizedBox(height: 10),
                              buildFieldLabel('Target Class / Grade'),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedClass,
                                    isExpanded: true,
                                    items: _classes
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c,
                                            child: Text(
                                              c,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.deepForest,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedClass = val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 10),
                            const Divider(height: 1, color: AppColors.border),
                            const SizedBox(height: 8),

                            // Public Notice Switch
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'Public Website Announcement',
                                      style: TextStyle(
                                        color: AppColors.deepForest,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Visible to visitors on public school web portal',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch.adaptive(
                                  value: _isPublic,
                                  activeTrackColor: AppColors.tealDark,
                                  onChanged: (v) =>
                                      setState(() => _isPublic = v),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 3. Announcement Body Card
                      buildSectionCard(
                        title: 'Announcement Details',
                        icon: Icons.article_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildFieldLabel('Full Content *'),
                            TextFormField(
                              controller: _bodyController,
                              minLines: 5,
                              maxLines: 12,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter the announcement content'
                                  : null,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: Color(0xFF1E293B),
                              ),
                              decoration: inputDecoration(
                                hint:
                                    'Write detailed instructions, event agenda, academic schedule, or instructions...',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 4. Attachments (Images & Files)
                      buildSectionCard(
                        title: 'Attachments',
                        icon: Icons.attach_file_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickImage,
                                    icon: const Icon(
                                      Icons.image_outlined,
                                      size: 15,
                                      color: Color(0xFF2563EB),
                                    ),
                                    label: const Text(
                                      'Attach Image',
                                      style: TextStyle(
                                        color: Color(0xFF2563EB),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      side: const BorderSide(
                                        color: Color(0xFFBFDBFE),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickDocument,
                                    icon: const Icon(
                                      Icons.description_outlined,
                                      size: 15,
                                      color: Color(0xFF059669),
                                    ),
                                    label: const Text(
                                      'Attach PDF',
                                      style: TextStyle(
                                        color: Color(0xFF059669),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      side: const BorderSide(
                                        color: Color(0xFFA7F3D0),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Image Attachment Preview
                            if (_pickedImage != null ||
                                (_existingImageUrl != null &&
                                    _existingImageUrl!.isNotEmpty)) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: _pickedImage != null
                                          ? Image.file(
                                              _pickedImage!,
                                              width: 38,
                                              height: 38,
                                              fit: BoxFit.cover,
                                            )
                                          : AppNetworkImage(
                                              imageUrl:
                                                  _existingImageUrl!.startsWith(
                                                    'http',
                                                  )
                                                  ? _existingImageUrl!
                                                  : '${ApiEndpoints.origin}${_existingImageUrl!.startsWith('/') ? '' : '/'}$_existingImageUrl',
                                              width: 38,
                                              height: 38,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        _pickedImage != null
                                            ? 'Selected Image (${_pickedImage!.path.split('/').last})'
                                            : 'Attached Image',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.deepForest,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: Color(0xFFDC2626),
                                      ),
                                      onPressed: () => setState(() {
                                        _pickedImage = null;
                                        _existingImageUrl = null;
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Document Attachment Preview
                            if (_pickedDocument != null ||
                                (_existingAttachmentUrl != null &&
                                    _existingAttachmentUrl!.isNotEmpty)) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.picture_as_pdf_rounded,
                                      color: Color(0xFFDC2626),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        _pickedDocument != null
                                            ? _pickedDocument!.name
                                            : 'Attached Document',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.deepForest,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: Color(0xFFDC2626),
                                      ),
                                      onPressed: () => setState(() {
                                        _pickedDocument = null;
                                        _existingAttachmentUrl = null;
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 5. Engagement & Broadcast Settings
                      buildSectionCard(
                        title: 'Engagement & Broadcast',
                        icon: Icons.tune_rounded,
                        child: Column(
                          children: [
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Allow Community Comments',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              subtitle: const Text(
                                'Let parents, teachers or students reply',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              value: _allowComments,
                              activeTrackColor: AppColors.tealDark,
                              onChanged: (v) =>
                                  setState(() => _allowComments = v),
                            ),
                            const Divider(height: 1, color: AppColors.border),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Allow Quick Reactions',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              subtitle: const Text(
                                'Allow viewers to like/acknowledge',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              value: _allowReactions,
                              activeTrackColor: AppColors.tealDark,
                              onChanged: (v) =>
                                  setState(() => _allowReactions = v),
                            ),
                            const Divider(height: 1, color: AppColors.border),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Broadcast SMS Alert',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              subtitle: const Text(
                                'Dispatches SMS alerts via School SIM Relay to registered phones',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              value: _sendSms,
                              activeTrackColor: AppColors.tealDark,
                              onChanged: (v) => setState(() => _sendSms = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Sticky Bottom Action Bar
            Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitNotice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: _isSubmitting
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _uploadStatus,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          isEditing ? 'Save Changes' : 'Publish Announcement',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.tealDark),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.deepForest, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
    );
  }
}
