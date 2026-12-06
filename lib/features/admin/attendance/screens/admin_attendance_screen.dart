import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../model/admin_attendance_model.dart';
import '../provider/admin_attendance_provider.dart';

class AdminAttendanceScreen extends StatefulWidget {
  final int initialTab;

  const AdminAttendanceScreen({super.key, this.initialTab = 0});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AdminAttendanceProvider>();
      provider.fetchTeacherAttendance();
      provider.fetchStudentAttendance();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AdminAttendanceProvider provider) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      await provider.setDate(picked);
    }
  }

  void _showMarkTeacherSheet(
    AdminAttendanceProvider provider,
    AdminTeacherAttendanceItem teacher,
  ) {
    String selectedStatus = teacher.status == 'NOT_CHECKED_IN'
        ? 'PRESENT'
        : teacher.status;
    final remarksController = TextEditingController(
      text: teacher.remarks ?? '',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mark Attendance — ${teacher.fullName}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${teacher.designation} • ${DateFormat('EEE, dd MMM yyyy').format(provider.selectedDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['PRESENT', 'LATE', 'ABSENT', 'LEAVE'].map((st) {
                    final active = selectedStatus == st;
                    final color = _statusColor(st);
                    return ChoiceChip(
                      label: Text(
                        _statusLabel(st),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? AppColors.white : color,
                        ),
                      ),
                      selected: active,
                      selectedColor: color,
                      backgroundColor: color.withValues(alpha: 0.08),
                      side: BorderSide(color: color.withValues(alpha: 0.35)),
                      onSelected: (_) =>
                          setSheetState(() => selectedStatus = st),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: remarksController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Optional remarks...',
                    hintStyle: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: AppColors.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final ok = await provider.markTeacherAttendance(
                        teacherMembershipId: teacher.teacherMembershipId,
                        status: selectedStatus,
                        remarks: remarksController.text,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Updated ${teacher.fullName} to ${_statusLabel(selectedStatus)}.'
                                  : 'Failed to update attendance.',
                            ),
                            backgroundColor: ok
                                ? AppColors.deepForest
                                : AppColors.adminAlertRed,
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'Save Attendance',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { remarksController.dispose(); }));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminAttendanceProvider>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.deepForest),
        title: const Text(
          'Attendance',
          style: TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Container(
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: AppColors.deepForest,
                  borderRadius: BorderRadius.circular(6),
                ),
                labelColor: AppColors.white,
                unselectedLabelColor: AppColors.deepForest,
                labelStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'Teacher Attendance'),
                  Tab(text: 'Student Attendance'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildDateBar(provider),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTeacherTab(provider),
                _buildStudentTab(provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateBar(AdminAttendanceProvider provider) {
    final now = DateTime.now();
    final isToday =
        provider.selectedDate.year == now.year &&
        provider.selectedDate.month == now.month &&
        provider.selectedDate.day == now.day;

    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.deepForest,
            ),
            onPressed: () => provider.setDate(
              provider.selectedDate.subtract(const Duration(days: 1)),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _pickDate(provider),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColors.tealDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('EEE, dd MMM yyyy')
                          .format(provider.selectedDate),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForest,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tealDark.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'TODAY',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.tealDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isToday ? AppColors.border : AppColors.deepForest,
            ),
            onPressed: isToday
                ? null
                : () => provider.setDate(
                    provider.selectedDate.add(const Duration(days: 1)),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherTab(AdminAttendanceProvider provider) {
    final s = provider.teacherSummary;
    final items = provider.filteredTeachers;

    return Column(
      children: [
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            children: [
              Row(
                children: [
                  _MiniStat('Present', s.presentCount, const Color(0xFF10B981)),
                  const SizedBox(width: 6),
                  _MiniStat('Late', s.lateCount, const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _MiniStat('Absent', s.absentCount, const Color(0xFFEF4444)),
                  const SizedBox(width: 6),
                  _MiniStat('Pending', s.pendingCheckInCount, AppColors.textMuted),
                ],
              ),
              const SizedBox(height: 10),
              _SearchBox(
                hint: 'Search teacher or department...',
                onChanged: provider.setTeacherSearch,
              ),
              const SizedBox(height: 8),
              _StatusFilterRow(
                selected: provider.teacherStatusFilter,
                options: const [
                  ('ALL', 'All'),
                  ('PRESENT', 'Present'),
                  ('LATE', 'Late'),
                  ('ABSENT', 'Absent'),
                  ('LEAVE', 'Leave'),
                  ('NOT_CHECKED_IN', 'Pending'),
                ],
                onSelected: provider.setTeacherStatusFilter,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: provider.loadingTeachers && items.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : provider.teacherError != null && items.isEmpty
              ? _ErrorState(
                  message: provider.teacherError!,
                  onRetry: provider.fetchTeacherAttendance,
                )
              : items.isEmpty
              ? _EmptyState(
                  message: 'No teacher attendance records for this filter.',
                  onRefresh: provider.fetchTeacherAttendance,
                )
              : RefreshIndicator(
                  color: AppColors.deepForest,
                  onRefresh: provider.fetchTeacherAttendance,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final t = items[idx];
                      final color = _statusColor(t.status);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            AppAvatar(
                              imageUrl: t.avatarUrl,
                              fallbackText: t.fullName,
                              radius: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${t.designation} • ${t.department}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  if (t.checkInTime != null ||
                                      t.remarks != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        if (t.checkInTime != null)
                                          'In: ${t.checkInTime}',
                                        if (t.checkOutTime != null)
                                          'Out: ${t.checkOutTime}',
                                        if (t.remarks != null) t.remarks!,
                                      ].join(' • '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.tealDark,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _StatusPill(
                                  label: _statusLabel(t.status),
                                  color: color,
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () =>
                                      _showMarkTeacherSheet(provider, t),
                                  child: const Text(
                                    'Mark / Edit',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.tealDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStudentTab(AdminAttendanceProvider provider) {
    final records = provider.filteredStudentRecords;

    return Column(
      children: [
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            children: [
              Row(
                children: [
                  _MiniStat(
                    'Present',
                    provider.studentCountByStatus('PRESENT'),
                    const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _MiniStat(
                    'Absent',
                    provider.studentCountByStatus('ABSENT'),
                    const Color(0xFFEF4444),
                  ),
                  const SizedBox(width: 6),
                  _MiniStat(
                    'Late',
                    provider.studentCountByStatus('LATE'),
                    const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 6),
                  _MiniStat(
                    'Leave',
                    provider.studentCountByStatus('LEAVE'),
                    const Color(0xFF3B82F6),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _SearchBox(
                      hint: 'Search student or roll...',
                      onChanged: provider.setStudentSearch,
                    ),
                  ),
                  if (provider.classes.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String?>(
                            isExpanded: true,
                            value: provider.selectedClassId,
                            hint: const Text(
                              'All Classes',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.deepForest,
                              fontWeight: FontWeight.w600,
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('All Classes'),
                              ),
                              ...provider.classes.map(
                                (c) => DropdownMenuItem<String?>(
                                  value: c.id,
                                  child: Text(
                                    c.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: provider.setSelectedClass,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              _StatusFilterRow(
                selected: provider.studentStatusFilter,
                options: const [
                  ('ALL', 'All'),
                  ('PRESENT', 'Present'),
                  ('ABSENT', 'Absent'),
                  ('LATE', 'Late'),
                  ('LEAVE', 'Leave'),
                ],
                onSelected: provider.setStudentStatusFilter,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: provider.loadingStudents && records.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : provider.studentError != null && records.isEmpty
              ? _ErrorState(
                  message: provider.studentError!,
                  onRetry: provider.fetchStudentAttendance,
                )
              : records.isEmpty
              ? _EmptyState(
                  message: 'No student attendance recorded for this date.',
                  onRefresh: provider.fetchStudentAttendance,
                )
              : RefreshIndicator(
                  color: AppColors.deepForest,
                  onRefresh: provider.fetchStudentAttendance,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: records.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final r = records[idx];
                      final color = _statusColor(r.status);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.studentName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      if (r.className != null)
                                        r.sectionName != null
                                            ? '${r.className} - ${r.sectionName}'
                                            : r.className!,
                                      if (r.rollNumber != null)
                                        'Roll ${r.rollNumber}',
                                      if (r.subjectName != null) r.subjectName!,
                                    ].join(' • '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  if (r.reason != null) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      r.reason!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusPill(
                              label: _statusLabel(r.status),
                              color: color,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  static Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return const Color(0xFF10B981);
      case 'LATE':
        return const Color(0xFFF59E0B);
      case 'ABSENT':
        return const Color(0xFFEF4444);
      case 'LEAVE':
        return const Color(0xFF3B82F6);
      default:
        return AppColors.textMuted;
    }
  }

  static String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return 'Present';
      case 'LATE':
        return 'Late';
      case 'ABSENT':
        return 'Absent';
      case 'LEAVE':
        return 'Leave';
      case 'NOT_CHECKED_IN':
        return 'Pending';
      default:
        return status;
    }
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MiniStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const _SearchBox({required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        onChanged: onChanged,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 18,
            color: AppColors.textMuted,
          ),
          isDense: true,
          filled: true,
          fillColor: AppColors.cream,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }
}

class _StatusFilterRow extends StatelessWidget {
  final String selected;
  final List<(String, String)> options;
  final ValueChanged<String> onSelected;

  const _StatusFilterRow({
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, idx) {
          final (key, label) = options[idx];
          final active = selected == key;
          return ChoiceChip(
            label: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.white : AppColors.deepForest,
              ),
            ),
            selected: active,
            selectedColor: AppColors.deepForest,
            backgroundColor: AppColors.white,
            side: BorderSide(
              color: active ? AppColors.deepForest : AppColors.border,
            ),
            visualDensity: VisualDensity.compact,
            onSelected: (_) => onSelected(key),
          );
        },
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForest,
                foregroundColor: AppColors.white,
              ),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRefresh;

  const _EmptyState({required this.message, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 100),
          const Icon(
            Icons.event_available_rounded,
            size: 44,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
