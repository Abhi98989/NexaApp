import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../model/leave_model.dart';
import '../../provider/leave_provider.dart';
import 'apply_leave_screen.dart';
import 'manage_leave_screen.dart';

class LeaveHistoryScreen extends StatefulWidget {
  final String? userId;

  const LeaveHistoryScreen({super.key, this.userId});

  @override
  State<LeaveHistoryScreen> createState() => _LeaveHistoryScreenState();
}

class _LeaveHistoryScreenState extends State<LeaveHistoryScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    final role = context.read<AuthProvider>().userRole;
    final isStudent = role == UserRole.student;
    final isTeacher = role == UserRole.teacher;

    if (!isStudent && isTeacher) {
      _tabController = TabController(length: 2, vsync: this);
      _tabController!.addListener(_onTabChanged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final provider = context.read<LeaveProvider>();
      provider.loadLeaves(isStudent);
      if (!isStudent && isTeacher) {
        if (auth.hasPermission(AppPermissions.leaveReviewAll)) {
          provider.loadAdminLeaves();
        } else {
          provider.loadClassStudentLeaves();
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    _tabController?.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _getPortalTitle(UserRole role) {
    switch (role) {
      case UserRole.student:
        return 'Student Leave';
      case UserRole.teacher:
        return 'Faculty Leave';
      case UserRole.librarian:
        return 'Library Leave';
      case UserRole.accountant:
        return 'Finance Staff Leave';
      case UserRole.schoolAdmin:
      case UserRole.superAdmin:
        return 'Leave Management';
      default:
        return 'Staff Leave';
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().userRole;
    final isStudent = role == UserRole.student;
    final isTeacher = role == UserRole.teacher;
    final provider = context.watch<LeaveProvider>();
    final hasTabs = !isStudent && isTeacher && _tabController != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _getPortalTitle(role),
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
      body: hasTabs
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 8.0),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildLeaveSegmentButton(
                            title: 'My Leaves',
                            badgeCount: provider.leaves.length,
                            isSelected: _tabController!.index == 0,
                            onTap: () {
                              _tabController!.animateTo(0);
                            },
                          ),
                        ),
                        Expanded(
                          child: _buildLeaveSegmentButton(
                            title:
                                context.watch<AuthProvider>().hasPermission(
                                  AppPermissions.leaveReviewAll,
                                )
                                ? 'Manage Leaves'
                                : 'Class Students',
                            badgeCount: provider.pendingClassCount,
                            isSelected: _tabController!.index == 1,
                            onTap: () {
                              _tabController!.animateTo(1);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _MyLeavesTab(isStudent: false, userId: widget.userId),
                      const ManageLeaveScreen(isEmbedded: true),
                    ],
                  ),
                ),
              ],
            )
          : _MyLeavesTab(isStudent: isStudent, userId: widget.userId),
      floatingActionButton: (!hasTabs || _tabController?.index == 0)
          ? FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
              elevation: 0,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Apply Leave',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              onPressed: () async {
                final leaveProvider = context.read<LeaveProvider>();
                final res = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ApplyLeaveScreen(userId: widget.userId),
                  ),
                );
                if (res == true && mounted) {
                  leaveProvider.loadLeaves(isStudent);
                }
              },
            )
          : null,
    );
  }

  Widget _buildLeaveSegmentButton({
    required String title,
    required int badgeCount,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textMuted,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : AppColors.deepForest.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.deepForest,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MyLeavesTab extends StatefulWidget {
  final bool isStudent;
  final String? userId;

  const _MyLeavesTab({required this.isStudent, this.userId});

  @override
  State<_MyLeavesTab> createState() => _MyLeavesTabState();
}

class _MyLeavesTabState extends State<_MyLeavesTab>
    with AutomaticKeepAliveClientMixin {
  String _selectedStatus = 'ALL';

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = context.watch<LeaveProvider>();

    if (provider.isLoadingLeaves) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepForest),
      );
    }

    final leaves = provider.leaves;
    final totalCount = leaves.length;
    final pendingCount = leaves.where((l) => l.status == 'PENDING').length;
    final approvedCount = leaves.where((l) => l.status == 'APPROVED').length;
    final rejectedCount = leaves.where((l) => l.status == 'REJECTED').length;

    final filteredLeaves = leaves.where((l) {
      if (_selectedStatus == 'ALL') return true;
      return l.status == _selectedStatus;
    }).toList();

    return RefreshIndicator(
      color: AppColors.deepForest,
      onRefresh: () => provider.loadLeaves(widget.isStudent),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // KPI Metric Ribbon
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  _buildStatItem(
                    'Total',
                    totalCount.toString(),
                    AppColors.deepForest,
                  ),
                  const SizedBox(width: 8),
                  _buildStatItem(
                    'Pending',
                    pendingCount.toString(),
                    const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  _buildStatItem(
                    'Approved',
                    approvedCount.toString(),
                    const Color(0xFF059669),
                  ),
                  const SizedBox(width: 8),
                  _buildStatItem(
                    'Rejected',
                    rejectedCount.toString(),
                    const Color(0xFFDC2626),
                  ),
                ],
              ),
            ),
          ),

          // Filter Segmented Chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('ALL', 'All ($totalCount)'),
                    const SizedBox(width: 8),
                    _buildFilterChip('PENDING', 'Pending ($pendingCount)'),
                    const SizedBox(width: 8),
                    _buildFilterChip('APPROVED', 'Approved ($approvedCount)'),
                    const SizedBox(width: 8),
                    _buildFilterChip('REJECTED', 'Rejected ($rejectedCount)'),
                  ],
                ),
              ),
            ),
          ),

          // List of Leaves or Empty State
          if (filteredLeaves.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.deepForest.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          size: 42,
                          color: AppColors.deepForest,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _selectedStatus == 'ALL'
                            ? 'No Leave Records Found'
                            : 'No $_selectedStatus Leaves',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepForest,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.isStudent
                            ? 'Tap "Apply Leave" below to submit a new leave request.'
                            : 'Submit a new leave application to school administration.',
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
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final leave = filteredLeaves[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildLeaveCard(context, leave, widget.isStudent),
                  );
                }, childCount: filteredLeaves.length),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String filterKey, String label) {
    final isSelected = _selectedStatus == filterKey;
    return InkWell(
      onTap: () => setState(() => _selectedStatus = filterKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.deepForest : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.deepForest,
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveCard(
    BuildContext context,
    LeaveModel leave,
    bool isStudent,
  ) {
    Color statusColor;
    IconData statusIcon;

    switch (leave.status) {
      case 'APPROVED':
        statusColor = const Color(0xFF059669);
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'REJECTED':
        statusColor = const Color(0xFFDC2626);
        statusIcon = Icons.cancel_rounded;
        break;
      case 'CANCELLED':
        statusColor = Colors.grey.shade600;
        statusIcon = Icons.remove_circle_outline_rounded;
        break;
      default:
        statusColor = const Color(0xFFD97706);
        statusIcon = Icons.schedule_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: leave.isUrgent ? Colors.amber.shade300 : AppColors.border,
          width: leave.isUrgent ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.deepForest.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.beach_access_rounded,
                          size: 16,
                          color: AppColors.deepForest,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    leave.leaveType,
                                    style: const TextStyle(
                                      fontSize: 13.5,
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
                                      horizontal: 5.5,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF59E0B),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'URGENT',
                                      style: TextStyle(
                                        fontSize: 8.5,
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
                            Text(
                              'Submitted ${DateFormat('MMM d, yyyy').format(leave.appliedOn)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.5,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.25),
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

            // Date Range Box with Dual AD & Nepali Dates
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 16,
                          color: AppColors.tealDark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${DateFormat('dd MMM yyyy').format(leave.startDate)} - ${DateFormat('dd MMM yyyy').format(leave.endDate)} (AD)',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepForest,
                                ),
                              ),
                              const SizedBox(height: 1.5),
                              Text(
                                '${NepaliDateHelper.formatBs(leave.startDate, includeYear: true, appendBs: true)} - ${NepaliDateHelper.formatBs(leave.endDate, includeYear: true, appendBs: true)}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.tealDark.withValues(
                                    alpha: 0.9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tealDark.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${leave.totalDays} Day${leave.totalDays > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.tealDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Reason
            Text(
              'Reason:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              leave.reason,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
                height: 1.35,
              ),
            ),

            // Reviewer Note if available
            if (leave.remarks != null && leave.remarks!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.rate_review_rounded,
                      size: 14,
                      color: statusColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Note from ${leave.actionByRole == 'CLASS_TEACHER' ? 'Class Teacher' : 'Administration'}: ${leave.remarks!}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Actions if still Pending (Edit & Cancel for all applicant types)
            if (leave.status == 'PENDING') ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.tealDark,
                      side: BorderSide(
                        color: AppColors.tealDark.withValues(alpha: 0.3),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: const Size(60, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 13),
                    label: const Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () async {
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ApplyLeaveScreen(initialLeave: leave),
                        ),
                      );
                      if (updated == true && context.mounted) {
                        context.read<LeaveProvider>().loadLeaves(
                          isStudent,
                          showLoading: false,
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: BorderSide(
                        color: Colors.redAccent.withValues(alpha: 0.3),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: const Size(60, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 13),
                    label: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          title: const Text(
                            'Cancel Request',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          content: const Text(
                            'Are you sure you want to cancel this pending leave request?',
                            style: TextStyle(fontSize: 13),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('No'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Yes, Cancel'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true && context.mounted) {
                        final success = await context
                            .read<LeaveProvider>()
                            .cancelLeave(leave.id, isStudent);
                        if (context.mounted) {
                          if (success) {
                            AppSnackbar.showSuccess(
                              context,
                              'Leave request cancelled successfully.',
                            );
                          } else {
                            AppSnackbar.showError(
                              context,
                              'Failed to cancel leave request.',
                            );
                          }
                        }
                      }
                    },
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
