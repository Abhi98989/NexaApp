import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/utils/ui_helpers.dart';
import 'package:sikshya_nexa/core/widgets/app_avatar.dart';
import 'package:sikshya_nexa/core/widgets/in_app_image_viewer.dart';
import 'package:sikshya_nexa/features/auth/provider/auth_provider.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';
import '../../model/notice_model.dart';
import '../../provider/notice_provider.dart';
import '../screens/create_notice_screen.dart';
import 'comments_bottom_sheet.dart';
import 'share_notice_bottom_sheet.dart';

class NoticeCard extends StatefulWidget {
  final NoticeModel notice;
  final bool isDetailView;

  const NoticeCard({
    super.key,
    required this.notice,
    this.isDetailView = false,
  });

  @override
  State<NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends State<NoticeCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String _resolveUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('/')) return '${ApiEndpoints.origin}$url';
    return '${ApiEndpoints.origin}/$url';
  }

  Color _getCategoryColor(String category) {
    switch (category.toUpperCase().replaceAll(' ', '_')) {
      case 'URGENT':
        return const Color(0xFFDC2626);
      case 'EVENT':
        return const Color(0xFFD97706);
      case 'MEETING':
        return const Color(0xFF4F46E5);
      case 'EXAM':
      case 'ACADEMIC':
        return const Color(0xFF2563EB);
      case 'HOLIDAY':
        return const Color(0xFF059669);
      case 'CLASS_UPDATE':
      case 'CLASS':
        return const Color(0xFF7C3AED);
      case 'GENERAL':
      case 'OFFICIAL':
      default:
        return const Color(0xFF475569);
    }
  }

  String _formatCategoryLabel(String category) {
    switch (category.toUpperCase().replaceAll(' ', '_')) {
      case 'CLASS_UPDATE':
      case 'CLASS':
        return 'Class Update';
      case 'EVENT':
        return 'Event';
      case 'MEETING':
        return 'Meeting';
      case 'EXAM':
        return 'Exam';
      case 'HOLIDAY':
        return 'Holiday';
      case 'URGENT':
        return 'Urgent';
      case 'GENERAL':
      default:
        return 'General';
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final notice = widget.notice;
    final isDetailView = widget.isDetailView;
    final catColor = _getCategoryColor(notice.category);
    final catLabel = _formatCategoryLabel(notice.category);
    final resolvedImg = _resolveUrl(notice.imageUrl);

    final auth = context.read<AuthProvider>();
    final role = UserRole.fromString(auth.roleCode);
    final canPublish = context.watch<NoticeProvider>().canPublish;
    final canManage =
        (notice.isMine && canPublish) || role == UserRole.superAdmin;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(isDetailView ? 0 : 8),
          border: isDetailView
              ? null
              : Border.all(color: AppColors.border, width: 1),
        ),
        padding: EdgeInsets.all(isDetailView ? 16 : 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Author Header & Scope Metadata
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppAvatar(
                  imageUrl: _resolveUrl(notice.authorAvatarUrl),
                  fallbackText: notice.authorName,
                  radius: 17,
                  fontSize: 11.5,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              notice.authorName,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (notice.isAuthorVerified) ...[
                            const SizedBox(width: 3.5),
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.tealDark,
                              size: 13.5,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 1.5),
                      Row(
                        children: [
                          if (notice.authorRole.isNotEmpty) ...[
                            Text(
                              notice.authorRole,
                              style: const TextStyle(
                                color: AppColors.tealDark,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Text(
                              ' • ',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                          Text(
                            notice.timeAgo,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Category & Public/Urgent Badges
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (notice.isPublic) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5.5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Text(
                          'Public',
                          style: TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: catColor.withValues(alpha: 0.25),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        catLabel,
                        style: TextStyle(
                          color: catColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                    if (notice.priority == 'URGENT' || notice.isPinned) ...[
                      const SizedBox(width: 4),
                      Icon(
                        notice.priority == 'URGENT'
                            ? Icons.error_outline_rounded
                            : Icons.push_pin_rounded,
                        color: notice.priority == 'URGENT'
                            ? const Color(0xFFDC2626)
                            : AppColors.tealDark,
                        size: 14,
                      ),
                    ],
                    if (canManage) ...[
                      const SizedBox(width: 2),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert_rounded,
                          color: Color(0xFF94A3B8),
                          size: 17,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onSelected: (val) {
                          if (val == 'edit') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CreateNoticeScreen(editNotice: notice),
                              ),
                            );
                          } else if (val == 'delete') {
                            UiHelpers.showConfirmationDialog(
                              context,
                              title: 'Delete Notice?',
                              content:
                                  'Are you sure you want to delete "${notice.title}"? This cannot be undone.',
                              confirmLabel: 'Delete',
                              isDangerous: true,
                              onConfirm: () {
                                context.read<NoticeProvider>().deleteNotice(
                                  notice.id,
                                );
                              },
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFF0F172A),
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Edit Notice',
                                  style: TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  color: Color(0xFFDC2626),
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Delete Notice',
                                  style: TextStyle(
                                    color: Color(0xFFDC2626),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 2. Main Notice Content (Title, Subheading, Description)
            GestureDetector(
              onTap: () {
                if (!isDetailView) {
                  Navigator.pushNamed(
                    context,
                    '/notice-details',
                    arguments: notice.id,
                  );
                }
              },
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notice.title,
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: isDetailView ? 16.5 : 14.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.25,
                      height: 1.3,
                    ),
                  ),
                  if (notice.subheading != null &&
                      notice.subheading!.trim().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      notice.subheading!.trim(),
                      style: const TextStyle(
                        color: AppColors.tealDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    notice.description,
                    style: const TextStyle(
                      color: Color(0xFF334155),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                    maxLines: isDetailView ? null : 3,
                    overflow: isDetailView ? null : TextOverflow.ellipsis,
                  ),

                  // Image Attachment Preview
                  if (resolvedImg.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        InAppImageViewer.show(
                          context,
                          title: notice.title,
                          fileUrl: resolvedImg,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          maxHeight: isDetailView ? 420 : 300,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CachedNetworkImage(
                              imageUrl: resolvedImg,
                              httpHeaders: THttpHelper.getAuthHeadersSync(
                                resolvedImg,
                              ),
                              width: double.infinity,
                              memCacheWidth: 1080,
                              fadeInDuration: const Duration(milliseconds: 150),
                              fit: BoxFit.contain,
                              placeholder: (context, url) => Container(
                                width: double.infinity,
                                height: isDetailView ? 220 : 165,
                                color: const Color(0xFFF8FAFC),
                                child: const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: AppColors.tealDark,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  const SizedBox.shrink(),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.fullscreen_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      'View Image',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Document / PDF Attachment Banner
                  if (notice.pdfName != null ||
                      (notice.attachmentUrl != null &&
                          notice.attachmentUrl!.isNotEmpty)) ...[
                    const SizedBox(height: 9),
                    InkWell(
                      onTap: () {
                        final attachUrl = _resolveUrl(notice.attachmentUrl);
                        if (attachUrl.isNotEmpty) {
                          UiHelpers.viewFileUrl(attachUrl, context: context);
                        }
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFDC2626,
                                ).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.description_rounded,
                                color: Color(0xFFDC2626),
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notice.pdfName ?? 'Attached Document',
                                    style: const TextStyle(
                                      color: AppColors.deepForest,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 1),
                                  const Text(
                                    'PDF / Document • Tap to open preview',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.download_rounded,
                                color: AppColors.deepForest,
                                size: 18,
                              ),
                              tooltip: 'Download File',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                final attachUrl = _resolveUrl(
                                  notice.attachmentUrl,
                                );
                                if (attachUrl.isNotEmpty) {
                                  UiHelpers.downloadFileUrl(
                                    attachUrl,
                                    context: context,
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 9),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 3),

            // 3. Actions Footer: Reactions, Comments, Share, Bookmark
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildActionItem(
                  icon: notice.isReacted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: '${notice.reactionCount}',
                  color: notice.isReacted
                      ? const Color(0xFFE11D48)
                      : AppColors.textMuted,
                  onTap: () {
                    context.read<NoticeProvider>().toggleReact(notice.id);
                  },
                ),
                _buildActionItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: '${notice.commentCount}',
                  color: AppColors.textMuted,
                  onTap: () {
                    if (isDetailView) {
                      // Handled on details screen
                    } else {
                      CommentsBottomSheet.show(context, notice.id);
                    }
                  },
                ),
                _buildActionItem(
                  icon: Icons.share_outlined,
                  label: '${notice.shareCount}',
                  color: AppColors.textMuted,
                  onTap: () {
                    ShareNoticeBottomSheet.show(context, notice);
                  },
                ),
                IconButton(
                  icon: Icon(
                    notice.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: notice.isSaved
                        ? AppColors.deepForest
                        : AppColors.textMuted,
                    size: 18,
                  ),
                  tooltip: notice.isSaved
                      ? 'Remove Bookmark'
                      : 'Bookmark Notice',
                  onPressed: () {
                    context.read<NoticeProvider>().toggleSave(notice.id);
                  },
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
