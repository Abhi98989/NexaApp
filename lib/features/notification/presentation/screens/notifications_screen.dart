import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/router/app_router.dart';
import 'package:sikshya_nexa/features/auth/provider/auth_provider.dart';
import 'package:sikshya_nexa/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:sikshya_nexa/features/chat/presentation/screens/chat_detail_screen.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';
import '../../model/notification_model.dart';
import '../../provider/notification_provider.dart';
import '../widgets/notification_detail_sheet.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'ALL';
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(
        context,
        listen: false,
      ).fetchNotifications();
    });
  }

  ScaffoldMessengerState? _messenger;
  Timer? _snackTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    _snackTimer?.cancel();
    _messenger?.clearSnackBars();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToTarget(BuildContext context, NotificationModel notif) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final userRole = auth.userRole;
    final isStaff =
        userRole == UserRole.teacher ||
        userRole == UserRole.schoolAdmin ||
        userRole == UserRole.superAdmin;
    final isTeacher = userRole == UserRole.teacher;
    final currentUserId = auth.currentUser?.id ?? '';

    final t = notif.type.toLowerCase();
    final relType = (notif.relatedEntityType ?? '').toLowerCase();
    final cleanT = notif.cleanTitle.toLowerCase();
    final msg = notif.targetText.toLowerCase();

    // 1. Feedback & Remarks
    if (t.contains('feedback') ||
        relType.contains('feedback') ||
        cleanT.contains('teacher remark') ||
        cleanT.contains('feedback') ||
        msg.contains('feedback')) {
      Navigator.pushNamed(
        context,
        AppRouter.feedbackList,
        arguments: isTeacher,
      );
      return;
    }

    // 2. Chat & Direct Messages
    if (t.contains('chat') ||
        t.contains('message') ||
        relType.contains('chat')) {
      final conversationId = notif.relatedEntityId;
      if (conversationId != null && conversationId.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              roomId: conversationId,
              roomTitle: notif.actorName,
              partnerAvatar: notif.actorAvatarUrl,
              currentUserId: currentUserId,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatListScreen(currentUserId: currentUserId),
          ),
        );
      }
      return;
    }

    // 3. Exams, Admit Cards, Routines, Results
    if (t.contains('exam') ||
        relType.contains('exam') ||
        t.contains('grade') ||
        t.contains('result') ||
        t.contains('admit') ||
        cleanT.contains('exam') ||
        cleanT.contains('admit') ||
        cleanT.contains('routine') ||
        cleanT.contains('result')) {
      final initialTab = (t.contains('admit') || cleanT.contains('admit'))
          ? 1
          : (t.contains('result') ||
                cleanT.contains('result') ||
                t.contains('grade'))
          ? 2
          : 0;
      Navigator.pushNamed(
        context,
        isStaff ? AppRouter.examModule : AppRouter.studentExams,
        arguments: {'initialTabIndex': initialTab},
      );
      return;
    }

    // 4. Meetings & Live Classes
    if (t.contains('meeting') ||
        t.contains('live') ||
        relType.contains('meeting') ||
        cleanT.contains('meeting')) {
      Navigator.pushNamed(
        context,
        AppRouter.meetings,
        arguments: {'userId': currentUserId, 'canSchedule': isStaff},
      );
      return;
    }

    // 5. Homework & Assignments
    if (t.contains('assignment') ||
        t.contains('homework') ||
        relType.contains('assignment') ||
        relType.contains('homework') ||
        cleanT.contains('assignment') ||
        cleanT.contains('homework')) {
      Navigator.pushNamed(
        context,
        isStaff ? AppRouter.homework : AppRouter.studentAssignments,
      );
      return;
    }

    // 6. Attendance
    if (t.contains('attendance') ||
        relType.contains('attendance') ||
        cleanT.contains('attendance')) {
      Navigator.pushNamed(
        context,
        isStaff ? AppRouter.attendance : AppRouter.studentAttendance,
      );
      return;
    }

    // 7. Leave Requests & Approvals
    if (t.contains('leave') ||
        relType.contains('leave') ||
        cleanT.contains('leave')) {
      Navigator.pushNamed(
        context,
        isStaff ? AppRouter.manageLeave : AppRouter.leaveHistory,
      );
      return;
    }

    // 8. Fees & Invoices
    if (t.contains('fee') ||
        t.contains('invoice') ||
        t.contains('payment') ||
        relType.contains('fee') ||
        cleanT.contains('fee')) {
      Navigator.pushNamed(context, AppRouter.studentFees);
      return;
    }

    // 9. Library & Books
    if (t.contains('library') ||
        t.contains('book') ||
        relType.contains('library') ||
        cleanT.contains('library') ||
        cleanT.contains('book')) {
      Navigator.pushNamed(context, AppRouter.library);
      return;
    }

    // 10. Notices, Circulars, Alerts
    if (t.contains('notice') ||
        t.contains('announcement') ||
        t.contains('circular') ||
        t.contains('alert') ||
        relType.contains('notice') ||
        cleanT.contains('notice')) {
      Navigator.pushNamed(context, AppRouter.noticeFeed);
      return;
    }

    // Default: Notice Feed
    Navigator.pushNamed(context, AppRouter.noticeFeed);
  }

  void _openDetailSheet(NotificationModel notif, int globalIndex) {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    if (!notif.isRead) {
      provider.markAsRead(notif.id);
    }

    NotificationDetailSheet.show(
      context,
      notification: notif,
      onPrimaryAction: () => _navigateToTarget(context, notif),
      onDelete: () async {
        final removed = await provider.deleteNotification(notif.id);
        if (removed != null && mounted) {
          _showUndoSnackBar(removed, globalIndex);
        }
      },
    );
  }

  void _showUndoSnackBar(NotificationModel removed, int index) {
    final provider = Provider.of<NotificationProvider>(context, listen: false);
    final messenger = _messenger ?? ScaffoldMessenger.of(context);
    _snackTimer?.cancel();
    messenger.clearSnackBars();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: const Text(
          'Notification deleted',
          style: TextStyle(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(milliseconds: 1500),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: const Color(0xFF6EE7B7),
          onPressed: () {
            _snackTimer?.cancel();
            provider.restoreNotification(removed, index);
          },
        ),
      ),
    );
    _snackTimer = Timer(const Duration(milliseconds: 1600), () {
      try {
        controller.close();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Consumer<NotificationProvider>(
          builder: (context, provider, _) {
            final unread = provider.unreadCount;
            return Row(
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                if (unread > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFA7F3D0),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '$unread new',
                      style: const TextStyle(
                        color: Color(0xFF065F46),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearchVisible
                  ? Icons.search_off_rounded
                  : Icons.search_rounded,
              color: AppColors.deepForest,
              size: 20,
            ),
            tooltip: _isSearchVisible ? 'Close search' : 'Search notifications',
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  _searchController.clear();
                }
              });
            },
          ),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              return PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.deepForest,
                  size: 20,
                ),
                tooltip: 'More actions',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                color: Colors.white,
                elevation: 4,
                onSelected: (value) {
                  if (value == 'mark_all_read') {
                    provider.markAllAsRead();
                  } else if (value == 'clear_read') {
                    provider.clearAllRead();
                  } else if (value == 'refresh') {
                    provider.fetchNotifications();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'mark_all_read',
                    enabled: provider.unreadCount > 0,
                    child: const Row(
                      children: [
                        Icon(
                          Icons.done_all_rounded,
                          size: 16,
                          color: AppColors.deepForest,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Mark all as read',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'clear_read',
                    child: Row(
                      children: [
                        Icon(
                          Icons.clear_all_rounded,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Clear read notifications',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(height: 1),
                  const PopupMenuItem(
                    value: 'refresh',
                    child: Row(
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Refresh',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          final allNotifs = provider.notifications;

          // Search Filter
          List<NotificationModel> filteredNotifs = allNotifs;
          if (_searchQuery.isNotEmpty) {
            filteredNotifs = filteredNotifs.where((n) {
              return n.title.toLowerCase().contains(_searchQuery) ||
                  n.message.toLowerCase().contains(_searchQuery) ||
                  n.categoryLabel.toLowerCase().contains(_searchQuery);
            }).toList();
          }

          // Category Filter
          filteredNotifs = filteredNotifs.where((n) {
            if (_selectedFilter == 'UNREAD') return !n.isRead;
            if (_selectedFilter == 'NOTICE') return n.type.contains('notice');
            if (_selectedFilter == 'ACADEMIC') {
              return n.type.contains('assignment') ||
                  n.type.contains('homework') ||
                  n.type.contains('attendance') ||
                  n.type.contains('exam');
            }
            if (_selectedFilter == 'MEETING') return n.type.contains('meeting');
            if (_selectedFilter == 'FEES') {
              return n.type.contains('fee') ||
                  n.type.contains('invoice') ||
                  n.type.contains('payment');
            }
            if (_selectedFilter == 'CHAT') {
              return n.type.contains('chat') || n.type.contains('message');
            }
            return true;
          }).toList();

          return Column(
            children: [
              // Clean Integrated Search Bar
              if (_isSearchVisible)
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF0F172A),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search notifications, notices, subjects...',
                        hintStyle: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF94A3B8),
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: Color(0xFF64748B),
                                ),
                                onPressed: () => _searchController.clear(),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                ),

              // Clean White Segmented Filter Bar with Bottom Border
              Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('ALL', 'All', allNotifs.length),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'UNREAD',
                        'Unread',
                        provider.unreadCount,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'NOTICE',
                        'Notices',
                        allNotifs
                            .where((n) => n.type.contains('notice'))
                            .length,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'ACADEMIC',
                        'Academic',
                        allNotifs
                            .where(
                              (n) =>
                                  n.type.contains('assignment') ||
                                  n.type.contains('homework') ||
                                  n.type.contains('attendance') ||
                                  n.type.contains('exam'),
                            )
                            .length,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'MEETING',
                        'Meetings',
                        allNotifs
                            .where((n) => n.type.contains('meeting'))
                            .length,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'FEES',
                        'Fees',
                        allNotifs
                            .where(
                              (n) =>
                                  n.type.contains('fee') ||
                                  n.type.contains('invoice') ||
                                  n.type.contains('payment'),
                            )
                            .length,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'CHAT',
                        'Messages',
                        allNotifs
                            .where(
                              (n) =>
                                  n.type.contains('chat') ||
                                  n.type.contains('message'),
                            )
                            .length,
                      ),
                    ],
                  ),
                ),
              ),

              // Notifications List Body
              Expanded(
                child: provider.isLoading && allNotifs.isEmpty
                    ? const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.deepForest,
                          ),
                        ),
                      )
                    : filteredNotifs.isEmpty
                    ? _buildEmptyState(provider)
                    : RefreshIndicator(
                        color: AppColors.deepForest,
                        onRefresh: () => provider.fetchNotifications(),
                        child: _buildGroupedListView(filteredNotifs, allNotifs),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, int count) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6.5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.deepForest : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.deepForest.withValues(alpha: 0.22),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF475569),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.22)
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedListView(
    List<NotificationModel> filteredNotifs,
    List<NotificationModel> allNotifs,
  ) {
    // Group notifications chronologically
    final Map<String, List<NotificationModel>> groups = {};
    for (final notif in filteredNotifs) {
      final group = notif.dateGroup;
      groups.putIfAbsent(group, () => []).add(notif);
    }

    final groupKeys = groups.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      itemCount: groupKeys.length,
      itemBuilder: (context, groupIndex) {
        final groupTitle = groupKeys[groupIndex];
        final items = groups[groupTitle]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Row(
                children: [
                  Text(
                    groupTitle.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${items.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                  ),
                ],
              ),
            ),

            // Notification Tiles in this group
            ...items.map((notif) {
              final globalIndex = allNotifs.indexOf(notif);
              return NotificationTile(
                notification: notif,
                onTap: () {
                  final provider = Provider.of<NotificationProvider>(
                    context,
                    listen: false,
                  );
                  if (!notif.isRead) {
                    provider.markAsRead(notif.id);
                  }
                  _navigateToTarget(context, notif);
                },
                onLongPress: () => _openDetailSheet(notif, globalIndex),
                onDismissed: () async {
                  final provider = Provider.of<NotificationProvider>(
                    context,
                    listen: false,
                  );
                  final removed = await provider.deleteNotification(notif.id);
                  if (removed != null && mounted) {
                    _showUndoSnackBar(removed, globalIndex);
                  }
                },
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(NotificationProvider provider) {
    final isFiltered = _selectedFilter != 'ALL' || _searchQuery.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 28,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isFiltered ? 'No matching notifications' : 'All caught up',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'No notifications found for the current filter. Try selecting "All" or clearing search.'
                  : 'You have no notifications within the last 30 days. School circulars and alerts will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            if (isFiltered)
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedFilter = 'ALL';
                    _searchController.clear();
                    _isSearchVisible = false;
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deepForest,
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.clear_all_rounded, size: 16),
                label: const Text(
                  'Reset Filters',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: () => provider.fetchNotifications(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deepForest,
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text(
                  'Check for updates',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
