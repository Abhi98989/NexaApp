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

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback? onDismissed;
  final VoidCallback? onLongPress;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    this.onDismissed,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final notif = notification;
    final isUnread = !notif.isRead;

    final content = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnread ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
          width: isUnread ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isUnread
                ? const Color(0xFF064E3B).withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Emerald Stripe on Unread Notifications
              if (isUnread) Container(width: 3.5, color: AppColors.deepForest),

              // Notification Content Area
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  onLongPress: onLongPress,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Facebook-Style Circular Profile Avatar with Bottom-Right Type Badge
                        _buildFacebookAvatar(context, notif),
                        const SizedBox(width: 12),

                        // Notification Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Title (Clean of emojis)
                              Text(
                                notif.cleanTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isUnread
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                  height: 1.25,
                                  letterSpacing: -0.15,
                                ),
                              ),
                              if (notif.message.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  notif.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    height: 1.35,
                                    color: Color(0xFF475569),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),

                              // Meta Row: Relative Time + Actor Type + Category
                              Row(
                                children: [
                                  Text(
                                    notif.timeAgo,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isUnread
                                          ? const Color(0xFF059669)
                                          : const Color(0xFF64748B),
                                      fontWeight: isUnread
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Text(
                                    '•',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  if (notif.actorRole ==
                                      UserRole.superAdmin) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: const Color(0xFFA7F3D0),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.verified_rounded,
                                            size: 10,
                                            color: Color(0xFF059669),
                                          ),
                                          SizedBox(width: 3),
                                          Text(
                                            'NexaEdu Official',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF065F46),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ] else ...[
                                    Text(
                                      notif.actorTypeLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color:
                                            notif.actorRole ==
                                                UserRole.schoolAdmin
                                            ? AppColors.deepForest
                                            : const Color(0xFF475569),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 5),
                                  const Text(
                                    '•',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    notif.categoryLabel,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              // Optional Image Thumbnail Preview
                              if (notif.imageUrl != null &&
                                  notif.imageUrl!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () {
                                    InAppImageViewer.show(
                                      context,
                                      title: notif.cleanTitle,
                                      fileUrl: notif.imageUrl!,
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      height: 72,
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
                                        fit: StackFit.expand,
                                        children: [
                                          CachedNetworkImage(
                                            imageUrl: notif.imageUrl!,
                                            fit: BoxFit.cover,
                                            memCacheWidth: 160,
                                            memCacheHeight: 160,
                                            fadeInDuration: const Duration(
                                              milliseconds: 150,
                                            ),
                                            placeholder: (context, url) =>
                                                Container(
                                                  color: const Color(
                                                    0xFFF8FAFC,
                                                  ),
                                                  child: const Center(
                                                    child: SizedBox(
                                                      width: 16,
                                                      height: 16,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: AppColors
                                                                .deepForest,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const SizedBox.shrink(),
                                          ),
                                          Positioned(
                                            bottom: 4,
                                            right: 4,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(
                                                  alpha: 0.65,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.zoom_in,
                                                    size: 11,
                                                    color: Colors.white,
                                                  ),
                                                  SizedBox(width: 3),
                                                  Text(
                                                    'Preview',
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w500,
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
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Trailing Unread Indicator & Options Trigger
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            if (isUnread)
                              Container(
                                margin: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 8,
                                ),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF059669),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF059669,
                                      ).withValues(alpha: 0.35),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            GestureDetector(
                              onTap: onLongPress ?? onTap,
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(
                                  Icons.more_horiz_rounded,
                                  size: 18,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (onDismissed == null) {
      return Padding(padding: const EdgeInsets.only(bottom: 6), child: content);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Dismissible(
        key: ValueKey(notif.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDismissed!(),
        background: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE11D48), // Crisp Alert Rose
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 18),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.delete_outline_rounded, color: Colors.white, size: 18),
            ],
          ),
        ),
        child: content,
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
        border: Border.all(color: AppColors.deepForest, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForest.withValues(alpha: 0.15),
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
            color: AppColors.deepForest,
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
