import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/utils/date_formatter.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import 'package:sikshya_nexa/features/profile/provider/profile_provider.dart';
import '../../model/attendance_record_model.dart';
import '../../model/teacher_checkin_model.dart';
import '../../provider/attendance_provider.dart';
import 'package:sikshya_nexa/core/database/app_database.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String _searchQuery = '';
  AttendanceStatus? _filterStatus;
  String _myAttendanceFilter = 'ALL';
  String _teacherAggregateTab = 'WEEKLY'; // 'WEEKLY', 'MONTHLY', 'YEARLY'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<ProfileProvider>().profile;
      final isCollege = profile?.institution?.isCollege ?? false;
      final attProv = context.read<AttendanceProvider>();
      final hasData =
          attProv.classAssignments.isNotEmpty ||
          attProv.subjectAssignments.isNotEmpty;
      if (!hasData) {
        attProv.fetchAssignments(isCollege: isCollege, silent: false);
      } else {
        attProv.fetchStudentsForSelectedAssignment(
          silent: attProv.students.isNotEmpty,
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDateDisplay(String isoDate) {
    try {
      final parsed = DateTime.tryParse(isoDate);
      if (parsed == null) return isoDate;
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
      final weekday = weekdays[parsed.weekday - 1];
      final month = months[parsed.month - 1];
      final adStr = '$weekday, $month ${parsed.day}, ${parsed.year}';
      final bsStr = NepaliDateHelper.formatBs(parsed);
      return bsStr.isNotEmpty ? '$adStr • $bsStr' : adStr;
    } catch (_) {
      return isoDate;
    }
  }

  Future<void> _pickDate(
    BuildContext context,
    AttendanceProvider provider,
  ) async {
    DateTime initial =
        DateTime.tryParse(provider.selectedDate) ?? DateTime.now();

    final now = DateTime.now();
    final initialDate = initial.isAfter(now) ? now : initial;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now.subtract(const Duration(days: 90)),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepForest,
              onPrimary: AppColors.white,
              onSurface: AppColors.deepForest,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      provider.setSelectedDate(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceProvider>();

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
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Attendance',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          if (provider.pendingOfflineCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: Tooltip(
                message:
                    'View or sync ${provider.pendingOfflineCount} offline attendance sessions',
                child: InkWell(
                  onTap: () => _showOfflineQueueModal(context, provider),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFF59E0B)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (provider.isSyncingQueue)
                          const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFB45309),
                            ),
                          )
                        else
                          const Icon(
                            Icons.cloud_upload_rounded,
                            size: 15,
                            color: Color(0xFFB45309),
                          ),
                        const SizedBox(width: 5),
                        Text(
                          '${provider.pendingOfflineCount} Pending',
                          style: const TextStyle(
                            color: Color(0xFFB45309),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 22,
            ),
            tooltip: 'Refresh',
            onPressed: () {
              if (provider.selectedType == 'MY_ATTENDANCE') {
                provider.fetchCheckInStatus();
              } else {
                provider.fetchStudentsForSelectedAssignment();
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child:
            (provider.loadingAssignments &&
                provider.classAssignments.isEmpty &&
                provider.subjectAssignments.isEmpty)
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.deepForest),
              )
            : Column(
                children: [
                  // Offline Status Banner
                  if (provider.isOfflineMode ||
                      provider.pendingOfflineCount > 0)
                    InkWell(
                      onTap: () => _showOfflineQueueModal(context, provider),
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: Row(
                          children: [
                            if (provider.isSyncingQueue)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFD97706),
                                ),
                              )
                            else
                              const Icon(
                                Icons.cloud_off_rounded,
                                size: 18,
                                color: Color(0xFFD97706),
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                provider.isSyncingQueue
                                    ? 'Auto-syncing ${provider.pendingOfflineCount} session${provider.pendingOfflineCount > 1 ? 's' : ''} in background...'
                                    : provider.isOfflineMode
                                    ? 'Offline Mode Active • Saved locally, will auto-sync when online'
                                    : '${provider.pendingOfflineCount} offline session${provider.pendingOfflineCount > 1 ? 's' : ''} saved locally (Tap to review/clear)',
                                style: const TextStyle(
                                  color: Color(0xFF92400E),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (provider.pendingOfflineCount > 0 &&
                                !provider.isSyncingQueue)
                              TextButton(
                                onPressed: () async {
                                  final count = await provider.syncOfflineQueue(
                                    force: true,
                                  );
                                  if (!context.mounted) return;
                                  if (count > 0) {
                                    AppSnackbar.showSuccess(
                                      context,
                                      '✅ Synced $count session(s) successfully!',
                                    );
                                  } else if (provider.pendingOfflineCount > 0) {
                                    AppSnackbar.showError(
                                      context,
                                      provider.lastSyncError != null
                                          ? 'Sync failed: ${provider.lastSyncError}'
                                          : 'Could not sync sessions. Tap banner to review or discard.',
                                    );
                                  } else {
                                    AppSnackbar.showSuccess(
                                      context,
                                      'All offline sessions synced!',
                                    );
                                  }
                                },
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: const Text(
                                  'Sync Now',
                                  style: TextStyle(
                                    color: Color(0xFFB45309),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                  // Mode Selector Tabs (Class, Subject, My Attendance)
                  _buildModeTabs(provider),

                  Expanded(
                    child: provider.selectedType == 'MY_ATTENDANCE'
                        ? _buildMyAttendanceView(provider)
                        : _buildStudentAttendanceView(provider),
                  ),
                ],
              ),
      ),
      bottomNavigationBar:
          provider.selectedType != 'MY_ATTENDANCE' &&
              provider.students.isNotEmpty
          ? _buildBottomActionBar(provider)
          : null,
    );
  }

  // --- Mode Selector (Student Attendance vs My Punch In) ---
  Widget _buildModeTabs(AttendanceProvider provider) {
    final isStudentTab = provider.selectedType != 'MY_ATTENDANCE';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            Expanded(
              child: _buildTabButton(
                title: 'Student Attendance',
                icon: Icons.groups_outlined,
                isSelected: isStudentTab,
                onTap: () {
                  if (provider.selectedType == 'MY_ATTENDANCE') {
                    if (provider.isCollege &&
                        provider.subjectAssignments.isNotEmpty) {
                      provider.setSelectedType('SUBJECT');
                    } else if (provider.classAssignments.isNotEmpty) {
                      provider.setSelectedType('DAILY');
                    } else if (provider.subjectAssignments.isNotEmpty) {
                      provider.setSelectedType('SUBJECT');
                    } else {
                      provider.setSelectedType('DAILY');
                    }
                  }
                },
              ),
            ),
            Expanded(
              child: _buildTabButton(
                title: 'My Punch In',
                icon: Icons.fingerprint_rounded,
                isSelected: provider.selectedType == 'MY_ATTENDANCE',
                onTap: () => provider.setSelectedType('MY_ATTENDANCE'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.white : AppColors.textMuted,
            ),
            const SizedBox(width: 5),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppColors.white : AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Student Attendance View (Class or Subject) ---
  Widget _buildStudentAttendanceView(AttendanceProvider provider) {
    final activeAssignments = provider.activeAssignments;

    if (activeAssignments.isEmpty) {
      if (provider.selectedType == 'DAILY' &&
          provider.subjectAssignments.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          provider.setSelectedType('SUBJECT');
        });
        return const Center(
          child: CircularProgressIndicator(color: AppColors.deepForest),
        );
      } else if (provider.selectedType == 'SUBJECT' &&
          provider.classAssignments.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          provider.setSelectedType('DAILY');
        });
        return const Center(
          child: CircularProgressIndicator(color: AppColors.deepForest),
        );
      }

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.assignment_late_outlined,
                  size: 40,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                provider.selectedType == 'DAILY'
                    ? 'No Class Teacher Assignments'
                    : 'No Subject Teacher Assignments',
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'You are currently not assigned to any class or subject with attendance permissions.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final filteredStudents = provider.students.where((s) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          s.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (s.rollNumber != null && s.rollNumber!.contains(_searchQuery));
      final matchesFilter = _filterStatus == null || s.status == _filterStatus;
      return matchesSearch && matchesFilter;
    }).toList();

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: provider.fetchStudents,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Selector & Date Card
            _buildFilterCard(provider),
            const SizedBox(height: 12),

            // 2. Attendance Summary KPI Chips
            if (provider.students.isNotEmpty) ...[
              _buildKpiMetrics(provider),
              const SizedBox(height: 12),

              // 3. Quick Bulk Actions
              _buildBulkActions(provider),
              const SizedBox(height: 12),

              // 4. Search Bar
              _buildSearchBar(),
              const SizedBox(height: 12),
            ],

            // 5. Student List or Loading/Error States
            if (provider.loadingStudents && provider.students.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                ),
              )
            else if (provider.errorMessage != null && provider.students.isEmpty)
              _buildErrorCard(provider.errorMessage!)
            else if (provider.students.isEmpty)
              _buildEmptyStudentsCard()
            else if (filteredStudents.isEmpty)
              _buildNoResultsCard()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredStudents.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final student = filteredStudents[index];
                  return _buildStudentAttendanceCard(student, provider);
                },
              ),
          ],
        ),
      ),
    );
  }

  // --- Filter Card (Class/Subject Dropdown & Date) ---
  Widget _buildFilterCard(AttendanceProvider provider) {
    final activeAssignments = provider.activeAssignments;
    final hasClassAssignments = provider.classAssignments.isNotEmpty;
    final hasSubjectAssignments = provider.subjectAssignments.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-mode selector if teacher has both assignments and it's not a college
          if (hasClassAssignments &&
              hasSubjectAssignments &&
              !provider.isCollege) ...[
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => provider.setSelectedType('DAILY'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: provider.selectedType == 'DAILY'
                            ? AppColors.deepForest
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: provider.selectedType == 'DAILY'
                              ? AppColors.deepForest
                              : AppColors.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Class Daily',
                        style: TextStyle(
                          color: provider.selectedType == 'DAILY'
                              ? Colors.white
                              : AppColors.deepForest,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => provider.setSelectedType('SUBJECT'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: provider.selectedType == 'SUBJECT'
                            ? AppColors.deepForest
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: provider.selectedType == 'SUBJECT'
                              ? AppColors.deepForest
                              : AppColors.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Subject Wise',
                        style: TextStyle(
                          color: provider.selectedType == 'SUBJECT'
                              ? Colors.white
                              : AppColors.deepForest,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],

          Row(
            children: [
              // Dropdown for Assignment
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Icon(
                        provider.selectedType == 'DAILY'
                            ? Icons.school_rounded
                            : Icons.auto_stories_rounded,
                        color: AppColors.deepForest,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value:
                              provider.selectedAssignmentId.isNotEmpty &&
                                  activeAssignments.any(
                                    (a) =>
                                        a.assignmentId ==
                                        provider.selectedAssignmentId,
                                  )
                              ? provider.selectedAssignmentId
                              : (activeAssignments.isNotEmpty
                                    ? activeAssignments.first.assignmentId
                                    : null),
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.deepForest,
                            size: 18,
                          ),
                          items: activeAssignments.map((a) {
                            return DropdownMenuItem<String>(
                              value: a.assignmentId,
                              child: Text(
                                a.displayName,
                                style: const TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              provider.setSelectedAssignmentId(val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Vertical Divider
              Container(
                height: 30,
                width: 1,
                color: AppColors.border,
                margin: const EdgeInsets.symmetric(horizontal: 10),
              ),

              // Date Selector
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => _pickDate(context, provider),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.tealDark,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Date',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _formatDateDisplay(provider.selectedDate),
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Lock Banner
          if (provider.isReadOnly) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 15,
                    color: Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.isReadOnlyBySubject
                          ? 'Read-Only Mode: Class teachers handle daily attendance for School-level classes. You are viewing the attendance.'
                          : 'Read-Only Mode: Attendance older than 7 days is locked from editing.',
                      style: const TextStyle(
                        color: Color(0xFF991B1B),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- Attendance Summary KPI Metric Chips ---
  Widget _buildKpiMetrics(AttendanceProvider provider) {
    return Row(
      children: [
        _buildMetricChip(
          title: 'Total',
          count: provider.totalCount,
          color: AppColors.deepForest,
          bg: const Color(0xFFE5E7EB),
          isSelected: _filterStatus == null,
          onTap: () => setState(() => _filterStatus = null),
        ),
        const SizedBox(width: 6),
        _buildMetricChip(
          title: 'Present',
          count: provider.presentCount,
          color: AppColors.successGreen,
          bg: const Color(0xFFD1FAE5),
          isSelected: _filterStatus == AttendanceStatus.present,
          onTap: () => setState(
            () => _filterStatus = _filterStatus == AttendanceStatus.present
                ? null
                : AttendanceStatus.present,
          ),
        ),
        const SizedBox(width: 6),
        _buildMetricChip(
          title: 'Absent',
          count: provider.absentCount,
          color: Colors.red,
          bg: const Color(0xFFFEE2E2),
          isSelected: _filterStatus == AttendanceStatus.absent,
          onTap: () => setState(
            () => _filterStatus = _filterStatus == AttendanceStatus.absent
                ? null
                : AttendanceStatus.absent,
          ),
        ),
        const SizedBox(width: 6),
        _buildMetricChip(
          title: 'Late',
          count: provider.lateCount,
          color: Colors.orange.shade800,
          bg: const Color(0xFFFEF3C7),
          isSelected: _filterStatus == AttendanceStatus.late,
          onTap: () => setState(
            () => _filterStatus = _filterStatus == AttendanceStatus.late
                ? null
                : AttendanceStatus.late,
          ),
        ),
        const SizedBox(width: 6),
        _buildMetricChip(
          title: 'Leave',
          count: provider.leaveCount,
          color: Colors.purple.shade700,
          bg: const Color(0xFFF3E8FF),
          isSelected: _filterStatus == AttendanceStatus.leave,
          onTap: () => setState(
            () => _filterStatus = _filterStatus == AttendanceStatus.leave
                ? null
                : AttendanceStatus.leave,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricChip({
    required String title,
    required int count,
    required Color color,
    required Color bg,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: isSelected ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: color.withValues(alpha: 0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Bulk Action Bar ---
  Widget _buildBulkActions(AttendanceProvider provider) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: provider.isReadOnly
                ? null
                : () => provider.markAll(AttendanceStatus.present),
            icon: const Icon(Icons.done_all_rounded, size: 16),
            label: const Text('Mark All Present'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successGreen,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: provider.isReadOnly
              ? null
              : () => provider.markAll(AttendanceStatus.absent),
          icon: const Icon(Icons.close_rounded, size: 15, color: Colors.red),
          label: const Text('All Absent', style: TextStyle(color: Colors.red)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFFCA5A5)),
            backgroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          tooltip: 'Clear Selection',
          onPressed: provider.isReadOnly
              ? null
              : () => provider.markAll(AttendanceStatus.unmarked),
          icon: const Icon(
            Icons.rotate_left_rounded,
            size: 18,
            color: AppColors.textMuted,
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  // --- Search Bar ---
  Widget _buildSearchBar() {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(color: AppColors.deepForest, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Search by student name or roll no...',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              child: const Icon(
                Icons.clear_rounded,
                color: AppColors.textMuted,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }

  // --- Student Attendance Card ---
  Widget _buildStudentAttendanceCard(
    AttendanceRecordModel student,
    AttendanceProvider provider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: student.status == AttendanceStatus.unmarked
              ? AppColors.border
              : (student.status == AttendanceStatus.present
                    ? AppColors.successGreen.withValues(alpha: 0.4)
                    : student.status == AttendanceStatus.absent
                    ? Colors.red.withValues(alpha: 0.4)
                    : student.status == AttendanceStatus.late
                    ? Colors.orange.withValues(alpha: 0.4)
                    : Colors.purple.withValues(alpha: 0.4)),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                child:
                    student.avatarUrl != null && student.avatarUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: student.avatarUrl!,
                        fit: BoxFit.cover,
                        width: 40,
                        height: 40,
                        placeholder: (context, url) => Text(
                          student.initials,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        errorWidget: (context, url, error) => Text(
                          student.initials,
                          style: const TextStyle(
                            color: AppColors.deepForest,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      )
                    : Text(
                        student.initials,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
              const SizedBox(width: 10),

              // Name & Roll
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.fullName,
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            student.rollNumber != null &&
                                    student.rollNumber!.isNotEmpty
                                ? 'Roll: ${student.rollNumber}'
                                : 'No Roll',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (student.leaveInfo != null) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFD8B4FE),
                              ),
                            ),
                            child: Text(
                              'Leave: ${student.leaveInfo!.leaveType}',
                              style: const TextStyle(
                                color: Color(0xFF7E22CE),
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Status Selector Pills (P, A, L, Lv)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusPill(
                    label: 'P',
                    tooltip: 'Present',
                    color: AppColors.successGreen,
                    bg: const Color(0xFFD1FAE5),
                    isActive: student.status == AttendanceStatus.present,
                    isDisabled: provider.isReadOnly,
                    onTap: () => provider.updateStudentStatus(
                      student.studentId,
                      AttendanceStatus.present,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildStatusPill(
                    label: 'A',
                    tooltip: 'Absent',
                    color: Colors.red,
                    bg: const Color(0xFFFEE2E2),
                    isActive: student.status == AttendanceStatus.absent,
                    isDisabled: provider.isReadOnly,
                    onTap: () => provider.updateStudentStatus(
                      student.studentId,
                      AttendanceStatus.absent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildStatusPill(
                    label: 'L',
                    tooltip: 'Late',
                    color: Colors.orange.shade800,
                    bg: const Color(0xFFFEF3C7),
                    isActive: student.status == AttendanceStatus.late,
                    isDisabled: provider.isReadOnly,
                    onTap: () => provider.updateStudentStatus(
                      student.studentId,
                      AttendanceStatus.late,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildStatusPill(
                    label: 'Lv',
                    tooltip: 'Leave',
                    color: Colors.purple.shade700,
                    bg: const Color(0xFFF3E8FF),
                    isActive: student.status == AttendanceStatus.leave,
                    isDisabled: provider.isReadOnly,
                    onTap: () => provider.updateStudentStatus(
                      student.studentId,
                      AttendanceStatus.leave,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Optional reason input for absentees / leaves
          if (student.status == AttendanceStatus.absent ||
              student.status == AttendanceStatus.leave ||
              (student.reason != null && student.reason!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                enabled: !provider.isReadOnly,
                controller: TextEditingController(text: student.reason)
                  ..selection = TextSelection.collapsed(
                    offset: student.reason?.length ?? 0,
                  ),
                onChanged: (val) =>
                    provider.updateStudentReason(student.studentId, val),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.deepForest,
                ),
                decoration: InputDecoration(
                  hintText: student.status == AttendanceStatus.leave
                      ? 'Leave Reason / Note...'
                      : 'Reason / Remark (optional)...',
                  hintStyle: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusPill({
    required String label,
    required String tooltip,
    required Color color,
    required Color bg,
    required bool isActive,
    bool isDisabled = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Tooltip(
        message: isDisabled ? '$tooltip (Locked)' : tooltip,
        child: Opacity(
          opacity: isDisabled ? 0.6 : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isActive ? color : AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? color : color.withValues(alpha: 0.3),
                width: isActive ? 1.5 : 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.white : color,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Bottom Sticky Action Bar ---
  Widget _buildBottomActionBar(AttendanceProvider provider) {
    final unmarked = provider.unmarkedCount;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Marked ${provider.totalCount - unmarked} of ${provider.totalCount}',
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (provider.isReadOnly)
                    const Text(
                      'Locked • View Only (>7 days old)',
                      style: TextStyle(
                        color: Color(0xFFDC2626),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else if (unmarked > 0)
                    Text(
                      '$unmarked student${unmarked > 1 ? 's' : ''} unmarked',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    const Text(
                      'All marked • Ready to save',
                      style: TextStyle(
                        color: AppColors.successGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: (provider.saving || provider.isReadOnly)
                  ? null
                  : () async {
                      final success = await provider.saveAttendance();
                      if (!mounted) return;
                      if (success) {
                        if (provider.lastSaveResult == 'OFFLINE_SAVED') {
                          AppSnackbar.showWarning(
                            context,
                            '💾 Saved to offline queue (${provider.pendingOfflineCount} pending). Will auto-sync when online.',
                            duration: const Duration(seconds: 4),
                          );
                        } else {
                          AppSnackbar.showSuccess(
                            context,
                            '✅ Attendance recorded successfully!',
                          );
                        }
                      } else if (provider.errorMessage != null) {
                        AppSnackbar.showError(context, provider.errorMessage!);
                      }
                    },
              icon: provider.isReadOnly
                  ? const Icon(Icons.lock_rounded, size: 16)
                  : (provider.saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_rounded, size: 18)),
              label: Text(
                provider.isReadOnly
                    ? 'Locked'
                    : (provider.saving ? 'Saving...' : 'Save Attendance'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: provider.isReadOnly
                    ? const Color(0xFF9CA3AF)
                    : AppColors.deepForest,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Teacher My Attendance / Check-In View ---
  Widget _buildMyAttendanceView(AttendanceProvider provider) {
    if (provider.loadingCheckIn && provider.checkInData == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.deepForest,
          strokeWidth: 2.5,
        ),
      );
    }

    final data = provider.checkInData;
    final today = data?.todayRecord;
    final summary = data?.summary ?? const TeacherAttendanceSummaryModel();
    final history = data?.history ?? [];

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: provider.fetchCheckInStatus,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Modern Today's Punch Card
            _buildTodayPunchCard(today, provider),
            const SizedBox(height: 16),

            // 2. Monthly Overview & 4-Pill KPI Summary Stats
            _buildMyAttendanceSummaryCards(summary),
            const SizedBox(height: 18),

            // Aggregate Breakdown Section (Weekly, Monthly, Yearly)
            _buildTeacherAggregateSection(summary),
            const SizedBox(height: 22),

            // 3. 30 Days History Timeline Header & Filter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Recent Logs',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${history.length} records',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildMyAttendanceFilterTabs(),
            const SizedBox(height: 12),

            // 4. Filtered History List
            _buildMyAttendanceHistoryList(history),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayPunchCard(
    TeacherCheckInRecordModel? today,
    AttendanceProvider provider,
  ) {
    final hasCheckedIn = today?.hasCheckedIn == true;
    final hasCheckedOut = today?.hasCheckedOut == true;

    final isCompleted = hasCheckedOut;
    final isInProgress = hasCheckedIn && !hasCheckedOut;

    final statusColor = isCompleted
        ? const Color(0xFF0284C7)
        : isInProgress
        ? const Color(0xFF0F766E)
        : const Color(0xFFDC2626);

    final statusText = isCompleted
        ? 'COMPLETED'
        : isInProgress
        ? 'CHECKED IN'
        : 'NOT CHECKED IN';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Today's Attendance",
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDateDisplay(provider.selectedDate),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Clean Two-Column Timestamps with Hairline Separator
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CHECK IN',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      today?.checkInFormatted ?? '— : —',
                      style: TextStyle(
                        color: hasCheckedIn
                            ? AppColors.deepForest
                            : AppColors.textMuted,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 32, color: AppColors.border),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CHECK OUT',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        today?.checkOutFormatted ?? '— : —',
                        style: TextStyle(
                          color: hasCheckedOut
                              ? AppColors.deepForest
                              : AppColors.textMuted,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Punch Action Button
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: provider.saving || isCompleted
                  ? null
                  : (!hasCheckedIn
                        ? () async {
                            try {
                              final msg = await provider.submitCheckIn();
                              if (!mounted) return;
                              AppSnackbar.showSuccess(context, msg);
                            } catch (e) {
                              if (!mounted) return;
                              AppSnackbar.showError(context, e.toString());
                            }
                          }
                        : () async {
                            try {
                              final msg = await provider.submitCheckOut();
                              if (!mounted) return;
                              AppSnackbar.showSuccess(context, msg);
                            } catch (e) {
                              if (!mounted) return;
                              AppSnackbar.showError(context, e.toString());
                            }
                          }),
              icon: provider.saving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Icon(
                      !hasCheckedIn
                          ? Icons.login_rounded
                          : (!hasCheckedOut
                                ? Icons.logout_rounded
                                : Icons.check_circle_outline_rounded),
                      size: 16,
                    ),
              label: Text(
                provider.saving
                    ? 'Processing...'
                    : (!hasCheckedIn
                          ? 'Punch In'
                          : (!hasCheckedOut
                                ? 'Punch Out'
                                : 'Shift Completed Today')),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: !hasCheckedIn
                    ? AppColors.deepForest
                    : (!hasCheckedOut
                          ? const Color(0xFFD97706)
                          : const Color(0xFF9CA3AF)),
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
    );
  }

  Widget _buildMyAttendanceSummaryCards(TeacherAttendanceSummaryModel summary) {
    final rate = summary.attendancePercentage;
    final isGood = rate >= 75.0;
    final isExcellent = rate >= 90.0;

    final primaryColor = isExcellent
        ? const Color(0xFF0F766E)
        : isGood
        ? const Color(0xFF0284C7)
        : const Color(0xFFDC2626);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Overview',
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${summary.totalDays} working days tracked',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              Text(
                '${rate.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (rate / 100.0).clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildTeacherKpiPill(
                label: 'Present',
                count: summary.presentCount,
                color: const Color(0xFF0F766E),
              ),
              _buildTeacherKpiPill(
                label: 'Absent',
                count: summary.absentCount,
                color: const Color(0xFFDC2626),
              ),
              _buildTeacherKpiPill(
                label: 'Late',
                count: summary.lateCount,
                color: const Color(0xFFD97706),
              ),
              _buildTeacherKpiPill(
                label: 'Leave',
                count: summary.leaveCount,
                color: const Color(0xFF7E22CE),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherKpiPill({
    required String label,
    required int count,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              color: AppColors.deepForest,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // --- Teacher Weekly, Monthly, Yearly Aggregates Section ---
  Widget _buildTeacherAggregateSection(TeacherAttendanceSummaryModel summary) {
    List<TeacherAttendanceAggregateItemModel> activeList;
    if (_teacherAggregateTab == 'MONTHLY') {
      activeList = summary.monthlyAggregates;
    } else if (_teacherAggregateTab == 'YEARLY') {
      activeList = summary.yearlyAggregates;
    } else {
      activeList = summary.weeklyAggregates;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'AGGREGATE BREAKDOWN',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTeacherAggregateTabPill('Weekly', 'WEEKLY'),
                  _buildTeacherAggregateTabPill('Monthly', 'MONTHLY'),
                  _buildTeacherAggregateTabPill('Yearly', 'YEARLY'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (activeList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                'No ${_teacherAggregateTab.toLowerCase()} aggregate records found',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activeList.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = activeList[index];
              final pct = item.attendancePercentage;
              final isGood = pct >= 75.0;
              final statusColor = isGood
                  ? AppColors.deepForest
                  : const Color(0xFFDC2626);

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.label,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${pct.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (pct / 100).clamp(0.0, 1.0),
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildTeacherMiniCounter(
                          'Total',
                          '${item.totalDays}',
                          const Color(0xFF64748B),
                        ),
                        _buildTeacherMiniCounter(
                          'Present',
                          '${item.presentCount}',
                          const Color(0xFF16A34A),
                        ),
                        _buildTeacherMiniCounter(
                          'Late',
                          '${item.lateCount}',
                          const Color(0xFFD97706),
                        ),
                        _buildTeacherMiniCounter(
                          'Absent',
                          '${item.absentCount}',
                          const Color(0xFFDC2626),
                        ),
                        _buildTeacherMiniCounter(
                          'Leave',
                          '${item.leaveCount}',
                          const Color(0xFF2563EB),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildTeacherAggregateTabPill(String title, String tabKey) {
    final isSelected = _teacherAggregateTab == tabKey;
    return GestureDetector(
      onTap: () {
        setState(() {
          _teacherAggregateTab = tabKey;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textMuted,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherMiniCounter(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // --- Filter Tabs for Teacher History ---
  Widget _buildMyAttendanceFilterTabs() {
    final filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'PRESENT', 'label': 'Present'},
      {'key': 'LATE', 'label': 'Late'},
      {'key': 'ABSENT', 'label': 'Absent'},
      {'key': 'LEAVE', 'label': 'Leave'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = _myAttendanceFilter == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(
                f['label']!,
                style: TextStyle(
                  color: isSelected ? AppColors.white : AppColors.deepForest,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.deepForest,
              backgroundColor: AppColors.white,
              elevation: 0,
              pressElevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: isSelected ? AppColors.deepForest : AppColors.border,
                ),
              ),
              showCheckmark: false,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _myAttendanceFilter = f['key']!;
                  });
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMyAttendanceHistoryList(
    List<TeacherAttendanceHistoryItemModel> history,
  ) {
    final filtered = _myAttendanceFilter == 'ALL'
        ? history
        : history
              .where((h) => h.status.toUpperCase() == _myAttendanceFilter)
              .toList();

    if (filtered.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                color: AppColors.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'No attendance records found',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'There are no logs matching the selected filter.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      );
    }

    // Group by Month-Year
    final Map<String, List<TeacherAttendanceHistoryItemModel>> grouped = {};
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

    for (final item in filtered) {
      final parsed = DateTime.tryParse(item.date);
      String key = 'Unknown Month';
      if (parsed != null) {
        key = '${months[parsed.month - 1]} ${parsed.year}';
      }
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                entry.key,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entry.value.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _buildHistoryItemCard(entry.value[index]);
              },
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildHistoryItemCard(TeacherAttendanceHistoryItemModel item) {
    final status = item.status.toUpperCase();
    final isPresent = status == 'PRESENT';
    final isLate = status == 'LATE';
    final isAbsent = status == 'ABSENT';

    final Color statusColor = isPresent
        ? const Color(0xFF0F766E)
        : isLate
        ? const Color(0xFFD97706)
        : isAbsent
        ? const Color(0xFFDC2626)
        : const Color(0xFF7E22CE);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.dualDateFormatted,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'In: ${item.checkInTime ?? '—'}  •  Out: ${item.checkOutTime ?? '—'}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: statusColor),
            ),
            child: Text(
              item.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Empty / Error State Cards ---
  Widget _buildErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStudentsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: const Column(
        children: [
          Icon(
            Icons.people_outline_rounded,
            color: AppColors.textMuted,
            size: 36,
          ),
          SizedBox(height: 8),
          Text(
            'No students enrolled in this class/section.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: const Text(
        'No students match the current search or filter.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
      ),
    );
  }

  Future<void> _showOfflineQueueModal(
    BuildContext context,
    AttendanceProvider provider,
  ) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.cloud_sync_rounded,
                        color: Color(0xFFB45309),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Offline Attendance Sessions',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.deepForest,
                            ),
                          ),
                          Text(
                            '${provider.pendingOfflineCount} session(s) pending sync to server',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (provider.pendingOfflineCount > 0)
                      TextButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (dCtx) => AlertDialog(
                              title: const Text('Discard Offline Sessions?'),
                              content: const Text(
                                'This will delete all offline attendance sessions saved on this device. This cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dCtx, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dCtx, true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  child: const Text('Discard All'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await provider.clearPendingOfflineQueue();
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted) {
                              AppSnackbar.showSuccess(
                                context,
                                'Offline attendance queue cleared.',
                              );
                            }
                          }
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text(
                          'Discard All',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(height: 24),
                Flexible(
                  child: FutureBuilder<List<OfflineAttendanceQueueData>>(
                    future: provider.getPendingQueueSubmissions(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      final items = snapshot.data!;
                      if (items.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(
                            child: Text(
                              'No offline attendance records found.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final isFailed =
                              item.syncStatus == 'FAILED' ||
                              item.syncStatus == 'REJECTED';
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isFailed
                                  ? const Color(0xFFFEF2F2)
                                  : const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isFailed
                                    ? const Color(0xFFFCA5A5)
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Date: ${item.date} • ${item.type}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: AppColors.deepForest,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isFailed
                                            ? Colors.red.shade100
                                            : const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.syncStatus,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: isFailed
                                              ? Colors.red.shade800
                                              : const Color(0xFFB45309),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () async {
                                        await provider.discardSubmission(
                                          item.id,
                                        );
                                        setModalState(() {});
                                        if (provider.pendingOfflineCount == 0 &&
                                            ctx.mounted) {
                                          Navigator.pop(ctx);
                                        }
                                      },
                                      child: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                if (item.lastError != null &&
                                    item.lastError!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Reason: ${item.lastError}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.red,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: provider.isSyncingQueue
                        ? null
                        : () async {
                            final count = await provider.syncOfflineQueue(
                              force: true,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (!context.mounted) return;
                            if (count > 0) {
                              AppSnackbar.showSuccess(
                                context,
                                '✅ Synced $count session(s) successfully!',
                              );
                            } else if (provider.pendingOfflineCount > 0) {
                              AppSnackbar.showError(
                                context,
                                provider.lastSyncError != null
                                    ? 'Sync failed: ${provider.lastSyncError}'
                                    : 'Could not sync sessions. You can discard or retry.',
                              );
                            } else {
                              AppSnackbar.showSuccess(
                                context,
                                'All offline sessions synced!',
                              );
                            }
                          },
                    icon: provider.isSyncingQueue
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload_rounded, size: 18),
                    label: Text(
                      provider.isSyncingQueue ? 'Syncing...' : 'Sync Now',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
