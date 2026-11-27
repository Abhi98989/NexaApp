import 'package:flutter_test/flutter_test.dart';
import 'package:sikshya_nexa/features/gallery/model/gallery_model.dart';
import 'package:sikshya_nexa/features/gallery/provider/gallery_provider.dart';
import 'package:sikshya_nexa/features/gallery/repo/gallery_repo.dart';

class MockGalleryRepo implements GalleryRepo {
  final List<GalleryAlbumModel> stubAlbums;

  MockGalleryRepo({this.stubAlbums = const []});

  @override
  Future<List<GalleryAlbumModel>> getGalleryAlbums({
    bool isTeacher = false,
  }) async {
    return stubAlbums;
  }
}

void main() {
  group('Gallery Model & Provider Unit Tests', () {
    test(
      'GalleryAlbumModel and GalleryImageModel parse JSON and build full image URLs correctly',
      () {
        final json = {
          'id': 'alb-1',
          'title': 'Annual Sports Day 2026',
          'description': 'Photos from track and field events',
          'category': 'SPORTS',
          'created_by': 'user-101',
          'creator_name': 'Principal Sharma',
          'created_at': '2026-08-10T10:00:00.000Z',
          'images': [
            {
              'id': 'img-1',
              'album_id': 'alb-1',
              'image_url': '/uploads/resources/sports1.jpg',
              'image_size': 204850,
            },
            {
              'id': 'img-2',
              'album_id': 'alb-1',
              'image_url': 'https://example.com/external_sports2.jpg',
              'image_size': 102400,
            },
          ],
        };

        final album = GalleryAlbumModel.fromJson(json);

        expect(album.id, 'alb-1');
        expect(album.title, 'Annual Sports Day 2026');
        expect(album.category, 'SPORTS');
        expect(album.creatorName, 'Principal Sharma');
        expect(album.imageCount, 2);
        expect(
          album.images.first.fullImageUrl.contains(
            '/uploads/resources/sports1.jpg',
          ),
          true,
        );
        expect(
          album.images.last.fullImageUrl,
          'https://example.com/external_sports2.jpg',
        );
        expect(album.coverImageUrl, album.images.first.fullImageUrl);
      },
    );

    test(
      'GalleryProvider filters albums by category and search query accurately',
      () async {
        final stubAlbums = [
          const GalleryAlbumModel(
            id: '1',
            title: 'Science Fair 2026',
            category: 'ACADEMICS',
            images: [
              GalleryImageModel(
                id: 'i1',
                albumId: '1',
                imageUrl: 'https://example.com/science.jpg',
              ),
            ],
          ),
          const GalleryAlbumModel(
            id: '2',
            title: 'Football Championship',
            category: 'SPORTS',
            images: [
              GalleryImageModel(
                id: 'i2',
                albumId: '2',
                imageUrl: 'https://example.com/sports.jpg',
              ),
            ],
          ),
          const GalleryAlbumModel(
            id: '3',
            title: 'Music & Drama Fest',
            category: 'CULTURAL',
            images: [
              GalleryImageModel(
                id: 'i3',
                albumId: '3',
                imageUrl: 'https://example.com/cultural.jpg',
              ),
            ],
          ),
        ];

        final provider = GalleryProvider(
          repo: MockGalleryRepo(stubAlbums: stubAlbums),
        );

        await provider.fetchAlbums();

        expect(provider.albums.length, 3);
        expect(provider.filteredAlbums.length, 3);

        // Filter by Category SPORTS
        provider.setCategory('SPORTS');
        expect(provider.filteredAlbums.length, 1);
        expect(provider.filteredAlbums.first.title, 'Football Championship');

        // Filter by Search Query 'Science'
        provider.setCategory('ALL');
        provider.setSearchQuery('Science');
        expect(provider.filteredAlbums.length, 1);
        expect(provider.filteredAlbums.first.title, 'Science Fair 2026');
      },
    );
  });
}
