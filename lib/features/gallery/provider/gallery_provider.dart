import 'package:flutter/foundation.dart';
import '../model/gallery_model.dart';
import '../repo/gallery_repo.dart';
import '../repo/gallery_repo_impl.dart';

class GalleryProvider with ChangeNotifier {
  final GalleryRepo _repo;

  GalleryProvider({GalleryRepo? repo}) : _repo = repo ?? GalleryRepoImpl();

  bool _loading = false;
  bool get loading => _loading;

  bool _hasFetched = false;
  bool get hasFetched => _hasFetched;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<GalleryAlbumModel> _albums = [];
  List<GalleryAlbumModel> get albums => _albums;

  String _selectedCategory = 'ALL';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<String> get categories => const [
    'ALL',
    'GENERAL',
    'EVENTS',
    'SPORTS',
    'CULTURAL',
    'ACADEMICS',
  ];

  List<GalleryAlbumModel> get filteredAlbums {
    return _albums.where((album) {
      final matchesCategory =
          _selectedCategory == 'ALL' ||
          album.category.toUpperCase() == _selectedCategory.toUpperCase();
      final matchesSearch =
          _searchQuery.isEmpty ||
          album.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (album.description != null &&
              album.description!.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ));

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchAlbums({
    bool isTeacher = false,
    bool forceRefresh = false,
  }) async {
    if (_hasFetched && !forceRefresh && _albums.isNotEmpty) {
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _albums = await _repo.getGalleryAlbums(isTeacher: isTeacher);
      _hasFetched = true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
