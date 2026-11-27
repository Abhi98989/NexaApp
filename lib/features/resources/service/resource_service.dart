import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/resource_model.dart';

class ResourceFetchResult {
  final List<ResourceModel> resources;
  final ResourceStatsModel stats;

  const ResourceFetchResult({
    required this.resources,
    required this.stats,
  });
}

class ResourceService {
  final THttpHelper _httpHelper;

  ResourceService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetches resources list with optional search and filters
  Future<ResourceFetchResult> fetchResources({
    String? search,
    String? categoryId,
    String? resourceType,
    String? status,
    String? classId,
    String? subjectId,
    bool savedOnly = false,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (categoryId != null && categoryId.isNotEmpty && categoryId != 'ALL') {
      queryParams['categoryId'] = categoryId;
    }
    if (resourceType != null && resourceType.isNotEmpty && resourceType != 'ALL') {
      queryParams['resourceType'] = resourceType;
    }
    if (status != null && status.isNotEmpty && status != 'ALL') {
      queryParams['status'] = status;
    }
    if (classId != null && classId.isNotEmpty && classId != 'ALL') {
      queryParams['classId'] = classId;
    }
    if (subjectId != null && subjectId.isNotEmpty && subjectId != 'ALL') {
      queryParams['subjectId'] = subjectId;
    }
    if (savedOnly) {
      queryParams['savedOnly'] = 'true';
    }

    final endpoint = queryParams.isEmpty
        ? ApiEndpoints.resources
        : '${ApiEndpoints.resources}?${Uri(queryParameters: queryParams).query}';

    final response = await _httpHelper.get(endpoint);

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final rawResources = data['resources'] as List? ?? [];
        final parsedResources = rawResources
            .whereType<Map<String, dynamic>>()
            .map((item) => ResourceModel.fromJson(item))
            .toList();

        final rawStats = data['stats'] is Map<String, dynamic>
            ? data['stats'] as Map<String, dynamic>
            : <String, dynamic>{};
        final parsedStats = ResourceStatsModel.fromJson(rawStats);

        return ResourceFetchResult(
          resources: parsedResources,
          stats: parsedStats,
        );
      }
    }
    throw Exception(response.error ?? 'Failed to load resources.');
  }

  /// Fetches all resource categories
  Future<List<ResourceCategoryModel>> fetchCategories() async {
    final response = await _httpHelper.get(ApiEndpoints.resourceCategories);

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final rawCategories = data['categories'] as List? ?? [];
        return rawCategories
            .whereType<Map<String, dynamic>>()
            .map((item) => ResourceCategoryModel.fromJson(item))
            .toList();
      }
    }
    return [];
  }

  /// Toggles bookmark/save state for a resource
  Future<bool> toggleSaveResource(String resourceId) async {
    final response = await _httpHelper.post(
      ApiEndpoints.resourceInteract(resourceId),
      data: {'interactionType': 'SAVE'},
    );

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      if (data is Map<String, dynamic> && data['isSaved'] != null) {
        return data['isSaved'] == true;
      }
    }
    return false;
  }

  /// Records a view or download interaction
  Future<void> recordInteraction(String resourceId, String type) async {
    try {
      await _httpHelper.post(
        ApiEndpoints.resourceInteract(resourceId),
        data: {'interactionType': type},
      );
    } catch (_) {}
  }

  /// Uploads a resource file to the backend
  Future<Map<String, dynamic>> uploadResourceFile(String filePath) async {
    final response = await _httpHelper.uploadFile(
      ApiEndpoints.fileUploadResource,
      filePath,
      fieldName: 'file',
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData['data'] != null) {
        return resData['data'] as Map<String, dynamic>;
      }
    }
    throw Exception(response.error ?? 'Failed to upload resource file.');
  }

  /// Creates a new resource (Teacher / Admin)
  Future<ResourceModel> createResource(Map<String, dynamic> payload) async {
    final response = await _httpHelper.post(
      ApiEndpoints.resources,
      data: payload,
    );

    if (response.isSuccess && response.data != null) {
      final data = response.data;
      if (data is Map<String, dynamic> && data['resource'] != null) {
        return ResourceModel.fromJson(data['resource'] as Map<String, dynamic>);
      }
    }
    throw Exception(response.error ?? 'Failed to create resource.');
  }

  /// Deletes a resource
  Future<bool> deleteResource(String resourceId) async {
    final response = await _httpHelper.delete(ApiEndpoints.resourceDetail(resourceId));
    return response.isSuccess;
  }
}
