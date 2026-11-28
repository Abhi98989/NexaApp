import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/meeting_model.dart';
import '../../provider/meeting_provider.dart';

class ScheduleMeetingScreen extends StatefulWidget {
  final String userId;

  const ScheduleMeetingScreen({super.key, required this.userId});

  @override
  State<ScheduleMeetingScreen> createState() => _ScheduleMeetingScreenState();
}

class _ScheduleMeetingScreenState extends State<ScheduleMeetingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();

  String _meetingType = 'PTM';
  String _meetingMode = 'ONLINE';
  String _targetRole = 'PARENTS';

  DateTime _meetingDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 11, minute: 0);

  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _meetingDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepForest,
              onPrimary: Colors.white,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _meetingDate = picked);
    }
  }

  Future<void> _selectTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepForest,
              onPrimary: Colors.white,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _startTime = picked;
          _endTime = picked.hour >= 23
              ? const TimeOfDay(hour: 23, minute: 59)
              : TimeOfDay(hour: picked.hour + 1, minute: picked.minute);
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final startDt = DateTime(
      _meetingDate.year,
      _meetingDate.month,
      _meetingDate.day,
      _startTime.hour,
      _startTime.minute,
    );

    final endDt = DateTime(
      _meetingDate.year,
      _meetingDate.month,
      _meetingDate.day,
      _endTime.hour,
      _endTime.minute,
    );

    if (endDt.isBefore(startDt) || endDt.isAtSameMomentAs(startDt)) {
      AppSnackbar.showError(context, 'End time must be after start time.');
      return;
    }

    setState(() => _isSubmitting = true);

    final newMeeting = MeetingModel(
      id: '',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      meetingType: _meetingType,
      meetingMode: _meetingMode,
      meetingLink: _linkController.text.trim(),
      startTime: startDt,
      endTime: endDt,
      hostId: widget.userId,
      targetRole: _targetRole,
    );

    final provider = Provider.of<MeetingProvider>(context, listen: false);
    final success = await provider.scheduleNewMeeting(newMeeting);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      AppSnackbar.showSuccess(context, 'Meeting scheduled successfully!');
      Navigator.pop(context, true);
    } else {
      AppSnackbar.showError(
        context,
        'Failed to schedule meeting. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, MMM d, yyyy');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close_rounded,
            size: 18,
            color: AppColors.deepForest,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Schedule Session',
          style: TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w900,
            fontSize: 19,
            letterSpacing: 0,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Section 1: Overview
              buildSectionCard(
                title: 'Session Details',
                icon: Icons.edit_calendar_rounded,
                children: [
                  buildFieldLabel('Session Title *'),
                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepForest,
                    ),
                    decoration: inputDecoration(
                      'e.g. Grade 10 Parent-Teacher Conference',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  buildFieldLabel('Session Type'),
                  DropdownButtonFormField<String>(
                    initialValue: _meetingType,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepForest,
                    ),
                    decoration: inputDecoration(''),
                    items: const [
                      DropdownMenuItem(
                        value: 'PTM',
                        child: Text('Parent-Teacher Meeting (PTM)'),
                      ),
                      DropdownMenuItem(
                        value: 'ONLINE_CLASS',
                        child: Text('Class Doubt / Revision'),
                      ),
                      DropdownMenuItem(
                        value: 'STAFF_MEETING',
                        child: Text('Staff Meeting'),
                      ),
                      DropdownMenuItem(
                        value: 'GENERAL',
                        child: Text('General Session'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _meetingType = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  buildFieldLabel('Target Audience'),
                  DropdownButtonFormField<String>(
                    initialValue: _targetRole,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepForest,
                    ),
                    decoration: inputDecoration(''),
                    items: const [
                      DropdownMenuItem(
                        value: 'PARENTS',
                        child: Text('Parents Only'),
                      ),
                      DropdownMenuItem(
                        value: 'STUDENTS',
                        child: Text('Students Only'),
                      ),
                      DropdownMenuItem(
                        value: 'TEACHERS',
                        child: Text('Teachers Only'),
                      ),
                      DropdownMenuItem(
                        value: 'ALL',
                        child: Text('All (Parents, Students & Teachers)'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _targetRole = val);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Section 2: Format & Location
              buildSectionCard(
                title: 'Format & Location',
                icon: Icons.hub_rounded,
                children: [
                  buildFieldLabel('Delivery Mode'),
                  Row(
                    children: [
                      Expanded(
                        child: buildModeSelector(
                          'ONLINE',
                          'Online Call',
                          'Google Meet / Zoom',
                          Icons.videocam_rounded,
                          _meetingMode == 'ONLINE',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: buildModeSelector(
                          'IN_PERSON',
                          'In-Person',
                          'School Campus',
                          Icons.location_on_rounded,
                          _meetingMode == 'IN_PERSON',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildFieldLabel(
                    _meetingMode == 'ONLINE'
                        ? 'Video Meeting URL'
                        : 'Campus Room / Location',
                  ),
                  TextFormField(
                    controller: _linkController,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.deepForest,
                    ),
                    decoration: inputDecoration(
                      _meetingMode == 'ONLINE'
                          ? 'https://meet.google.com/abc-defg-hij'
                          : 'e.g. Auditorium / Conference Room 102',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Section 3: Timing
              buildSectionCard(
                title: 'Schedule & Time',
                icon: Icons.schedule_rounded,
                children: [
                  buildFieldLabel('Date *'),
                  GestureDetector(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 16,
                            color: AppColors.deepForest,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            dateFormat.format(_meetingDate),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  buildFieldLabel('Time Interval *'),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectTime(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 15,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Start Time',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    Text(
                                      _startTime.format(context),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectTime(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_filled_rounded,
                                  size: 15,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'End Time',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    Text(
                                      _endTime.format(context),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Section 4: Agenda / Notes
              buildSectionCard(
                title: 'Agenda & Outline',
                icon: Icons.notes_rounded,
                children: [
                  buildFieldLabel('Session Agenda / Notes (Optional)'),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.deepForest,
                    ),
                    decoration: inputDecoration(
                      'Outline topics to discuss, documents to bring, or meeting guidelines...',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Submit Button
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 16),
                label: Text(
                  _isSubmitting
                      ? 'Scheduling Session...'
                      : 'Schedule & Notify Participants',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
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
            children: [
              Icon(icon, size: 15, color: AppColors.deepForest),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.deepForest,
        ),
      ),
    );
  }

  Widget buildModeSelector(
    String mode,
    String title,
    String sub,
    IconData icon,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () => setState(() => _meetingMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.deepForest.withValues(alpha: 0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.deepForest : AppColors.border,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.deepForest : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.deepForest
                          : AppColors.deepForest,
                    ),
                  ),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: isSelected
                          ? AppColors.deepForest
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.deepForest, width: 1.2),
      ),
    );
  }
}
