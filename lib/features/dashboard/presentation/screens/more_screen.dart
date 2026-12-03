import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_permissions.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../chat/presentation/screens/chat_list_screen.dart';
import '../../../feedback/presentation/screens/feedback_list_screen.dart';
import '../../../leave/presentation/screens/leave_history_screen.dart';
import '../../../meetings/presentation/screens/meetings_list_screen.dart';
import '../../../resources/presentaion/screens/resources_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'More Options',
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
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: const MoreOptionsListView(isModal: false),
    );
  }
}

/// Right-Side Animated Drawer for More Options
class MoreOptionsDrawer extends StatelessWidget {
  const MoreOptionsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>().profile;
    final user = auth.currentUser;
    final width = MediaQuery.of(context).size.width * 0.84;

    final schoolName =
        profile?.institutionName ??
        user?.institution?.institutionName ??
        'School / College';
    final schoolLogo = profile?.institutionLogo;
    final schoolAddress =
        profile?.schoolAddress ??
        profile?.institutionAddress ??
        profile?.schoolCity ??
        'View Institution Profile';

    return Drawer(
      width: width.clamp(290.0, 360.0),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(8)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Top Bar - School / College Header with Details Navigation
            InkWell(
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileScreen(initialTab: 1),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(8)),
                  border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    // School Image / Logo
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: schoolLogo != null && schoolLogo.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: schoolLogo,
                              fit: BoxFit.cover,
                              memCacheWidth: 120,
                              memCacheHeight: 120,
                              errorWidget: const Icon(
                                Icons.school_rounded,
                                color: AppColors.tealDark,
                                size: 22,
                              ),
                            )
                          : const Icon(
                              Icons.school_rounded,
                              color: AppColors.tealDark,
                              size: 22,
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            schoolName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  schoolAddress,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.tealDark,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 9,
                                color: AppColors.tealDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: AppColors.textMuted,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable Options List
            const Expanded(child: MoreOptionsListView(isModal: true)),
          ],
        ),
      ),
    );
  }
}

class MoreOptionsListView extends StatelessWidget {
  final ScrollController? scrollController;
  final bool isModal;

  const MoreOptionsListView({
    super.key,
    this.scrollController,
    this.isModal = false,
  });

  void _navigate(BuildContext context, VoidCallback action) {
    if (isModal) {
      Navigator.pop(context);
    }
    action();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.userRole;
    final userId = auth.currentUser?.id ?? 'user';
    final isTeacher = role == UserRole.teacher;
    final isLibrarian = role == UserRole.librarian;
    final isAdmin = role == UserRole.schoolAdmin || role == UserRole.superAdmin;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      children: [
        if (isLibrarian) ...[
          _buildItem(
            context,
            icon: Icons.folder_outlined,
            title: 'Resources',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ResourcesScreen()),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.photo_library_outlined,
            title: 'School Gallery',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.viewImage),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.event_available_outlined,
            title: 'Leave Management',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LeaveHistoryScreen()),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.bookmark_border_rounded,
            title: 'Saved Notices',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.savedNotices),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.calendar_month_outlined,
            title: 'Meetings & Events',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MeetingsListScreen(userId: userId, canSchedule: false),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Feedbacks & Complaints',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FeedbackListScreen(isTeacher: true),
                ),
              ),
            ),
          ),
          // _buildItem(
          //   context,
          //   icon: Icons.account_balance_wallet_outlined,
          //   title: 'Payroll & Salary',
          //   onTap: () => _navigate(
          //     context,
          //     () => Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (_) => SalaryDashboardScreen(userId: userId),
          //       ),
          //     ),
          //   ),
          // ),
        ] else if (isAdmin) ...[
          if (auth.hasPermission(AppPermissions.teachersView))
            _buildItem(
              context,
              icon: Icons.badge_outlined,
              title: 'Teachers & Staff Directory',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.adminTeachers),
              ),
            ),
          if (auth.hasPermission(AppPermissions.studentsView))
            _buildItem(
              context,
              icon: Icons.groups_outlined,
              title: 'Students Directory',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.teacherStudents),
              ),
            ),
          if (auth.hasPermission(AppPermissions.attendanceView))
            _buildItem(
              context,
              icon: Icons.fact_check_outlined,
              title: 'Teacher & Student Attendance',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.adminAttendance),
              ),
            ),
          if (auth.hasPermission(AppPermissions.leaveReviewAll))
            _buildItem(
              context,
              icon: Icons.event_available_outlined,
              title: 'Leave Management',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.manageLeave),
              ),
            ),
          if (auth.hasPermission(AppPermissions.examsManage))
            _buildItem(
              context,
              icon: Icons.assignment_outlined,
              title: 'Examinations',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.examModule),
              ),
            ),
          _buildItem(
            context,
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Messages & Chat',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatListScreen(currentUserId: userId),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.calendar_month_outlined,
            title: 'PTM & Online Meetings',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MeetingsListScreen(userId: userId, canSchedule: true),
                ),
              ),
            ),
          ),
          if (auth.hasPermission(AppPermissions.libraryManage))
            _buildItem(
              context,
              icon: Icons.local_library_outlined,
              title: 'Library & LMS',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.library),
              ),
            ),
          _buildItem(
            context,
            icon: Icons.folder_outlined,
            title: 'Resources & Study Materials',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.resources),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.feedback_outlined,
            title: 'Feedback & Complaints',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FeedbackListScreen(isTeacher: true),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.photo_library_outlined,
            title: 'School Gallery',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.viewImage),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.note_alt_outlined,
            title: 'Personal Notes & To-Dos',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.studyPlanner),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.bookmark_border_rounded,
            title: 'Saved Notices',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.savedNotices),
            ),
          ),
          if (auth.hasPermission(AppPermissions.smsRelay))
            _buildItem(
              context,
              icon: Icons.cell_tower_rounded,
              title: 'School SIM Gateway Relay',
              onTap: () => _navigate(
                context,
                () => Navigator.pushNamed(context, AppRouter.smsGatewayRelay),
              ),
            ),
        ] else if (isTeacher) ...[
          // Teacher Secondary & Specialized Tools (No duplicates from Dashboard Row 1, Quick Actions, or Bottom Nav)
          _buildItem(
            context,
            icon: Icons.calendar_month_outlined,
            title: 'PTM & Online Meetings',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MeetingsListScreen(userId: userId, canSchedule: true),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.local_library_outlined,
            title: 'Library & LMS',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.library),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Feedback & Remarks',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FeedbackListScreen(isTeacher: true),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.folder_outlined,
            title: 'Resources & Study Materials',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ResourcesScreen()),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.note_alt_outlined,
            title: 'Personal Notes & To-Dos',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.studyPlanner),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.groups_outlined,
            title: auth.hasPermission(AppPermissions.studentsManage)
                ? 'All Students Directory'
                : 'My Students Directory',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.teacherStudents),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.photo_library_outlined,
            title: 'School Gallery',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.viewImage),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.bookmark_border_rounded,
            title: 'Saved Notices',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.savedNotices),
            ),
          ),
        ] else ...[
          // Student / Parent / Other Roles (Supplementary tools only - no duplicates from Dashboard or Nav)
          _buildItem(
            context,
            icon: Icons.school_outlined,
            title: 'Faculty & Teachers',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.studentTeachers),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.calendar_month_outlined,
            title: 'PTM & Online Meetings',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MeetingsListScreen(userId: userId, canSchedule: false),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Feedback & Suggestions',
            onTap: () => _navigate(
              context,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FeedbackListScreen(isTeacher: false),
                ),
              ),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.photo_library_outlined,
            title: 'School Gallery',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.viewImage),
            ),
          ),
          _buildItem(
            context,
            icon: Icons.bookmark_border_rounded,
            title: 'Saved Notices',
            onTap: () => _navigate(
              context,
              () => Navigator.pushNamed(context, AppRouter.savedNotices),
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(icon, color: AppColors.deepForest, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.redAccent),
                    ),
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted.withValues(alpha: 0.6),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
