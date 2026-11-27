import '../model/resource_model.dart';
import '../service/resource_service.dart';

class ResourceRepo {
  final ResourceService _resourceService;

  ResourceRepo({ResourceService? resourceService})
      : _resourceService = resourceService ?? ResourceService();

  Future<ResourceFetchResult> fetchResources({
    String? search,
    String? categoryId,
    String? resourceType,
    String? status,
    String? classId,
    String? subjectId,
    bool savedOnly = false,
  }) async {
    return _resourceService.fetchResources(
      search: search,
      categoryId: categoryId,
      resourceType: resourceType,
      status: status,
      classId: classId,
      subjectId: subjectId,
      savedOnly: savedOnly,
    );
  }

  Future<List<ResourceCategoryModel>> fetchCategories() async {
    return _resourceService.fetchCategories();
  }

  Future<bool> toggleSaveResource(String resourceId) async {
    return _resourceService.toggleSaveResource(resourceId);
  }

  Future<void> recordInteraction(String resourceId, String type) async {
    return _resourceService.recordInteraction(resourceId, type);
  }

  Future<Map<String, dynamic>> uploadResourceFile(String filePath) async {
    return _resourceService.uploadResourceFile(filePath);
  }

  Future<ResourceModel> createResource(Map<String, dynamic> payload) async {
    return _resourceService.createResource(payload);
  }

  Future<bool> deleteResource(String resourceId) async {
    return _resourceService.deleteResource(resourceId);
  }
}
