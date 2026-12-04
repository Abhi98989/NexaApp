import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_image.dart';
import 'package:sikshya_nexa/features/auth/provider/auth_provider.dart';
import 'package:sikshya_nexa/features/gallery/provider/gallery_provider.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';
import 'album_detail_screen.dart';

/// Displays all gallery photos across all albums in a clean 3-column grid.
class AllPhotosGalleryScreen extends StatefulWidget {
  const AllPhotosGalleryScreen({super.key});

  @override
  State<AllPhotosGalleryScreen> createState() => _AllPhotosGalleryScreenState();
}

class _AllPhotosGalleryScreenState extends State<AllPhotosGalleryScreen> {
  String _selectedCategory = 'ALL';

  @override
  Widget build(BuildContext context) {
    final isTeacher =
        context.watch<AuthProvider>().userRole == UserRole.teacher;
    final provider = context.watch<GalleryProvider>();
    final photos = provider.allImages(category: _selectedCategory);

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'All Photos',
              style: TextStyle(
                color: AppColors.deepForest,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.2,
              ),
            ),
            Text(
              '${photos.length} ${photos.length == 1 ? 'photo' : 'photos'}',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.deepForest,
        onRefresh: () =>
            provider.fetchAlbums(isTeacher: isTeacher, forceRefresh: true),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // Compact category filter strip
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: SizedBox(
                  height: 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: provider.categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final cat = provider.categories[index];
                      final isSelected = _selectedCategory == cat;
                      final label = cat == 'ALL'
                          ? 'All'
                          : cat[0] + cat.substring(1).toLowerCase();
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.deepForest
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.deepForest
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF475569),
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            if (photos.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        size: 44,
                        color: Color(0xFFCBD5E1),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No photos found',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(3, 0, 3, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 3,
                    crossAxisSpacing: 3,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final img = photos[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FullscreenImageViewer(
                              images: photos,
                              initialIndex: index,
                              albumTitle: 'School Gallery',
                            ),
                          ),
                        );
                      },
                      child: Hero(
                        tag: 'all_gallery_${img.id}_$index',
                        child: AppNetworkImage(
                          imageUrl: img.fullImageUrl,
                          fit: BoxFit.cover,
                          memCacheWidth: 360,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }, childCount: photos.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
