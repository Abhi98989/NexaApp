import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../model/feedback_model.dart';
import '../../provider/feedback_provider.dart';
import 'feedback_thread_screen.dart';
import 'submit_student_remark_screen.dart';
import 'submit_teacher_rating_screen.dart';

class FeedbackListScreen extends StatefulWidget {
  final bool isTeacher;

  const FeedbackListScreen({super.key, this.isTeacher = false});

  @override
  State<FeedbackListScreen> createState() => _FeedbackListScreenState();
}

class _FeedbackListScreenState extends State<FeedbackListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedbackProvider>().loadFeedbacks(
        isTeacher: widget.isTeacher,
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<FeedbackModel> _filterList(List<FeedbackModel> list) {
    if (_selectedCategory == 'ALL') return list;
    return list.where((item) => item.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FeedbackProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Feedback & Compliments',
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
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
            ),
            onPressed: () => context.read<FeedbackProvider>().loadFeedbacks(
              isTeacher: widget.isTeacher,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: AppColors.deepForest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.black.withValues(alpha: 0.55),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  tabs: [
                    Tab(
                      text: widget.isTeacher
                          ? 'From Students'
                          : 'Remarks Received',
                    ),
                    const Tab(text: 'Sent by Me'),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.border),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _buildFilterChip('ALL', 'All'),
                const SizedBox(width: 8),
                _buildFilterChip('COMPLIMENT', 'Compliments', icon: Icons.star_rounded),
                const SizedBox(width: 8),
                _buildFilterChip('FEEDBACK', 'Feedback', icon: Icons.lightbulb_outline_rounded),
                const SizedBox(width: 8),
                _buildFilterChip('COMPLAINT', 'Complaints', icon: Icons.warning_amber_rounded),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.deepForest,
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildFeedbackList(
                        _filterList(provider.receivedFeedbacks),
                        isReceived: true,
                      ),
                      _buildFeedbackList(
                        _filterList(provider.sentFeedbacks),
                        isReceived: false,
                      ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: AppColors.deepForest,
        icon: const Icon(
          Icons.add_comment_rounded,
          color: Colors.white,
          size: 18,
        ),
        label: Text(
          widget.isTeacher ? 'Give Student Remark' : 'Give Compliment / Report',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        onPressed: () async {
          final provider = context.read<FeedbackProvider>();
          if (widget.isTeacher) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SubmitStudentRemarkScreen(),
              ),
            );
          } else {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SubmitTeacherRatingScreen(),
              ),
            );
          }
          provider.loadFeedbacks(isTeacher: widget.isTeacher);
        },
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, {IconData? icon}) {
    final isSelected = _selectedCategory == key;
    final fgColor = isSelected
        ? Colors.white
        : Colors.black.withValues(alpha: 0.7);
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppColors.deepForest : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: fgColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackList(
    List<FeedbackModel> list, {
    required bool isReceived,
  }) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.mark_chat_unread_outlined,
              size: 48,
              color: Colors.black.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 12),
            Text(
              isReceived
                  ? 'No feedback received yet'
                  : 'You haven\'t sent any feedback yet',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final fb = list[index];

        Color catBg;
        Color catFg;
        if (fb.category == 'COMPLIMENT') {
          catBg = const Color(0xFFECFDF5);
          catFg = AppColors.deepForest;
        } else if (fb.category == 'COMPLAINT') {
          catBg = Colors.red.shade50;
          catFg = Colors.red.shade700;
        } else {
          catBg = Colors.blue.shade50;
          catFg = Colors.blue.shade700;
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FeedbackThreadScreen(feedback: fb),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: catBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            fb.category,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: catFg,
                            ),
                          ),
                        ),
                        if (fb.rating != null && fb.rating! > 0) ...[
                          const SizedBox(width: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Colors.amber.shade700,
                              ),
                              Text(
                                '${fb.rating!.toInt()}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.amber.shade800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    Text(
                      DateFormat('MMM d').format(fb.createdAt),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  fb.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fb.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isReceived
                          ? 'From: ${fb.senderName}'
                          : 'To: ${fb.targetName ?? "Administration"}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black.withValues(alpha: 0.5),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 13,
                          color: Colors.black.withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${fb.repliesCount} replies',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
