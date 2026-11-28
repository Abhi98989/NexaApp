import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/in_app_image_viewer.dart';
import '../../../chat/model/chat_room_model.dart';

class ProfileSectionGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const ProfileSectionGroup({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 11,
                decoration: BoxDecoration(
                  color: AppColors.deepForest,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.deepForest.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: children.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < children.length; i++) ...[
                        children[i],
                        if (i < children.length - 1)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFFF1F5F9),
                            indent: 14,
                            endIndent: 14,
                          ),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final bool isPhone;
  final VoidCallback? onTap;
  final VoidCallback? onCopy;

  const ProfileInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.isPhone = false,
    this.onTap,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final display = value.trim().isEmpty ? '—' : value.trim();
    final effectiveAction = onTap ?? onCopy;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: effectiveAction,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: AppColors.deepForest.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        display,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color:
                              valueColor ??
                              (onTap != null
                                  ? AppColors.deepForest
                                  : const Color(0xFF0F172A)),
                        ),
                      ),
                    ),
                    if (onTap != null) ...[
                      const SizedBox(width: 5),
                      Icon(
                        isPhone
                            ? Icons.phone_forwarded_outlined
                            : Icons.open_in_new_rounded,
                        size: 13,
                        color: AppColors.deepForest,
                      ),
                    ] else if (onCopy != null) ...[
                      const SizedBox(width: 5),
                      Icon(
                        Icons.copy_rounded,
                        size: 13,
                        color: AppColors.deepForest.withValues(alpha: 0.55),
                      ),
                    ],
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

class ProfilePillBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final Color? backgroundColor;

  const ProfilePillBadge({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.deepForest,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:
            backgroundColor ?? AppColors.deepForest.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11.5, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileQuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  const ProfileQuickAction({
    super.key,
    required this.icon,
    required this.label,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fgColor = enabled ? AppColors.deepForest : const Color(0xFF94A3B8);

    return Material(
      color: enabled ? Colors.white : const Color(0xFFF8FAFC),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: enabled
              ? AppColors.deepForest.withValues(alpha: 0.22)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14, color: fgColor),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: fgColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileStatItem {
  final String label;
  final String value;
  final Color? valueColor;

  const ProfileStatItem({
    required this.label,
    required this.value,
    this.valueColor,
  });
}

class ProfileStatGrid extends StatelessWidget {
  final List<List<ProfileStatItem>> rows;

  const ProfileStatGrid({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int r = 0; r < rows.length; r++) ...[
            IntrinsicHeight(
              child: Row(
                children: [
                  for (int c = 0; c < rows[r].length; c++) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 6,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              rows[r][c].value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color:
                                    rows[r][c].valueColor ??
                                    AppColors.deepForest,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rows[r][c].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (c < rows[r].length - 1)
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: Color(0xFFF1F5F9),
                      ),
                  ],
                ],
              ),
            ),
            if (r < rows.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF1F5F9),
              ),
          ],
        ],
      ),
    );
  }
}

String? resolvePreviewablePhotoUrl(String? imageUrl) {
  final resolved = ApiEndpoints.resolveUrl(imageUrl);
  final cleanUrl = ChatRoomModel.sanitizeUrl(
    resolved.isNotEmpty ? resolved : imageUrl,
  );
  if (cleanUrl == null || cleanUrl.isEmpty || !cleanUrl.startsWith('http')) {
    return null;
  }
  return cleanUrl;
}

void openProfilePhotoFullscreen(
  BuildContext context, {
  required String? imageUrl,
  required String title,
}) {
  final cleanUrl = resolvePreviewablePhotoUrl(imageUrl);
  if (cleanUrl == null) return;
  InAppImageViewer.show(context, title: title, fileUrl: cleanUrl);
}
