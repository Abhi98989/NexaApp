import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/image_constants.dart';
import 'package:sikshya_nexa/core/widgets/app_avatar.dart';
import 'package:sikshya_nexa/core/widgets/offline_banner.dart';
import 'package:sikshya_nexa/features/notice/presentation/screens/notice_home_screen.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../../academic_progress/presentation/screens/academic_progress_screen.dart';
import '../../../teachers/myclasses/presentation/screens/my_classes_screen.dart';
import '../../../profile/provider/profile_provider.dart';
import '../../../chat/presentation/screens/chat_list_screen.dart';
import '../../../notification/provider/notification_provider.dart';
import 'admin_dashboard.dart';
import 'teacher_dashboard.dart';
import 'student_dashboard.dart';
import 'librarian_dashboard.dart';
import '../../../library/presentation/screens/library_screen.dart';
import '../../../leave/presentation/screens/manage_leave_screen.dart';
import '../../../teachers/studentlist/presentation/screens/student_list_screen.dart';
import 'more_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  UserRole _role = UserRole.student; // Default
  int _selectedIndex = 0;
  bool _roleInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = Provider.of<AuthProvider>(context, listen: true);
    final resolved = UserRole.fromString(authProvider.roleCode);
    if (!_roleInitialized ||
        (_role != resolved &&
            (resolved != UserRole.student ||
                authProvider.roleCode == 'STUDENT'))) {
      _role = resolved;
      _roleInitialized = true;
    }
  }

  Future<bool> _showExitConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.exit_to_app_rounded,
                color: AppColors.deepForest,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Exit App',
              style: TextStyle(
                color: AppColors.deepForest,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to close the app?',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  List<NavigationDestination> get _destinations {
    switch (_role) {
      case UserRole.superAdmin:
      case UserRole.schoolAdmin:
        return const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_available_outlined),
            label: 'Leaves',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ];
      case UserRole.librarian:
        return const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.local_library_outlined),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            label: 'Chat',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ];
      case UserRole.teacher:
        return const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.class_outlined),
            label: 'Class',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            label: 'Chat',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ];
      case UserRole.student:
      case UserRole.parent:
      case UserRole.accountant:
        // Default to student for these other roles for now
        return const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.import_contacts_outlined),
            label: 'My Courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            label: 'Chat',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ];
      default:
        // Dynamic custom staff roles from backend DB use the staff/admin shell
        return const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_available_outlined),
            label: 'Leaves',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ];
    }
  }

  List<Widget> _buildScreensForRole() {
    final currentUserId = context.read<AuthProvider>().currentUser?.id ?? '';
    final isStudentRole =
        _role == UserRole.student ||
        _role == UserRole.parent ||
        _role == UserRole.accountant;

    if (_role == UserRole.librarian) {
      return [
        const LibrarianDashboard(),
        const LibraryScreen(),
        const NoticeHomeScreen(),
        ChatListScreen(currentUserId: currentUserId, isEmbedded: true),
        const MoreScreen(),
      ];
    } else if (_role == UserRole.teacher) {
      return [
        const TeacherDashboard(),
        const MyClassesScreen(),
        const NoticeHomeScreen(),
        ChatListScreen(currentUserId: currentUserId, isEmbedded: true),
        const MoreScreen(),
      ];
    } else if (isStudentRole) {
      return [
        const StudentDashboard(),
        const AcademicProgressScreen(isEmbedded: true),
        const NoticeHomeScreen(),
        ChatListScreen(currentUserId: currentUserId, isEmbedded: true),
        const MoreScreen(),
      ];
    } else {
      // superAdmin / schoolAdmin
      return [
        const AdminDashboard(),
        const StudentListScreen(),
        const NoticeHomeScreen(),
        const ManageLeaveScreen(isEmbedded: true),
        const MoreScreen(),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
          return;
        }
        final shouldExit = await _showExitConfirmationDialog();
        if (shouldExit) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: const MoreOptionsDrawer(),
        endDrawerEnableOpenDragGesture: true,
        backgroundColor: Colors.white,
        appBar: _selectedIndex == 0
            ? AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: Colors.white,
                elevation: 0,
                scrolledUnderElevation: 0,
                toolbarHeight: 70,
                titleSpacing: 5,
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(1),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                ),
                title: Row(
                  children: [
                    Image.asset(
                      ImageConstants.logo,
                      fit: BoxFit.contain,
                      height: 55,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'NexaEDU',
                      style: TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Consumer<NotificationProvider>(
                    builder: (context, notifProvider, _) {
                      final unread = notifProvider.unreadCount;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: AppColors.deepForest,
                              size: 27,
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRouter.notifications,
                            ),
                          ),
                          if (unread > 0)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.successGreen,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  unread > 99 ? '99+' : '$unread',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                  Consumer2<ProfileProvider, AuthProvider>(
                    builder: (context, profileProvider, authProvider, _) {
                      final profile = profileProvider.profile;
                      final rawAvatar =
                          (profile?.avatarUrl?.trim().isNotEmpty == true)
                          ? profile!.avatarUrl
                          : authProvider.currentUser?.avatarUrl;
                      final displayName =
                          profile?.fullName.isNotEmpty == true
                          ? profile!.fullName
                          : (authProvider.currentUser?.fullName ?? '');
                      final initials = displayName.isNotEmpty
                          ? displayName
                                .trim()
                                .split(' ')
                                .map((e) => e.isNotEmpty ? e[0] : '')
                                .take(2)
                                .join()
                          : '';

                      return GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRouter.profile),
                        child: AppAvatar(
                          imageUrl: rawAvatar,
                          fallbackText: initials.isNotEmpty ? initials : 'U',
                          radius: 18,
                          fontSize: 13,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 20),
                ],
              )
            : null,
        body: SafeArea(
          child: Column(
            children: [
              const OfflineBanner(),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: _buildScreensForRole(),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: AppColors.white,
            indicatorColor: Colors.transparent,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                color: selected ? AppColors.deepForest : AppColors.textMuted,
                size: selected ? 25 : 23,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                color: selected ? AppColors.deepForest : AppColors.textMuted,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0,
              );
            }),
          ),
          child: NavigationBar(
            height: 65,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              if (index < _destinations.length &&
                  _destinations[index].label == 'More') {
                _scaffoldKey.currentState?.openEndDrawer();
                return;
              }
              setState(() => _selectedIndex = index);
            },
            destinations: _destinations,
          ),
        ),
      ),
    );
  }
}
