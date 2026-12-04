import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_avatar.dart';
import '../../model/comment_model.dart';
import '../../provider/notice_provider.dart';
import '../widgets/notice_card.dart';
import '../widgets/share_notice_bottom_sheet.dart';

class NoticeDetailsScreen extends StatefulWidget {
  final String noticeId;

  const NoticeDetailsScreen({super.key, required this.noticeId});

  @override
  State<NoticeDetailsScreen> createState() => _NoticeDetailsScreenState();
}

class _NoticeDetailsScreenState extends State<NoticeDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  String? _replyingToAuthor;
  String? _replyingToCommentId;
  bool _isPostingComment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoticeProvider>().fetchComments(widget.noticeId);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handlePostComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _isPostingComment) return;

    setState(() => _isPostingComment = true);
    final success = await context.read<NoticeProvider>().postComment(
      widget.noticeId,
      text,
      parentCommentId: _replyingToCommentId,
    );
    if (!mounted) return;
    setState(() => _isPostingComment = false);

    if (success) {
      _commentController.clear();
      setState(() {
        _replyingToAuthor = null;
        _replyingToCommentId = null;
      });
      _commentFocusNode.unfocus();
    }
  }

  void _startReply(CommentModel comment) {
    setState(() {
      _replyingToAuthor = comment.authorName;
      _replyingToCommentId = comment.id;
    });
    _commentFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NoticeProvider>(
      builder: (context, provider, _) {
        final notice = provider.notices
            .where((n) => n.id == widget.noticeId)
            .firstOrNull;

        if (notice == null) {
          return Scaffold(
            backgroundColor: AppColors.white,
            appBar: AppBar(
              backgroundColor: AppColors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 17,
                  color: AppColors.deepForest,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                'Notice Details',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
            body: const Center(
              child: Text(
                'Announcement not found or removed.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          );
        }

        final comments = provider.getCommentsFor(widget.noticeId);

        return Scaffold(
          backgroundColor: AppColors.cream,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            scrolledUnderElevation: 1,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: AppColors.deepForest,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              notice.title,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                icon: Icon(
                  notice.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: notice.isSaved
                      ? AppColors.deepForest
                      : AppColors.textMuted,
                  size: 20,
                ),
                tooltip: notice.isSaved ? 'Bookmarked' : 'Save Notice',
                onPressed: () {
                  provider.toggleSave(notice.id);
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.share_outlined,
                  color: AppColors.deepForest,
                  size: 19,
                ),
                tooltip: 'Share',
                onPressed: () {
                  ShareNoticeBottomSheet.show(context, notice);
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Hero Notice Card Content
                      Container(
                        color: AppColors.white,
                        child: NoticeCard(notice: notice, isDetailView: true),
                      ),
                      const SizedBox(height: 8),

                      // 2. Academic Schedule & Audience Specs (if available)
                      if (notice.eventDate != null ||
                          notice.reopenDate != null ||
                          notice.targetAudience != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Schedule & Target Scope',
                                style: TextStyle(
                                  color: AppColors.deepForest,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (notice.eventDate != null &&
                                  notice.eventDate!.isNotEmpty)
                                _buildSpecRow(
                                  Icons.calendar_month_rounded,
                                  'Event Date / Schedule',
                                  notice.eventDate!,
                                  const Color(0xFFD97706),
                                ),
                              if (notice.reopenDate != null &&
                                  notice.reopenDate!.isNotEmpty)
                                _buildSpecRow(
                                  Icons.event_repeat_rounded,
                                  'School Reopening',
                                  notice.reopenDate!,
                                  const Color(0xFF059669),
                                ),
                              if (notice.targetAudience != null &&
                                  notice.targetAudience!.isNotEmpty)
                                _buildSpecRow(
                                  Icons.groups_rounded,
                                  'Audience Scope',
                                  notice.targetAudience!,
                                  const Color(0xFF4F46E5),
                                ),
                            ],
                          ),
                        ),

                      // 3. Discussion & Comments Stream
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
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
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.forum_outlined,
                                      size: 15,
                                      color: AppColors.deepForest,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Discussion (${comments.length})',
                                      style: const TextStyle(
                                        color: AppColors.deepForest,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                if (comments.isNotEmpty)
                                  Text(
                                    '${notice.reactionCount} reactions',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                            const Divider(height: 16, color: AppColors.border),

                            if (provider.isCommentsLoading && comments.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                ),
                              )
                            else if (comments.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                child: Center(
                                  child: Column(
                                    children: const [
                                      Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 24,
                                        color: AppColors.textMuted,
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        'No comments yet',
                                        style: TextStyle(
                                          color: AppColors.deepForest,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Be the first to reply or ask a question.',
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: comments.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: 14,
                                  color: AppColors.border,
                                ),
                                itemBuilder: (context, index) {
                                  final comment = comments[index];
                                  return _buildCommentItem(comment, notice.id);
                                },
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // 4. Fixed Bottom Comment Input Bar
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                padding: EdgeInsets.fromLTRB(
                  12,
                  6,
                  12,
                  MediaQuery.of(context).viewInsets.bottom > 0 ? 8 : 12,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_replyingToAuthor != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.reply_rounded,
                                size: 13,
                                color: AppColors.tealDark,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Replying to @$_replyingToAuthor',
                                style: const TextStyle(
                                  color: AppColors.tealDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => setState(() {
                                  _replyingToAuthor = null;
                                  _replyingToCommentId = null;
                                }),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 14,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 42),
                              alignment: Alignment.centerLeft,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: TextField(
                                controller: _commentController,
                                focusNode: _commentFocusNode,
                                minLines: 1,
                                maxLines: 3,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.35,
                                  color: Color(0xFF0F172A),
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Add a comment or reply...',
                                  hintStyle: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 13,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 42,
                            width: 42,
                            child: IconButton(
                              onPressed: _isPostingComment
                                  ? null
                                  : _handlePostComment,
                              padding: EdgeInsets.zero,
                              icon: _isPostingComment
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.send_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.deepForest,
                                disabledBackgroundColor: AppColors.deepForest
                                    .withValues(alpha: 0.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpecRow(
    IconData icon,
    String label,
    String value,
    Color accentColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(CommentModel comment, String noticeId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AppAvatar(
              imageUrl: comment.authorAvatarUrl,
              fallbackText: comment.authorName,
              radius: 12,
              fontSize: 9.5,
            ),
            const SizedBox(width: 7),
            Text(
              comment.authorName,
              style: const TextStyle(
                color: AppColors.deepForest,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (comment.authorRole.isNotEmpty) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  comment.authorRole,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const Spacer(),
            Text(
              comment.timeAgo,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 31, top: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                comment.content,
                style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _startReply(comment),
                    child: const Text(
                      'Reply',
                      style: TextStyle(
                        color: AppColors.tealDark,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (comment.isMine) ...[
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        context.read<NoticeProvider>().deleteComment(
                          noticeId,
                          comment.id,
                        );
                      },
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
