import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/in_app_image_viewer.dart';
import 'package:sikshya_nexa/features/profile/provider/profile_provider.dart';
import 'package:sikshya_nexa/features/profile/model/profile_model.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';
import '../../model/notification_model.dart';

class NotificationDetailSheet extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onPrimaryAction;
  final VoidCallback? onDelete;

  const NotificationDetailSheet({
    super.key,
    required this.notification,
    this.onPrimaryAction,
    this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    required NotificationModel notification,
    VoidCallback? onPrimaryAction,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NotificationDetailSheet(
        notification: notification,
        onPrimaryAction: onPrimaryAction,
        onDelete: onDelete,
      ),
    );
  }

  String get _actionLabel {
    final t = notification.type.toLowerCase();
    final relType = (notification.relatedEntityType ?? '').toLowerCase();
    final cleanT = notification.cleanTitle.toLowerCase();

    if (t.contains('feedback') ||
        relType.contains('feedback') ||
        cleanT.contains('teacher remark') ||
        cleanT.contains('feedback')) {
      return 'View Feedback';
    }
    if (t.contains('meeting') ||
        t.contains('live') ||
        relType.contains('meeting')) {
      return 'Open Meeting';
    }
    if (t.contains('notice') ||
        t.contains('announcement') ||
        relType.contains('notice')) {
      return 'View Notice';
    }
    if (t.contains('attendance') || relType.contains('attendance')) {
      return 'View Attendance';
    }
    if (t.contains('assignment') ||
        t.contains('homework') ||
        relType.contains('assignment') ||
        relType.contains('homework')) {
      return 'View Homework';
    }
    if (t.contains('fee') ||
        t.contains('finance') ||
        t.contains('invoice') ||
        t.contains('payment') ||
        relType.contains('fee')) {
      return 'View Fees';
    }
    if (t.contains('admit') || cleanT.contains('admit')) {
      return 'View Admit Card';
    }
    if (t.contains('result') || cleanT.contains('result')) {
      return 'View Results';
    }
    if (t.contains('exam') ||
        relType.contains('exam') ||
        cleanT.contains('exam')) {
      return 'View Exams';
    }
    if (t.contains('leave') || relType.contains('leave')) return 'View Leave';
    if (t.contains('library') ||
        t.contains('book') ||
        relType.contains('library')) {
      return 'View Library';
    }
    if (t.contains('timetable') ||
        t.contains('substitution') ||
        relType.contains('timetable') ||
        cleanT.contains('proxy duty')) {
      return 'View Timetable';
    }
    if (t.contains('gallery') ||
        relType.contains('gallery') ||
        cleanT.contains('album')) {
      return 'View Gallery';
    }
    if (t.contains('resource') || relType.contains('resource')) {
      return 'View Resources';
    }
    if (t.contains('chat') ||
        t.contains('message') ||
        relType.contains('chat')) {
      return 'Open Messages';
    }
    return 'Open Details';
  }

  @override
  Widget build(BuildContext context) {
    final notif = notification;
    final accent = notif.accentColor;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 8, bottom: 6),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Top Header: Facebook Avatar + Meta + Close
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
              child: Row(
                children: [
                  _buildFacebookAvatar(context, notif),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (notif.actorRole == UserRole.superAdmin) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: const Color(0xFFC7D2FE),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 10,
                                      color: Color(0xFF4F46E5),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      'NexaEdu Official',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: Color(0xFF4338CA),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                notif.categoryLabel.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          notif.formattedDateTime,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title (Clean of emojis)
                    Text(
                      notif.cleanTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.2,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Full Message Body
                    Text(
                      notif.message,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: Color(0xFF334155),
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    // High-Res Image Preview (if attached)
                    if (notif.imageUrl != null &&
                        notif.imageUrl!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: () {
                          InAppImageViewer.show(
                            context,
                            title: notif.title,
                            fileUrl: notif.imageUrl!,
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            constraints: const BoxConstraints(maxHeight: 240),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1,
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.loose,
                              alignment: Alignment.center,
                              children: [
                                CachedNetworkImage(
                                  imageUrl: notif.imageUrl!,
                                  fit: BoxFit.contain,
                                  memCacheWidth: 800,
                                  fadeInDuration: const Duration(
                                    milliseconds: 150,
                                  ),
                                  placeholder: (context, url) => Container(
                                    height: 160,
                                    color: const Color(0xFFF8FAFC),
                                    child: const Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.deepForest,
                                        ),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const SizedBox.shrink(),
                                ),
                                Positioned(
                                  bottom: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.7,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.fullscreen_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Full Image',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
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
                      ),
                    ],

                    // Reference Metadata (if available)
                    if (notif.relatedEntityType != null &&
                        notif.relatedEntityType!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 13,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Related: ${notif.relatedEntityType!.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            if (notif.relatedEntityId != null &&
                                notif.relatedEntityId!.isNotEmpty) ...[
                              const Spacer(),
                              Text(
                                '#${notif.relatedEntityId!.length > 8 ? notif.relatedEntityId!.substring(0, 8) : notif.relatedEntityId}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Bottom Actions Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  if (onDelete != null) ...[
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onDelete!();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE11D48),
                        side: const BorderSide(color: Color(0xFFFDA4AF)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (onPrimaryAction != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          onPrimaryAction!();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepForest,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: Text(
                          _actionLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF334155),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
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
    );
  }

  /// Facebook-style Circular Profile Avatar with Bottom-Right Type Badge
  Widget _buildFacebookAvatar(BuildContext context, NotificationModel notif) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Circular Profile / Avatar Base
          Positioned.fill(child: _buildAvatarImage(context, notif)),

          // Facebook-Style Semantic Badge in Bottom-Right Corner
          Positioned(
            bottom: -1,
            right: -1,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: notif.accentColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 2.5,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(notif.badgeIcon, size: 11, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage(BuildContext context, NotificationModel notif) {
    final resolvedUrl = NotificationModel.resolveUrl(notif.actorAvatarUrl);

    if (resolvedUrl.isNotEmpty) {
      if (resolvedUrl.startsWith('data:image/')) {
        try {
          final commaIndex = resolvedUrl.indexOf(',');
          if (commaIndex != -1) {
            final bytes = base64Decode(resolvedUrl.substring(commaIndex + 1));
            return ClipOval(
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                width: 44,
                height: 44,
                errorBuilder: (c, _, _) => _buildAvatarFallback(context, notif),
              ),
            );
          }
        } catch (_) {}
        return _buildAvatarFallback(context, notif);
      }

      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: resolvedUrl,
          fit: BoxFit.cover,
          memCacheWidth: 120,
          memCacheHeight: 120,
          fadeInDuration: const Duration(milliseconds: 150),
          placeholder: (c, _) => _buildAvatarFallback(context, notif),
          errorWidget: (c, _, _) => _buildAvatarFallback(context, notif),
        ),
      );
    }

    return _buildAvatarFallback(context, notif);
  }

  Widget _buildAvatarFallback(BuildContext context, NotificationModel notif) {
    // 1. If notification is from Super Admin / Platform:
    if (notif.actorRole == UserRole.superAdmin) {
      return _buildSuperAdminAvatar(notif);
    }

    // 2. If notification is from School Administration / Official Circular / Attendance / Fees:
    // Fall back to official School Logo from ProfileProvider if available
    if (notif.actorRole == UserRole.schoolAdmin ||
        notif.actorRole == UserRole.accountant) {
      try {
        final profileLogo = resolveNetworkUrl(
          Provider.of<ProfileProvider>(
            context,
            listen: false,
          ).profile?.institutionLogo,
        );
        if (profileLogo != null && profileLogo.isNotEmpty) {
          return ClipOval(
            child: CachedNetworkImage(
              imageUrl: profileLogo,
              fit: BoxFit.cover,
              memCacheWidth: 120,
              memCacheHeight: 120,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (c, _) => _buildInitialsAvatar(notif),
              errorWidget: (c, _, _) => _buildInitialsAvatar(notif),
            ),
          );
        }
      } catch (_) {}
    }

    // 3. Facebook-style initials avatar on rich role gradient (NO generic flat icon!)
    return _buildInitialsAvatar(notif);
  }

  Widget _buildSuperAdminAvatar(NotificationModel notif) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: const Color(0xFF4338CA), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4338CA).withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: ClipOval(
        child: Image.asset(
          'assets/logo/sikshanexa.png',
          fit: BoxFit.contain,
          errorBuilder: (c, _, _) => const Icon(
            Icons.verified_user_rounded,
            color: Color(0xFF4338CA),
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(NotificationModel notif) {
    if (notif.actorRole == UserRole.schoolAdmin) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF0D5C3A), Color(0xFF053B24)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D5C3A).withValues(alpha: 0.25),
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          notif.avatarInitials,
          style: const TextStyle(
            color: Color(0xFFFEF3C7),
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: notif.avatarGradient,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        notif.avatarInitials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
