import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/storage/local_cache_helper.dart';
import '../model/resource_model.dart';
import '../repo/resource_repo.dart';

class ResourceProvider extends ChangeNotifier {
  final ResourceRepo _resourceRepo;

  List<ResourceModel> _resources = [];
  List<ResourceCategoryModel> _categories = [];
  ResourceStatsModel _stats = const ResourceStatsModel();

  String _selectedCategoryId = 'ALL';
  String _selectedResourceType = 'ALL';
  bool _savedOnly = false;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasFetched = false;
  String? _errorMessage;

  ResourceProvider({ResourceRepo? resourceRepo})
    : _resourceRepo = resourceRepo ?? ResourceRepo();

  List<ResourceModel> get resources => _resources;
  List<ResourceCategoryModel> get categories => _categories;
  ResourceStatsModel get stats => _stats;

  String get selectedCategoryId => _selectedCategoryId;
  String get selectedResourceType => _selectedResourceType;
  bool get savedOnly => _savedOnly;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get hasFetched => _hasFetched;
  String? get errorMessage => _errorMessage;

  int get totalCount => _stats.total > 0 ? _stats.total : _resources.length;
  int get savedCount => _resources.where((r) => r.isSaved).length;

  Future<void> init({bool silent = false}) async {
    await fetchCategories();
    await fetchResources(silent: silent);
  }

  Future<void> fetchCategories() async {
    try {
      final fetched = await _resourceRepo.fetchCategories();
      if (fetched.isNotEmpty) {
        _categories = fetched;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> fetchResources({bool silent = false}) async {
    final isDefaultQuery =
        _searchQuery.isEmpty &&
        _selectedCategoryId == 'ALL' &&
        _selectedResourceType == 'ALL' &&
        !_savedOnly;

    if (isDefaultQuery && _resources.isEmpty) {
      final cached = await LocalCacheHelper.readList(
        'cached_resources_all',
        ttl: const Duration(minutes: 10),
      );
      if (cached.items != null && cached.items!.isNotEmpty) {
        _resources = cached.items!
            .map((e) => ResourceModel.fromJson(e))
            .toList();
        _hasFetched = true;
        notifyListeners();
        if (cached.isFresh && silent) return;
      }
    }

    final hasData = _resources.isNotEmpty;
    if (!silent && !hasData) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final result = await _resourceRepo.fetchResources(
        search: _searchQuery,
        categoryId: _selectedCategoryId,
        resourceType: _selectedResourceType,
        savedOnly: _savedOnly,
      );
      _resources = result.resources;
      _stats = result.stats;
      if (isDefaultQuery) {
        LocalCacheHelper.writeList(
          'cached_resources_all',
          result.resources.map((r) => r.toJson()).toList(),
        );
      }
    } catch (e) {
      if (_resources.isEmpty) {
        _errorMessage = e.toString();
      }
    } finally {
      _hasFetched = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String categoryId) {
    if (_selectedCategoryId != categoryId) {
      _selectedCategoryId = categoryId;
      fetchResources();
    }
  }

  void setResourceType(String resourceType) {
    if (_selectedResourceType != resourceType) {
      _selectedResourceType = resourceType;
      fetchResources();
    }
  }

  void toggleSavedOnly() {
    _savedOnly = !_savedOnly;
    fetchResources();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchResources();
  }

  /// Optimistic Save / Bookmark toggle
  Future<void> toggleBookmark(String id) async {
    final index = _resources.indexWhere((res) => res.id == id);
    if (index != -1) {
      final current = _resources[index];
      final newSaveState = !current.isSaved;
      final newSaveCount = newSaveState
          ? current.saveCount + 1
          : (current.saveCount > 0 ? current.saveCount - 1 : 0);

      _resources[index] = current.copyWith(
        isSaved: newSaveState,
        saveCount: newSaveCount,
      );
      notifyListeners();

      try {
        final confirmedSave = await _resourceRepo.toggleSaveResource(id);
        if (confirmedSave != newSaveState) {
          _resources[index] = current.copyWith(isSaved: confirmedSave);
          notifyListeners();
        }
      } catch (_) {
        // Revert on error
        _resources[index] = current;
        notifyListeners();
      }
    }
  }

  Future<void> recordView(String id) async {
    final index = _resources.indexWhere((res) => res.id == id);
    if (index != -1) {
      _resources[index] = _resources[index].copyWith(
        viewCount: _resources[index].viewCount + 1,
      );
      notifyListeners();
      await _resourceRepo.recordInteraction(id, 'VIEW');
    }
  }

  Future<void> recordDownload(String id) async {
    final index = _resources.indexWhere((res) => res.id == id);
    if (index != -1) {
      _resources[index] = _resources[index].copyWith(
        downloadCount: _resources[index].downloadCount + 1,
      );
      notifyListeners();
      await _resourceRepo.recordInteraction(id, 'DOWNLOAD');
    }
  }

  Future<Map<String, dynamic>> uploadResourceFile(String filePath) async {
    return _resourceRepo.uploadResourceFile(filePath);
  }

  Future<bool> createResource(Map<String, dynamic> payload) async {
    try {
      final created = await _resourceRepo.createResource(payload);
      _resources.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteResource(String id) async {
    try {
      final success = await _resourceRepo.deleteResource(id);
      if (success) {
        _resources.removeWhere((r) => r.id == id);
        notifyListeners();
      }
      return success;
    } catch (_) {
      return false;
    }
  }
}
