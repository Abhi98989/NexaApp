import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/leave_model.dart';
import '../../provider/leave_provider.dart';

class ApplyLeaveScreen extends StatefulWidget {
  final String? userId;
  final LeaveModel? initialLeave;

  const ApplyLeaveScreen({super.key, this.userId, this.initialLeave});

  @override
  State<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends State<ApplyLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  String _selectedLeaveType = 'Sick Leave';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isUrgent = false;

  bool get _isEditing => widget.initialLeave != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final leave = widget.initialLeave!;
      _reasonController.text = leave.reason;
      _startDate = leave.startDate;
      _endDate = leave.endDate;
      _selectedLeaveType = leave.leaveType;
      _isUrgent = leave.isUrgent;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isStudent =
          context.read<AuthProvider>().userRole == UserRole.student;
      final provider = context.read<LeaveProvider>();
      provider.loadCategories(isStudent).then((_) {
        if (!_isEditing && provider.categories.isNotEmpty && mounted) {
          setState(() {
            _selectedLeaveType = provider.categories.first;
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  int get _calculatedDays {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays + 1;
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.tealDark,
              onPrimary: Colors.white,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = _startDate;
          }
        } else {
          _endDate = picked;
          if (_startDate != null && _endDate!.isBefore(_startDate!)) {
            _startDate = _endDate;
          }
        }
      });
    }
  }

  void _submitLeave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      AppSnackbar.showError(context, 'Please select both start and end dates.');
      return;
    }

    final isStudent = context.read<AuthProvider>().userRole == UserRole.student;

    final leaveData = LeaveModel(
      id: _isEditing ? widget.initialLeave!.id : '',
      reason: _reasonController.text.trim(),
      startDate: _startDate!,
      endDate: _endDate!,
      totalDays: _calculatedDays,
      status: _isEditing ? widget.initialLeave!.status : 'PENDING',
      leaveType: _selectedLeaveType,
      appliedOn: _isEditing ? widget.initialLeave!.appliedOn : DateTime.now(),
      isUrgent: _isUrgent,
      attachmentUrl: widget.initialLeave?.attachmentUrl,
    );

    final provider = context.read<LeaveProvider>();
    final success = _isEditing
        ? await provider.updateLeave(leaveData, isStudent)
        : await provider.applyLeave(leaveData, isStudent);

    if (success && mounted) {
      AppSnackbar.showSuccess(
        context,
        _isEditing
            ? 'Leave request updated successfully!'
            : (isStudent
                  ? 'Leave request submitted to your Class Teacher & Administration!'
                  : 'Leave application submitted to School Administration!'),
      );
      Navigator.pop(context, true);
    } else if (mounted) {
      final errorMsg = provider.errorMessage;
      AppSnackbar.showError(
        context,
        errorMsg ??
            (_isEditing
                ? 'Failed to update leave. Please ensure it is still pending.'
                : 'Failed to submit leave. Please try again.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().userRole;
    final isStudent = role == UserRole.student;
    final leaveProvider = context.watch<LeaveProvider>();
    final categories = leaveProvider.categories.isNotEmpty
        ? leaveProvider.categories
        : (isStudent
              ? [
                  'Sick Leave',
                  'Medical / Doctor Appointment',
                  'Family Event',
                  'Emergency Leave',
                  'Religious / Festival',
                  'Other',
                ]
              : [
                  'Sick Leave',
                  'Casual / Work Leave',
                  'Medical / Emergency',
                  'Maternity / Paternity',
                  'Festival / Religious',
                  'Other',
                ]);

    if (!categories.contains(_selectedLeaveType) &&
        categories.isNotEmpty &&
        !_isEditing) {
      _selectedLeaveType = categories.first;
    }

    final isSubmitting = leaveProvider.isSubmitting;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Leave Request' : 'Apply for Leave',
          style: const TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w900,
            fontSize: 19,
            letterSpacing: 0,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.deepForest,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Notice Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.tealDark.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _isEditing
                            ? Icons.edit_note_rounded
                            : Icons.info_outline_rounded,
                        color: AppColors.tealDark,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isEditing
                            ? 'Editing your pending leave application. Saved changes will update your request.'
                            : (isStudent
                                  ? 'Your leave request will be routed directly to your Class Teacher & Administration.'
                                  : 'Your staff leave request will be sent to Administration for review.'),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.deepForest.withValues(alpha: 0.85),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Category Selector
              const Text(
                'Leave Category',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: categories.contains(_selectedLeaveType)
                        ? _selectedLeaveType
                        : null,
                    hint: Text(_selectedLeaveType),
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.deepForest,
                    ),
                    items: categories.map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(
                          type,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedLeaveType = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Date Selection Cards with Dual AD & BS Dates
              const Text(
                'Leave Duration',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildDateCard(
                      title: 'Start Date',
                      date: _startDate,
                      onTap: () => _selectDate(context, true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateCard(
                      title: 'End Date',
                      date: _endDate,
                      onTap: () => _selectDate(context, false),
                    ),
                  ),
                ],
              ),

              if (_startDate != null && _endDate != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tealDark.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.tealDark.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Leave Duration:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForest,
                        ),
                      ),
                      Text(
                        '$_calculatedDays Day${_calculatedDays > 1 ? "s" : ""}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.tealDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),

              // Reason
              const Text(
                'Reason for Leave',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText:
                      'Please state the detailed reason for your leave...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: Colors.black38,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.tealDark,
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter reason for leave';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Urgent Switch
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.priority_high_rounded,
                            color: Colors.orange,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Mark as Urgent / Priority',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForest,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _isUrgent,
                      onChanged: (val) => setState(() => _isUrgent = val),
                      activeThumbColor: AppColors.tealDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit / Update Button
              ElevatedButton(
                onPressed: isSubmitting ? null : _submitLeave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _isEditing
                            ? 'Update Leave Request'
                            : 'Submit Leave Request',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateCard({
    required String title,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: date != null
                ? AppColors.tealDark.withValues(alpha: 0.4)
                : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.black.withValues(alpha: 0.45),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: AppColors.tealDark,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('dd MMM yyyy').format(date)
                        : 'Select Date',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: date != null
                          ? AppColors.deepForest
                          : Colors.black38,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (date != null) ...[
              const SizedBox(height: 3),
              Text(
                NepaliDateHelper.formatBs(
                  date,
                  includeYear: true,
                  appendBs: true,
                ),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.tealDark,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
