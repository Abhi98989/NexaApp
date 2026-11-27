import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/utils/ui_helpers.dart';
import 'package:sikshya_nexa/core/widgets/app_avatar.dart';
import '../../model/comment_model.dart';
import '../../provider/notice_provider.dart';

class CommentsBottomSheet extends StatefulWidget {
  final String noticeId;

  const CommentsBottomSheet({super.key, required this.noticeId});

  static void show(BuildContext context, String noticeId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (ctx) => CommentsBottomSheet(noticeId: noticeId),
    );
  }

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  String? _replyingToAuthor;
  String? _replyingToCommentId;
  bool _isPosting = false;

  final List<String> _quickEmojis = ['👍', '❤️', '👏', '🙏', '🙌', '✅'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoticeProvider>().fetchComments(widget.noticeId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _insertEmoji(String emoji) {
    final text = _controller.text;
    final selection = _controller.selection;
    final newText = selection.baseOffset >= 0
        ? text.replaceRange(selection.start, selection.end, emoji)
        : '$text$emoji';
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset:
            (selection.baseOffset >= 0 ? selection.start : text.length) +
            emoji.length,
      ),
    );
    _focusNode.requestFocus();
  }

  Future<void> _handlePost() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isPosting) return;

    setState(() => _isPosting = true);

    final success = await context.read<NoticeProvider>().postComment(
      widget.noticeId,
      text,
      parentCommentId: _replyingToCommentId,
    );
    if (!mounted) return;

    setState(() => _isPosting = false);

    if (success) {
      _controller.clear();
      setState(() {
        _replyingToAuthor = null;
        _replyingToCommentId = null;
      });
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _startReply(CommentModel comment) {
    setState(() {
      _replyingToAuthor = comment.authorName;
      _replyingToCommentId = comment.id;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingToAuthor = null;
      _replyingToCommentId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.80,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            children: [
              // 1. Drag Handle
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // 2. Header
              Consumer<NoticeProvider>(
                builder: (context, provider, _) {
                  final comments = provider.getCommentsFor(widget.noticeId);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 8, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Discussion',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${comments.length}',
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 19,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const Divider(height: 1, color: AppColors.border),

              // 3. Comments Stream
              Expanded(
                child: Consumer<NoticeProvider>(
                  builder: (context, provider, child) {
                    final comments = provider.getCommentsFor(widget.noticeId);

                    if (provider.isCommentsLoading && comments.isEmpty) {
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.deepForest,
                            strokeWidth: 1.5,
                          ),
                        ),
                      );
                    }

                    if (comments.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 34,
                              color: Color(0xFFCBD5E1),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No comments yet',
                              style: TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Share an update, reply, or ask a question.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      itemCount: comments.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 16, color: AppColors.border),
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        final isChild =
                            comment.parentCommentId != null &&
                            comment.parentCommentId!.isNotEmpty;

                        return Padding(
                          padding: EdgeInsets.only(left: isChild ? 28.0 : 0.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppAvatar(
                                imageUrl: comment.authorAvatarUrl,
                                fallbackText: comment.authorName,
                                radius: 14,
                                fontSize: 10,
                              ),
                              const SizedBox(width: 9),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          comment.authorName,
                                          style: const TextStyle(
                                            color: AppColors.deepForest,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (comment.authorRole.isNotEmpty) ...[
                                          const SizedBox(width: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius:
                                                  BorderRadius.circular(3),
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
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2.5),
                                    Text(
                                      comment.content,
                                      style: const TextStyle(
                                        color: Color(0xFF1E293B),
                                        fontSize: 12.5,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _startReply(comment),
                                          child: const Text(
                                            'Reply',
                                            style: TextStyle(
                                              color: AppColors.tealDark,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (comment.isMine) ...[
                                          const SizedBox(width: 14),
                                          GestureDetector(
                                            onTap: () {
                                              UiHelpers.showConfirmationDialog(
                                                context,
                                                title: 'Delete Comment?',
                                                content:
                                                    'Are you sure you want to delete your comment?',
                                                confirmLabel: 'Delete',
                                                isDangerous: true,
                                                onConfirm: () {
                                                  context
                                                      .read<NoticeProvider>()
                                                      .deleteComment(
                                                        widget.noticeId,
                                                        comment.id,
                                                      );
                                                },
                                              );
                                            },
                                            child: const Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: Color(0xFFDC2626),
                                                fontSize: 11,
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

                              // Like Button with Counter
                              InkWell(
                                onTap: () {
                                  context
                                      .read<NoticeProvider>()
                                      .toggleCommentLike(
                                        widget.noticeId,
                                        comment.id,
                                      );
                                },
                                borderRadius: BorderRadius.circular(4),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        comment.isLiked
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        color: comment.isLiked
                                            ? const Color(0xFFE11D48)
                                            : const Color(0xFF94A3B8),
                                        size: 15,
                                      ),
                                      if (comment.likeCount > 0)
                                        Text(
                                          '${comment.likeCount}',
                                          style: TextStyle(
                                            color: comment.isLiked
                                                ? const Color(0xFFE11D48)
                                                : const Color(0xFF94A3B8),
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                          ),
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
                  },
                ),
              ),

              // 4. Replying Banner (if active)
              if (_replyingToAuthor != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.reply_rounded,
                        size: 14,
                        color: AppColors.tealDark,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Replying to @$_replyingToAuthor',
                        style: const TextStyle(
                          color: AppColors.tealDark,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _cancelReply,
                        child: const Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

              // 5. Quick Emoji Chips Bar
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickEmojis.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final emoji = _quickEmojis[i];
                    return GestureDetector(
                      onTap: () => _insertEmoji(emoji),
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 6. Comment Input Bar
              Container(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          minLines: 1,
                          maxLines: 3,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.deepForest,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Add a comment or reply...',
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 36,
                      width: 36,
                      child: IconButton(
                        onPressed: _isPosting ? null : _handlePost,
                        icon: _isPosting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: AppColors.deepForest,
                                ),
                              )
                            : const Icon(
                                Icons.send_rounded,
                                size: 17,
                                color: AppColors.deepForest,
                              ),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
