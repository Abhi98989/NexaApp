import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/utils/ui_helpers.dart';
import 'package:sikshya_nexa/core/widgets/app_avatar.dart';
import '../../model/notice_model.dart';
import '../../provider/notice_provider.dart';

class CommentsScreen extends StatefulWidget {
  final String noticeId;
  const CommentsScreen({super.key, required this.noticeId});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _replyingToAuthor;
  String? _replyingToCommentId;
  bool _isPosting = false;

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
    super.dispose();
  }

  Future<void> _handlePostComment() async {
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
      _focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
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
        title: Consumer<NoticeProvider>(
          builder: (context, provider, _) {
            NoticeModel? notice;
            try {
              notice = provider.notices.firstWhere(
                (n) => n.id == widget.noticeId,
              );
            } catch (_) {
              if (provider.notices.isNotEmpty) {
                notice = provider.notices.first;
              }
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discussion',
                  style: TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                Text(
                  '${notice?.commentCount ?? 0} comments recorded',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            );
          },
        ),
      ),
      body: Consumer<NoticeProvider>(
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

          return Column(
            children: [
              Expanded(
                child: comments.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 36,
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
                              'Share an inquiry or reply to this notice.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        itemCount: comments.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 18, color: AppColors.border),
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          final isChild =
                              comment.parentCommentId != null &&
                              comment.parentCommentId!.isNotEmpty;

                          return Padding(
                            padding: EdgeInsets.only(
                              left: isChild ? 28.0 : 0.0,
                            ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          if (comment
                                              .authorRole
                                              .isNotEmpty) ...[
                                            const SizedBox(width: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                            onTap: () {
                                              setState(() {
                                                _replyingToAuthor =
                                                    comment.authorName;
                                                _replyingToCommentId =
                                                    comment.id;
                                              });
                                              _focusNode.requestFocus();
                                            },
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
                                                      'Are you sure you want to remove this comment?',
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
                                    child: Icon(
                                      comment.isLiked
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: comment.isLiked
                                          ? const Color(0xFFE11D48)
                                          : const Color(0xFF94A3B8),
                                      size: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              // Replying Header Banner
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
                        onTap: () => setState(() {
                          _replyingToAuthor = null;
                          _replyingToCommentId = null;
                        }),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

              // Bottom Input Bar
              Container(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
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
                            onSubmitted: (_) => _handlePostComment(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 36,
                        width: 36,
                        child: IconButton(
                          onPressed: _isPosting ? null : _handlePostComment,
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
              ),
            ],
          );
        },
      ),
    );
  }
}
