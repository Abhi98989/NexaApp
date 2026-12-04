import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../network/t_http_helper.dart';
import '../../features/chat/model/chat_room_model.dart';

/// High-performance cached avatar with automatic URL sanitation and smooth initials fallback
class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String fallbackText;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;

  const AppAvatar({
    super.key,
    required this.imageUrl,
    required this.fallbackText,
    this.radius = 20,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = ChatRoomModel.sanitizeUrl(imageUrl);
    final initial = fallbackText.trim().isNotEmpty
        ? fallbackText.trim()[0].toUpperCase()
        : '?';

    final fallbackWidget = CircleAvatar(
      radius: radius,
      backgroundColor:
          backgroundColor ?? AppColors.deepForest.withValues(alpha: 0.15),
      child: Text(
        initial,
        style: TextStyle(
          color: textColor ?? AppColors.deepForest,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );

    if (cleanUrl == null || cleanUrl.isEmpty || !cleanUrl.startsWith('http')) {
      return fallbackWidget;
    }

    final memCacheSize = (radius * 5).clamp(60.0, 300.0).toInt();

    return CachedNetworkImage(
      imageUrl: cleanUrl,
      httpHeaders: THttpHelper.getAuthHeadersSync(cleanUrl),
      memCacheWidth: memCacheSize,
      memCacheHeight: memCacheSize,
      fadeInDuration: const Duration(milliseconds: 120),
      imageBuilder: (context, imageProvider) =>
          CircleAvatar(radius: radius, backgroundImage: imageProvider),
      placeholder: (context, url) => fallbackWidget,
      errorWidget: (context, url, error) => fallbackWidget,
    );
  }
}
