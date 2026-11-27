import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import '../constants/app_colors.dart';
import '../utils/ui_helpers.dart';
import 'app_snackbar.dart';

class InAppImageViewer extends StatefulWidget {
  final String title;
  final String fileUrl;
  final Uint8List? imageBytes;
  final String? localFilePath;

  const InAppImageViewer({
    super.key,
    required this.title,
    required this.fileUrl,
    this.imageBytes,
    this.localFilePath,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String fileUrl,
    Uint8List? imageBytes,
    String? localFilePath,
  }) {
    return Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.92),
        pageBuilder: (ctx, anim1, anim2) => InAppImageViewer(
          title: title,
          fileUrl: fileUrl,
          imageBytes: imageBytes,
          localFilePath: localFilePath,
        ),
        transitionsBuilder: (ctx, anim, secondaryAnim, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  State<InAppImageViewer> createState() => _InAppImageViewerState();
}

class _InAppImageViewerState extends State<InAppImageViewer>
    with SingleTickerProviderStateMixin {
  late TransformationController _transformationController;
  TapDownDetails? _doubleTapDetails;
  bool _isDownloading = false;
  double _currentScale = 1.0;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _transformationController.addListener(_onTransformationChanged);
  }

  void _onTransformationChanged() {
    final scale = _transformationController.value.getMaxScaleOnAxis();
    if ((scale - _currentScale).abs() > 0.05) {
      setState(() {
        _currentScale = scale;
      });
    }
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else if (_doubleTapDetails != null) {
      final position = _doubleTapDetails!.localPosition;
      final matrix = Matrix4.identity()
        ..setTranslationRaw(-position.dx * 1.5, -position.dy * 1.5, 0.0);
      matrix.scaleByDouble(2.5, 2.5, 1.0, 1.0);
      _transformationController.value = matrix;
    }
  }

  Future<void> _handleDownload() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      await UiHelpers.downloadFileUrl(widget.fileUrl, context: context);
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Download failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  Future<void> _openExternal() async {
    if (widget.localFilePath != null &&
        File(widget.localFilePath!).existsSync()) {
      await OpenFile.open(widget.localFilePath!);
    } else {
      await UiHelpers.launchFileUrl(widget.fileUrl, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.6),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (_currentScale > 1.05)
              Text(
                '${(_currentScale * 100).toInt()}% Zoom',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: [
          if (_currentScale > 1.05)
            IconButton(
              icon: const Icon(
                Icons.restart_alt_rounded,
                color: Colors.white70,
                size: 22,
              ),
              tooltip: 'Reset Zoom',
              onPressed: () {
                _transformationController.value = Matrix4.identity();
              },
            ),
          IconButton(
            icon: _isDownloading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.download_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
            tooltip: 'Save to Downloads',
            onPressed: _handleDownload,
          ),
          IconButton(
            icon: const Icon(
              Icons.open_in_new_rounded,
              color: Colors.white70,
              size: 20,
            ),
            tooltip: 'Open in external viewer',
            onPressed: _openExternal,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _handleDoubleTap,
        child: Center(
          child: InteractiveViewer(
            transformationController: _transformationController,
            panEnabled: true,
            boundaryMargin: const EdgeInsets.all(40),
            minScale: 0.8,
            maxScale: 5.0,
            child: _buildImageContent(),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.black.withValues(alpha: 0.6),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pinch to zoom • Double tap to expand',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              InkWell(
                onTap: _handleDownload,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tealDark,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.download_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Save Image',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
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
    );
  }

  Widget _buildImageContent() {
    if (widget.imageBytes != null && widget.imageBytes!.isNotEmpty) {
      return Image.memory(
        widget.imageBytes!,
        fit: BoxFit.contain,
        errorBuilder: (ctx, error, stackTrace) => _buildErrorWidget(),
      );
    }

    if (widget.localFilePath != null &&
        File(widget.localFilePath!).existsSync()) {
      return Image.file(
        File(widget.localFilePath!),
        fit: BoxFit.contain,
        errorBuilder: (ctx, error, stackTrace) => _buildErrorWidget(),
      );
    }

    return Image.network(
      widget.fileUrl,
      fit: BoxFit.contain,
      loadingBuilder: (ctx, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        final loaded = progress.cumulativeBytesLoaded;
        final percent = total != null && total > 0 ? (loaded / total) : null;
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                value: percent,
                color: Colors.white,
                strokeWidth: 2.5,
              ),
              const SizedBox(height: 12),
              Text(
                percent != null
                    ? 'Loading ${(percent * 100).toInt()}%'
                    : 'Loading image...',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        );
      },
      errorBuilder: (ctx, error, stackTrace) => _buildErrorWidget(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.broken_image_rounded,
            size: 48,
            color: Colors.white54,
          ),
          const SizedBox(height: 12),
          const Text(
            'Unable to preview image',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'The image could not be loaded.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _openExternal,
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Try External App'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.tealDark,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
