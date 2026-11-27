import '../model/gallery_model.dart';
import '../service/gallery_service.dart';
import 'gallery_repo.dart';

class GalleryRepoImpl implements GalleryRepo {
  final GalleryService _service;

  GalleryRepoImpl({GalleryService? service})
    : _service = service ?? GalleryService();

  @override
  Future<List<GalleryAlbumModel>> getGalleryAlbums({bool isTeacher = false}) {
    return _service.fetchGalleryAlbums(isTeacher: isTeacher);
  }
}
