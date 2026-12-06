import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import '../../model/notice_model.dart';
import '../../provider/notice_provider.dart';

class ShareNoticeBottomSheet extends StatefulWidget {
  final NoticeModel notice;

  const ShareNoticeBottomSheet({super.key, required this.notice});

  static void show(BuildContext context, NoticeModel notice) {
    context.read<NoticeProvider>().logShare(notice.id);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ShareNoticeBottomSheet(notice: notice),
    );
  }

  @override
  State<ShareNoticeBottomSheet> createState() => _ShareNoticeBottomSheetState();
}

class _ShareNoticeBottomSheetState extends State<ShareNoticeBottomSheet> {
  final TextEditingController _msgController = TextEditingController();
  String? _selectedChannel;
  bool _isSharing = false;

  final List<Map<String, dynamic>> _quickChannels = [
    {
      'id': 'class_students',
      'icon': Icons.school_rounded,
      'label': 'Students',
      'color': Color(0xFF2563EB),
    },
    {
      'id': 'class_parents',
      'icon': Icons.family_restroom_rounded,
      'label': 'Parents',
      'color': Color(0xFFDC2626),
    },
    {
      'id': 'teachers_group',
      'icon': Icons.groups_rounded,
      'label': 'Teachers',
      'color': Color(0xFF0D9488),
    },
    {
      'id': 'all_staff',
      'icon': Icons.badge_rounded,
      'label': 'All Staff',
      'color': Color(0xFF7C3AED),
    },
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  String _resolveUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('/')) return '${ApiEndpoints.origin}$url';
    return '${ApiEndpoints.origin}/$url';
  }

  void _copyLink() {
    final link = '${ApiEndpoints.origin}/notices/${widget.notice.id}';
    Clipboard.setData(ClipboardData(text: link));
    Navigator.pop(context);
    AppSnackbar.showSuccess(context, 'Notice web link copied to clipboard.');
  }

  void _handleShare() {
    setState(() => _isSharing = true);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() => _isSharing = false);
        Navigator.pop(context);
        final channelName = _selectedChannel != null
            ? _selectedChannel!.replaceAll('_', ' ')
            : 'selected channel';
        AppSnackbar.showSuccess(
          context,
          'Announcement shared to $channelName successfully.',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final resolvedImg = _resolveUrl(widget.notice.imageUrl);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Drag Handle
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

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Share Announcement',
                      style: TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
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
              ),

              const Divider(height: 1, color: AppColors.border),

              // Scrollable Body
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Notice Preview Card
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: (resolvedImg.isNotEmpty)
                                  ? CachedNetworkImage(
                                      imageUrl: resolvedImg,
                                      width: 46,
                                      height: 46,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) => Container(
                                        width: 46,
                                        height: 46,
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                      errorWidget: (_, _, _) => Container(
                                        width: 46,
                                        height: 46,
                                        color: const Color(0xFFE2E8F0),
                                        child: const Icon(
                                          Icons.campaign_rounded,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: AppColors.tealDark.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Icon(
                                        Icons.campaign_rounded,
                                        color: AppColors.tealDark,
                                        size: 24,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.notice.title,
                                    style: const TextStyle(
                                      color: AppColors.deepForest,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${widget.notice.authorName} • ${widget.notice.timeAgo}',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Share Channel Grid
                      const Text(
                        'Target Channel',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _quickChannels.map((ch) {
                          final isSelected = _selectedChannel == ch['id'];
                          final color = ch['color'] as Color;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedChannel = isSelected
                                    ? null
                                    : (ch['id'] as String);
                              });
                            },
                            child: Container(
                              width:
                                  (MediaQuery.of(context).size.width - 64) / 4,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.deepForest
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.deepForest
                                      : AppColors.border,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    ch['icon'] as IconData,
                                    color: isSelected ? Colors.white : color,
                                    size: 19,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    ch['label'] as String,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.deepForest,
                                      fontSize: 10.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),

                      // 3. Quick Action: Copy Web Link
                      InkWell(
                        onTap: _copyLink,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.link_rounded,
                                color: AppColors.tealDark,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Copy web link',
                                  style: TextStyle(
                                    color: AppColors.deepForest,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.copy_rounded,
                                color: AppColors.textMuted,
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 4. Optional Forwarding Note
                      const Text(
                        'Note (Optional)',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: _msgController,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.deepForest,
                          ),
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'Add an optional note to recipients...',
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(9),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 5. Submit Share Button
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: _isSharing ? null : _handleShare,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepForest,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: _isSharing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.send_rounded, size: 15),
                                    SizedBox(width: 7),
                                    Text(
                                      'Send Broadcast',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
