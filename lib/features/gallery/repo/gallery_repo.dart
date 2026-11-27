import '../model/gallery_model.dart';

abstract class GalleryRepo {
  Future<List<GalleryAlbumModel>> getGalleryAlbums({bool isTeacher = false});
}
