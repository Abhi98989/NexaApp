import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_image.dart';
import 'package:sikshya_nexa/features/gallery/model/gallery_model.dart';

class AlbumDetailScreen extends StatelessWidget {
  final GalleryAlbumModel album;

  const AlbumDetailScreen({super.key, required this.album});

  void _openImageViewer(BuildContext context, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullscreenImageViewer(
          images: album.images,
          initialIndex: initialIndex,
          albumTitle: album.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          album.title,
          style: const TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Album Details Header Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.deepForest.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: AppColors.deepForest.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Text(
                            album.category,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.photo_library_rounded,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${album.imageCount} Photos',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (album.description != null &&
                        album.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        album.description!,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (album.creatorName != null ||
                        album.dateFormatted.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (album.creatorName != null) ...[
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            //uploader name
                            Text(
                              'Uploaded by ${album.creatorName}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                          if (album.creatorName != null &&
                              album.dateFormatted.isNotEmpty)
                            const Text(
                              ' • ',
                              style: TextStyle(color: Color(0xFFCBD5E1)),
                            ),
                          if (album.dateFormatted.isNotEmpty)
                            Text(
                              album.dateFormatted,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Photos Grid
            Expanded(
              child: album.images.isEmpty
                  ? const Center(
                      child: Text(
                        'No photos inside this album.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 1.0,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemCount: album.images.length,
                      itemBuilder: (context, index) {
                        final img = album.images[index];
                        return InkWell(
                          onTap: () => _openImageViewer(context, index),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: AppNetworkImage(
                              imageUrl: img.fullImageUrl,
                              fit: BoxFit.cover,
                              memCacheWidth: 350,
                              memCacheHeight: 350,
                              errorWidget: const Icon(
                                Icons.broken_image_rounded,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class FullscreenImageViewer extends StatefulWidget {
  final List<GalleryImageModel> images;
  final int initialIndex;
  final String albumTitle;

  const FullscreenImageViewer({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.albumTitle,
  });

  @override
  State<FullscreenImageViewer> createState() => _FullscreenImageViewerState();
}

class _FullscreenImageViewerState extends State<FullscreenImageViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.albumTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Photo ${_currentIndex + 1} of ${widget.images.length}',
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final img = widget.images[index];
          return InteractiveViewer(
            panEnabled: true,
            minScale: 0.8,
            maxScale: 3.5,
            child: Center(
              child: AppNetworkImage(
                imageUrl: img.fullImageUrl,
                fit: BoxFit.contain,
                memCacheWidth: 1200,
                errorWidget: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.broken_image_rounded,
                      size: 48,
                      color: Colors.white54,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Failed to load image',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
