import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/gallery_model.dart';
import '../repo/gallery_repo.dart';
import '../repo/gallery_repo_impl.dart';

class GalleryProvider with ChangeNotifier {
  static const String _cacheKey = 'cached_gallery_albums';
  static const String _cacheTsKey = 'cached_gallery_albums_ts';
  static const Duration _cacheTtl = Duration(minutes: 15);

  final GalleryRepo _repo;
  final LocalStorage _storage = LocalStorage();

  GalleryProvider({GalleryRepo? repo}) : _repo = repo ?? GalleryRepoImpl();

  bool _loading = false;
  bool get loading => _loading;

  bool _hasFetched = false;
  bool get hasFetched => _hasFetched;

  DateTime? _lastFetchedAt;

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

  /// Flattened list of all images across all albums (optionally filtered by category)
  List<GalleryImageModel> allImages({String category = 'ALL'}) {
    final result = <GalleryImageModel>[];
    for (final album in _albums) {
      if (category != 'ALL' &&
          album.category.toUpperCase() != category.toUpperCase()) {
        continue;
      }
      for (final img in album.images) {
        if (img.fullImageUrl.isNotEmpty) {
          result.add(img);
        }
      }
    }
    return result;
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<bool> _hydrateFromCache() async {
    try {
      final raw = _storage.getDataSync(_cacheKey) ?? await _storage.getData(_cacheKey);
      if (raw == null) return false;
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! List) return false;

      final cachedAlbums = decoded
          .whereType<Map>()
          .map((e) => GalleryAlbumModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (cachedAlbums.isEmpty) return false;

      _albums = cachedAlbums;
      final tsRaw =
          _storage.getDataSync(_cacheTsKey) ?? await _storage.getData(_cacheTsKey);
      if (tsRaw != null) {
        final ms = int.tryParse(tsRaw.toString());
        if (ms != null) {
          _lastFetchedAt = DateTime.fromMillisecondsSinceEpoch(ms);
        }
      }
      _hasFetched = true;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _saveToCache(List<GalleryAlbumModel> albums) async {
    try {
      final encoded = jsonEncode(albums.map((a) => a.toJson()).toList());
      await _storage.saveData(_cacheKey, encoded);
      await _storage.saveData(
        _cacheTsKey,
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (_) {}
  }

  bool get _isCacheFresh {
    if (_lastFetchedAt == null || _albums.isEmpty) return false;
    return DateTime.now().difference(_lastFetchedAt!) < _cacheTtl;
  }

  Future<void> fetchAlbums({
    bool isTeacher = false,
    bool forceRefresh = false,
  }) async {
    // 1. Hydrate instantly from persistent disk cache if memory is empty
    if (_albums.isEmpty && !forceRefresh) {
      await _hydrateFromCache();
    }

    // 2. Skip network call entirely if cache is fresh and user didn't pull-to-refresh
    if (!forceRefresh && _hasFetched && _isCacheFresh) {
      return;
    }

    // Only show full loading indicator if we have nothing cached to display yet
    if (_albums.isEmpty) {
      _loading = true;
      notifyListeners();
    }
    _errorMessage = null;

    try {
      final fetched = await _repo.getGalleryAlbums(isTeacher: isTeacher);
      _albums = fetched;
      _hasFetched = true;
      _lastFetchedAt = DateTime.now();
      await _saveToCache(fetched);
    } catch (e) {
      if (_albums.isEmpty) {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
