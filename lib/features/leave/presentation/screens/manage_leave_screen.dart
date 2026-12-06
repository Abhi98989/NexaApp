import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/leave_model.dart';
import '../../provider/leave_provider.dart';

class ManageLeaveScreen extends StatefulWidget {
  final bool isEmbedded;

  const ManageLeaveScreen({super.key, this.isEmbedded = false});

  @override
  State<ManageLeaveScreen> createState() => _ManageLeaveScreenState();
}

class _ManageLeaveScreenState extends State<ManageLeaveScreen>
    with AutomaticKeepAliveClientMixin {
  String _filter = 'ALL'; // ALL, PENDING, APPROVED, REJECTED
  String _applicantType = 'all'; // all, staff, student (Admin / Leadership)
  String _searchQuery = '';

  bool _isAdminRole(BuildContext context, {bool listen = false}) {
    final auth = Provider.of<AuthProvider>(context, listen: listen);
    return auth.hasPermission(AppPermissions.leaveReviewAll);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LeaveProvider>();
      if (_isAdminRole(context)) {
        provider.loadAdminLeaves(type: _applicantType);
      } else if (provider.classStudentLeaves.isEmpty) {
        provider.loadClassStudentLeaves();
      }
    });
  }

  void _showReviewDialog(
    BuildContext context,
    LeaveModel leave,
    String action,
  ) {
    final remarksController = TextEditingController();
    final isApprove = action == 'APPROVED';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        actionsPadding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    (isApprove
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444))
                        .withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isApprove ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: isApprove
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isApprove ? 'Approve Leave' : 'Reject Leave',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.deepForest,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cream.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        leave.applicantName ?? "Student",
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: AppColors.deepForest,
                        ),
                      ),
                      if (leave.className != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            leave.className!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${leave.totalDays} Day(s) • ${leave.leaveType}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"${leave.reason}"',
                    style: const TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Remarks / Instructions (Optional)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.deepForest,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: remarksController,
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Add note for student/parent...',
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withValues(alpha: 0.35),
                ),
                filled: true,
                fillColor: AppColors.cream.withValues(alpha: 0.4),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.deepForest,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isApprove
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final isAdmin = _isAdminRole(context);
              final remarks = remarksController.text.trim().isNotEmpty
                  ? remarksController.text.trim()
                  : null;
              final leaveProvider = context.read<LeaveProvider>();
              final success = isAdmin
                  ? await leaveProvider.reviewAdminLeave(
                      leaveId: leave.id,
                      status: action,
                      remarks: remarks,
                      currentType: _applicantType,
                    )
                  : await leaveProvider.reviewStudentLeave(
                      leaveId: leave.id,
                      status: action,
                      remarks: remarks,
                    );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Leave request ${action.toLowerCase()} successfully.'
                          : 'Failed to update leave request.',
                    ),
                    backgroundColor: success
                        ? (isApprove
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444))
                        : Colors.redAccent,
                  ),
                );
              }
            },
            child: Text(
              isApprove ? 'Confirm Approve' : 'Confirm Reject',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        ],
      ),
    ).whenComplete(() => Future.delayed(const Duration(milliseconds: 300), () { remarksController.dispose(); }));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = context.watch<LeaveProvider>();
    final isAdmin = _isAdminRole(context, listen: true);
    final activeLeaves = isAdmin
        ? provider.adminLeaves
        : provider.classStudentLeaves;
    final isLoading = isAdmin
        ? provider.isLoadingAdminLeaves
        : provider.isLoadingClassStudents;
    final pendingCount = activeLeaves
        .where((l) => l.status == 'PENDING')
        .length;

    final content = Column(
      children: [
        // Filter & Search Bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          color: AppColors.cream,
          child: Column(
            children: [
              // Search Input
              Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: isAdmin
                        ? 'Search teacher, student, class, or reason...'
                        : 'Search student name, roll, or class...',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withValues(alpha: 0.35),
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.deepForest,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                ),
              ),
              if (isAdmin) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildApplicantTypeChip(
                      'all',
                      'All',
                      provider,
                    ),
                    const SizedBox(width: 8),
                    _buildApplicantTypeChip(
                      'staff',
                      'Teachers (${provider.adminStats['staffPending'] ?? 0})',
                      provider,
                    ),
                    const SizedBox(width: 8),
                    _buildApplicantTypeChip(
                      'student',
                      'Students (${provider.adminStats['studentPending'] ?? 0})',
                      provider,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('ALL', 'All'),
                    const SizedBox(width: 8),
                    _buildFilterChip('PENDING', 'Pending ($pendingCount)'),
                    const SizedBox(width: 8),
                    _buildFilterChip('APPROVED', 'Approved'),
                    const SizedBox(width: 8),
                    _buildFilterChip('REJECTED', 'Rejected'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // List View
        Expanded(
          child: isLoading && activeLeaves.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : _buildLeavesList(provider, isAdmin: isAdmin),
        ),
      ],
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(
          isAdmin ? 'Leave Management' : 'Class Leave Requests',
          style: const TextStyle(
            color: AppColors.deepForest,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        backgroundColor: AppColors.cream,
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
      body: content,
    );
  }

  Widget _buildApplicantTypeChip(
    String typeKey,
    String label,
    LeaveProvider provider,
  ) {
    final isSelected = _applicantType == typeKey;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (_applicantType == typeKey) return;
          setState(() => _applicantType = typeKey);
          provider.loadAdminLeaves(type: typeKey);
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.tealDark : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.tealDark : AppColors.border,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.deepForest,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String filterKey, String label) {
    final isSelected = _filter == filterKey;
    return InkWell(
      onTap: () => setState(() => _filter = filterKey),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.deepForest
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.deepForest,
          ),
        ),
      ),
    );
  }

  Widget _buildLeavesList(LeaveProvider provider, {required bool isAdmin}) {
    final sourceLeaves = isAdmin
        ? provider.adminLeaves
        : provider.classStudentLeaves;

    if (!isAdmin && !provider.isClassTeacher && sourceLeaves.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.deepForest.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.supervised_user_circle_rounded,
                  size: 48,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Assigned Class Found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You are currently not designated as a Class Teacher for any section.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withValues(alpha: 0.5),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final filteredList = sourceLeaves.where((leave) {
      if (_filter != 'ALL' && leave.status != _filter) return false;
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName =
            leave.applicantName?.toLowerCase().contains(query) ?? false;
        final matchClass =
            leave.className?.toLowerCase().contains(query) ?? false;
        final matchDept =
            leave.department?.toLowerCase().contains(query) ?? false;
        final matchReason = leave.reason.toLowerCase().contains(query);
        final matchType = leave.leaveType.toLowerCase().contains(query);
        return matchName || matchClass || matchDept || matchReason || matchType;
      }
      return true;
    }).toList();

    if (filteredList.isEmpty) {
      return RefreshIndicator(
        color: AppColors.deepForest,
        onRefresh: () => isAdmin
            ? provider.loadAdminLeaves(type: _applicantType)
            : provider.loadClassStudentLeaves(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 100),
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.04),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment_turned_in_rounded,
                  size: 40,
                  color: Colors.black.withValues(alpha: 0.3),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'No Requests in this Filter',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForest,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                isAdmin
                    ? 'All leave requests have been reviewed.'
                    : 'All student leave requests have been reviewed.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () => isAdmin
          ? provider.loadAdminLeaves(type: _applicantType)
          : provider.loadClassStudentLeaves(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        itemCount: filteredList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final leave = filteredList[index];
          return _buildStudentLeaveCard(context, leave);
        },
      ),
    );
  }

  Widget _buildStudentLeaveCard(BuildContext context, LeaveModel leave) {
    Color statusColor;
    IconData statusIcon;

    switch (leave.status) {
      case 'APPROVED':
        statusColor = const Color(0xFF10B981);
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'REJECTED':
        statusColor = const Color(0xFFEF4444);
        statusIcon = Icons.cancel_rounded;
        break;
      case 'CANCELLED':
        statusColor = Colors.grey;
        statusIcon = Icons.remove_circle_outline_rounded;
        break;
      default:
        statusColor = const Color(0xFFF59E0B);
        statusIcon = Icons.schedule_rounded;
    }

    final isPending = leave.status == 'PENDING';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: leave.isUrgent
              ? Colors.amber.shade300
              : Colors.black.withValues(alpha: 0.06),
          width: leave.isUrgent ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Header Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar initials
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.deepForest.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      leave.applicantName?.isNotEmpty == true
                          ? leave.applicantName!.substring(0, 1).toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Name & Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              leave.applicantName ?? 'Student',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.deepForest,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (leave.isUrgent) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'URGENT',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (leave.isStaff) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: AppColors.tealDark.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'STAFF',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.tealDark,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                [
                                  if (leave.designation != null)
                                    leave.designation!,
                                  if (leave.department != null)
                                    leave.department!,
                                  if (leave.employeeCode != null)
                                    '#${leave.employeeCode}',
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black.withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                          ] else ...[
                            if (leave.className != null)
                              Text(
                                leave.sectionName != null
                                    ? '${leave.className} - ${leave.sectionName}'
                                    : leave.className!,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black.withValues(alpha: 0.55),
                                ),
                              ),
                            if (leave.rollNumber != null)
                              Text(
                                ' • Roll ${leave.rollNumber}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black.withValues(alpha: 0.45),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        leave.status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Date & Type Chips
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.cream.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 13,
                        color: AppColors.deepForest,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${DateFormat('MMM d').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Text(
                      '${leave.totalDays} Day${leave.totalDays > 1 ? "s" : ""}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Leave Reason
            Text(
              leave.reason,
              style: TextStyle(
                fontSize: 12,
                color: Colors.black.withValues(alpha: 0.75),
                height: 1.35,
              ),
            ),

            if (leave.remarks != null && leave.remarks!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Review Remarks: ${leave.remarks!}',
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Colors.black54,
                ),
              ),
            ],

            // Action Buttons for Class Teacher
            if (isPending) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
                        side: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text(
                        'Reject',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () =>
                          _showReviewDialog(context, leave, 'REJECTED'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text(
                        'Approve',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () =>
                          _showReviewDialog(context, leave, 'APPROVED'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
