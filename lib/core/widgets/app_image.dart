import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../features/chat/model/chat_room_model.dart';
import '../constants/app_colors.dart';
import '../network/t_http_helper.dart';

/// Centralized high-performance network image widget that automatically limits
/// memory cache dimensions to prevent raster-thread frame drops and memory spikes.
class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Color? backgroundColor;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.memCacheWidth,
    this.memCacheHeight,
    this.placeholder,
    this.errorWidget,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = ChatRoomModel.sanitizeUrl(imageUrl);

    // Compute optimal memory cache bounds if not explicitly provided
    // Avatars/thumbnails are small; banners rarely need > 800px wide decoding in RAM
    final targetMemWidth =
        memCacheWidth ??
        (width != null && width! > 0
            ? (width! * 2.5).clamp(100.0, 1080.0).toInt()
            : 800);

    final targetMemHeight =
        memCacheHeight ??
        (height != null && height! > 0
            ? (height! * 2.5).clamp(100.0, 1920.0).toInt()
            : null);

    final defaultPlaceholder = Container(
      width: width,
      height: height,
      color: backgroundColor ?? const Color(0xFFF8FAFC),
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
    );

    final defaultError = Container(
      width: width,
      height: height,
      color: backgroundColor ?? const Color(0xFFF8FAFC),
      child: Icon(
        Icons.broken_image_rounded,
        color: AppColors.textSecondary.withValues(alpha: 0.5),
        size: width != null && width! < 40 ? 18 : 26,
      ),
    );

    if (cleanUrl == null || cleanUrl.isEmpty || !cleanUrl.startsWith('http')) {
      return defaultError;
    }

    Widget image = CachedNetworkImage(
      imageUrl: cleanUrl,
      httpHeaders: THttpHelper.getAuthHeadersSync(cleanUrl),
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: targetMemWidth,
      memCacheHeight: targetMemHeight,
      fadeInDuration: const Duration(milliseconds: 150),
      fadeOutDuration: const Duration(milliseconds: 150),
      placeholder: (context, url) => placeholder ?? defaultPlaceholder,
      errorWidget: (context, url, error) => errorWidget ?? defaultError,
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }
}

/// Bounded thumbnail widget with standard downsampling
class AppThumbnail extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final double borderRadius;
  final BoxFit fit;

  const AppThumbnail({
    super.key,
    required this.imageUrl,
    this.size = 56,
    this.borderRadius = 8,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return AppNetworkImage(
      imageUrl: imageUrl,
      width: size,
      height: size,
      fit: fit,
      memCacheWidth: (size * 2.5).toInt(),
      memCacheHeight: (size * 2.5).toInt(),
      borderRadius: BorderRadius.circular(borderRadius),
    );
  }
}
