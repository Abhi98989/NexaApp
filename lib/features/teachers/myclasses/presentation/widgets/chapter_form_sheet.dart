import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/features/teachers/myclasses/model/lesson_plan_model.dart';

class ChapterFormData {
  final String title;
  final String? description;
  final String? startDate;
  final String? endDate;
  final int? allocatedPeriods;

  const ChapterFormData({
    required this.title,
    this.description,
    this.startDate,
    this.endDate,
    this.allocatedPeriods,
  });
}

class ChapterFormSheet extends StatefulWidget {
  final LessonPlanChapterModel? initialChapter;
  final List<LessonPlanChapterModel> existingChapters;

  const ChapterFormSheet({
    super.key,
    this.initialChapter,
    this.existingChapters = const [],
  });

  static Future<ChapterFormData?> show(
    BuildContext context, {
    LessonPlanChapterModel? chapter,
    List<LessonPlanChapterModel> existingChapters = const [],
  }) {
    return showModalBottomSheet<ChapterFormData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => ChapterFormSheet(
        initialChapter: chapter,
        existingChapters: existingChapters,
      ),
    );
  }

  @override
  State<ChapterFormSheet> createState() => _ChapterFormSheetState();
}

class _ChapterFormSheetState extends State<ChapterFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _periodsCtrl;

  DateTime? _startDate;
  DateTime? _endDate;
  String? _dateConflictError;

  bool get _isEdit => widget.initialChapter != null;

  /// Other chapters that already have confirmed dates
  List<LessonPlanChapterModel> get _scheduledOtherChapters {
    return widget.existingChapters.where((ch) {
      if (_isEdit && ch.id == widget.initialChapter!.id) return false;
      return ch.startDate != null && ch.startDate!.isNotEmpty;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    final ch = widget.initialChapter;
    _titleCtrl = TextEditingController(text: ch?.title ?? '');
    _descCtrl = TextEditingController(text: ch?.description ?? '');
    _periodsCtrl = TextEditingController(
      text: (ch?.allocatedPeriods ?? 4).toString(),
    );

    if (ch?.startDate != null && ch!.startDate!.isNotEmpty) {
      _startDate = DateTime.tryParse(ch.startDate!);
    }
    if (ch?.endDate != null && ch!.endDate!.isNotEmpty) {
      _endDate = DateTime.tryParse(ch.endDate!);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _periodsCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String _formatFriendlyDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDateRangeString(String? start, String? end) {
    if (start == null || start.isEmpty) return 'No dates';
    final s = DateTime.tryParse(start);
    final e = end != null && end.isNotEmpty ? DateTime.tryParse(end) : null;
    if (s == null) return start;
    if (e == null) return _formatFriendlyDate(s);
    return '${_formatFriendlyDate(s)} → ${_formatFriendlyDate(e)}';
  }

  Future<DateTime?> _pickDate(DateTime? initial) async {
    return showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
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

  /// STRICT OVERLAP CHECK: Returns an error message if the chosen range overlaps
  /// with any existing chapter, or null if valid.
  String? _validateDateRange(DateTime? start, DateTime? end) {
    if (start == null) return null;

    final curStart = DateTime(start.year, start.month, start.day);
    final curEnd = end != null
        ? DateTime(end.year, end.month, end.day)
        : curStart;

    if (curEnd.isBefore(curStart)) {
      return 'End date cannot be before start date';
    }

    for (final other in _scheduledOtherChapters) {
      final oStartRaw = DateTime.tryParse(other.startDate ?? '');
      if (oStartRaw == null) continue;

      final oStart = DateTime(oStartRaw.year, oStartRaw.month, oStartRaw.day);
      final oEndRaw = other.endDate != null && other.endDate!.isNotEmpty
          ? DateTime.tryParse(other.endDate!)
          : null;
      final oEnd = oEndRaw != null
          ? DateTime(oEndRaw.year, oEndRaw.month, oEndRaw.day)
          : oStart;

      final overlaps = !curEnd.isBefore(oStart) && !curStart.isAfter(oEnd);
      if (overlaps) {
        final otherRange = _formatDateRangeString(
          other.startDate,
          other.endDate,
        );
        return 'Date range overlaps with "${other.title}" ($otherRange). Each chapter must have distinct dates.';
      }
    }

    return null;
  }

  void _submit() {
    setState(() {
      _dateConflictError = _validateDateRange(_startDate, _endDate);
    });

    if (!_formKey.currentState!.validate()) return;
    if (_dateConflictError != null) return;

    final periods = int.tryParse(_periodsCtrl.text.trim());

    Navigator.pop(
      context,
      ChapterFormData(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isNotEmpty
            ? _descCtrl.text.trim()
            : null,
        startDate: _startDate != null ? _formatDate(_startDate!) : null,
        endDate: _endDate != null ? _formatDate(_endDate!) : null,
        allocatedPeriods: periods,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheduled = _scheduledOtherChapters;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isEdit ? 'Edit Chapter' : 'New Chapter',
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Chapter Title
                TextFormField(
                  controller: _titleCtrl,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Chapter Title *',
                    hintText: 'e.g. Chapter 1: Introduction to Mechanics',
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    hintStyle: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(
                        color: Color(0xFF005C4A),
                        width: 1.2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    isDense: true,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Chapter title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),

                // Description
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Key objectives or chapter summary...',
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    hintStyle: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(
                        color: Color(0xFF005C4A),
                        width: 1.2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(10),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),

                // Allocated Periods
                TextFormField(
                  controller: _periodsCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Allocated Periods',
                    hintText: 'e.g. 4',
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                    hintStyle: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF94A3B8),
                    ),
                    prefixIcon: const Icon(
                      Icons.schedule,
                      size: 16,
                      color: Color(0xFF64748B),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(
                        color: Color(0xFF005C4A),
                        width: 1.2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),

                // Allocated Dates of other chapters helper view
                if (scheduled.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 13,
                              color: Color(0xFFD97706),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Occupied Dates (No overlap allowed):',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: scheduled.map((sc) {
                            final range = _formatDateRangeString(
                              sc.startDate,
                              sc.endDate,
                            );
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Text(
                                '${sc.title}: $range',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // Date Selectors
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await _pickDate(_startDate);
                          if (!mounted) return;
                          if (picked != null) {
                            setState(() {
                              _startDate = picked;
                              _dateConflictError = _validateDateRange(
                                _startDate,
                                _endDate,
                              );
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _dateConflictError != null
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Color(0xFF005C4A),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Start Date',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    Text(
                                      _startDate != null
                                          ? _formatFriendlyDate(_startDate!)
                                          : 'Select date',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _startDate != null
                                            ? const Color(0xFF0F172A)
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_startDate != null)
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _startDate = null;
                                      _dateConflictError = _validateDateRange(
                                        _startDate,
                                        _endDate,
                                      );
                                    });
                                  },
                                  child: const Icon(
                                    Icons.clear,
                                    size: 14,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await _pickDate(
                            _endDate ?? _startDate,
                          );
                          if (!mounted) return;
                          if (picked != null) {
                            setState(() {
                              _endDate = picked;
                              _dateConflictError = _validateDateRange(
                                _startDate,
                                _endDate,
                              );
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _dateConflictError != null
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.event_outlined,
                                size: 14,
                                color: Color(0xFF005C4A),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'End Date',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    Text(
                                      _endDate != null
                                          ? _formatFriendlyDate(_endDate!)
                                          : 'Select date',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _endDate != null
                                            ? const Color(0xFF0F172A)
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_endDate != null)
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _endDate = null;
                                      _dateConflictError = _validateDateRange(
                                        _startDate,
                                        _endDate,
                                      );
                                    });
                                  },
                                  child: const Icon(
                                    Icons.clear,
                                    size: 14,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Conflict Error message
                if (_dateConflictError != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 15,
                          color: Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _dateConflictError!,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFFB91C1C),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Submit Button
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005C4A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    _isEdit ? 'Update Chapter' : 'Save Chapter',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
