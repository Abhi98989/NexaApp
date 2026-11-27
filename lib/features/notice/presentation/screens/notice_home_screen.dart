import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/shimmer_skeleton.dart';
import 'package:sikshya_nexa/features/auth/provider/auth_provider.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';
import '../../provider/notice_provider.dart';
import '../widgets/notice_card.dart';
import 'create_notice_screen.dart';

class NoticeHomeScreen extends StatefulWidget {
  const NoticeHomeScreen({super.key});

  @override
  State<NoticeHomeScreen> createState() => _NoticeHomeScreenState();
}

class _NoticeHomeScreenState extends State<NoticeHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTeacher = false;
  bool _showUrgentBanner = true;
  bool _isSearchVisible = false;
  int _displayLimit = 10;

  static const List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'icon': Icons.dynamic_feed_rounded},
    {'label': 'General', 'icon': Icons.campaign_rounded},
    {'label': 'Event', 'icon': Icons.event_rounded},
    {'label': 'Meeting', 'icon': Icons.groups_rounded},
    {'label': 'Exam', 'icon': Icons.assignment_outlined},
    {'label': 'Holiday', 'icon': Icons.beach_access_rounded},
    {'label': 'Class Update', 'icon': Icons.school_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final role = UserRole.fromString(auth.roleCode);
      _isTeacher =
          (role == UserRole.teacher ||
          role == UserRole.librarian ||
          role == UserRole.schoolAdmin ||
          role == UserRole.superAdmin ||
          role == UserRole.accountant);
      final noticeProv = context.read<NoticeProvider>();
      final hasData = noticeProv.notices.isNotEmpty;
      noticeProv.fetchNotices(isTeacher: _isTeacher, silent: hasData);
    });
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300) {
      final total = context.read<NoticeProvider>().filteredNotices.length;
      if (_displayLimit < total) {
        setState(() {
          _displayLimit = math.min(_displayLimit + 10, total);
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        title: const Text(
          'Notice Board',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearchVisible
                  ? Icons.search_off_rounded
                  : Icons.search_rounded,
              color: AppColors.deepForest,
              size: 21,
            ),
            tooltip: _isSearchVisible ? 'Hide Search' : 'Search Notices',
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  _searchController.clear();
                  context.read<NoticeProvider>().setSearchQuery('');
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 21,
            ),
            tooltip: 'Refresh Feed',
            onPressed: () {
              setState(() => _displayLimit = 10);
              context.read<NoticeProvider>().fetchNotices(
                isTeacher: _isTeacher,
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<NoticeProvider>(
        builder: (context, provider, child) {
          final notices = provider.filteredNotices;
          final urgentNotices = provider.notices
              .where((n) => n.priority == 'URGENT' || n.category == 'URGENT')
              .toList();
          final displayedCount = math.min(_displayLimit, notices.length);
          final hasMore = _displayLimit < notices.length;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() => _displayLimit = 10);
              await provider.fetchNotices(isTeacher: _isTeacher);
            },
            color: AppColors.deepForest,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                // 1. Feed Scope Tabs (All / School / Global / My Posts)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          _buildTabButton(
                            label: 'All',
                            count: provider.notices.length,
                            tabKey: 'all',
                            activeTab: provider.activeTab,
                            icon: Icons.dynamic_feed_rounded,
                            onTap: () {
                              setState(() => _displayLimit = 10);
                              provider.setActiveTab('all');
                            },
                          ),
                          _buildTabButton(
                            label: 'School',
                            count: provider.schoolNoticesCount,
                            tabKey: 'school',
                            activeTab: provider.activeTab,
                            icon: Icons.school_rounded,
                            onTap: () {
                              setState(() => _displayLimit = 10);
                              provider.setActiveTab('school');
                            },
                          ),
                          _buildTabButton(
                            label: 'Global',
                            count: provider.globalNoticesCount,
                            tabKey: 'global',
                            activeTab: provider.activeTab,
                            icon: Icons.public_rounded,
                            onTap: () {
                              setState(() => _displayLimit = 10);
                              provider.setActiveTab('global');
                            },
                          ),
                          if (_isTeacher)
                            _buildTabButton(
                              label: 'Mine',
                              count: provider.myNoticesCount,
                              tabKey: 'my',
                              activeTab: provider.activeTab,
                              icon: Icons.person_pin_rounded,
                              onTap: () {
                                setState(() => _displayLimit = 10);
                                provider.setActiveTab('my');
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Expandable / Smooth Search Bar
                if (_isSearchVisible)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (val) {
                            setState(() => _displayLimit = 10);
                            provider.setSearchQuery(val);
                          },
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.deepForest,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search title, content or author...',
                            hintStyle: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _displayLimit = 10);
                                      provider.setSearchQuery('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 9,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // 3. Category Filter Chips (Horizontal compact bar)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      height: 28,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 5),
                        itemBuilder: (context, index) {
                          final item = _categories[index];
                          final label = item['label'] as String;
                          final icon = item['icon'] as IconData;
                          final isSelected = label == provider.selectedFilter;

                          return GestureDetector(
                            onTap: () {
                              setState(() => _displayLimit = 10);
                              provider.setFilter(label);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.deepForest
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.deepForest
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    icon,
                                    size: 12,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4.5),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.deepForest,
                                      fontSize: 11,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // 4. Urgent High-Priority Alert Banner
                if (urgentNotices.isNotEmpty && _showUrgentBanner)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 15,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/notice-details',
                                  arguments: urgentNotices.first.id,
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'URGENT BULLETIN',
                                        style: TextStyle(
                                          color: Color(0xFF991B1B),
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '• ${urgentNotices.first.timeAgo}',
                                        style: const TextStyle(
                                          color: Color(0xFFB91C1C),
                                          fontSize: 9.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    urgentNotices.first.title,
                                    style: const TextStyle(
                                      color: Color(0xFF7F1D1D),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _showUrgentBanner = false),
                            child: const Padding(
                              padding: EdgeInsets.all(3.0),
                              child: Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: Color(0xFF991B1B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // 5. Feed Cards List or Skeleton Loading
                if (!provider.hasFetched ||
                    (provider.isLoading && provider.notices.isEmpty))
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            const ShimmerLoading(child: NoticeCardSkeleton()),
                        childCount: 4,
                      ),
                    ),
                  )
                else if (notices.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(
                                Icons.campaign_outlined,
                                size: 26,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No announcements yet',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              provider.searchQuery.isNotEmpty
                                  ? 'No notices matching "${provider.searchQuery}"'
                                  : 'No notices posted under this category yet.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (_isTeacher && provider.canPublish) ...[
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const CreateNoticeScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Post First Announcement'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.deepForest,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 9,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                            TextButton.icon(
                              onPressed: () {
                                setState(() => _displayLimit = 10);
                                provider.fetchNotices(isTeacher: _isTeacher);
                              },
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 14,
                                color: AppColors.tealDark,
                              ),
                              label: const Text(
                                'Check for updates',
                                style: TextStyle(
                                  color: AppColors.tealDark,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final notice = notices[index];
                          return Padding(
                            key: ValueKey(notice.id),
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: NoticeCard(
                              key: ValueKey('card_${notice.id}'),
                              notice: notice,
                            ),
                          );
                        },
                        childCount: displayedCount,
                        addRepaintBoundaries: true,
                        addAutomaticKeepAlives: true,
                      ),
                    ),
                  ),

                  // Progressive infinite scroll pagination footer
                  if (hasMore)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Center(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _displayLimit = math.min(
                                  _displayLimit + 10,
                                  notices.length,
                                );
                              });
                            },
                            borderRadius: BorderRadius.circular(5),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Showing $displayedCount of ${notices.length} • Tap for more',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 70)),
              ],
            ),
          );
        },
      ),
      floatingActionButton:
          (_isTeacher && context.watch<NoticeProvider>().canPublish)
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateNoticeScreen()),
                );
              },
              backgroundColor: AppColors.deepForest,
              foregroundColor: Colors.white,
              elevation: 0,
              highlightElevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Post Notice',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.1,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildTabButton({
    required String label,
    required int count,
    required String tabKey,
    required String activeTab,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isSelected = activeTab == tabKey;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            border: isSelected
                ? Border.all(color: const Color(0xFFE2E8F0), width: 0.8)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 11.5,
                color: isSelected ? AppColors.deepForest : AppColors.textMuted,
              ),
              const SizedBox(width: 3.5),
              Flexible(
                child: Text(
                  count > 0 ? '$label ($count)' : label,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.deepForest
                        : AppColors.textMuted,
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
