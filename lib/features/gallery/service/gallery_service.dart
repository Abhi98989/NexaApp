import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/gallery_model.dart';

class GalleryService {
  final THttpHelper _httpHelper;

  GalleryService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  Future<List<GalleryAlbumModel>> fetchGalleryAlbums({
    bool isTeacher = false,
  }) async {
    final endpoint = isTeacher
        ? ApiEndpoints.teacherGallery
        : ApiEndpoints.studentGallery;

    final response = await _httpHelper.get(endpoint);

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      List rawList = [];
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        rawList = resData['data'] as List;
      } else if (resData is List) {
        rawList = resData;
      }

      return rawList
          .map(
            (item) => GalleryAlbumModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } else {
      throw Exception(response.error ?? 'Failed to load school gallery.');
    }
  }
}
