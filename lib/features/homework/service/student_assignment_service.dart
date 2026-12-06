import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/student_assignment_model.dart';

class StudentAssignmentService {
  final THttpHelper _httpHelper;

  StudentAssignmentService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetch all assignments assigned to the current student
  Future<List<StudentAssignmentModel>> fetchAssignments() async {
    final response = await _httpHelper.get(ApiEndpoints.studentAssignments);

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        final data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
        final rawList = (data['assignments'] is List
            ? data['assignments']
            : (resData['assignments'] is List ? resData['assignments'] : [])) as List;
        return rawList
            .map((item) =>
                StudentAssignmentModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (resData is List) {
        return resData
            .map((item) =>
                StudentAssignmentModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    }
    throw Exception(response.error ?? 'Failed to load assignments.');
  }

  /// Upload a file to the server and get its metadata
  Future<Map<String, dynamic>> uploadFile(String filePath) async {
    final response = await _httpHelper.uploadFile(
      ApiEndpoints.fileUploadHomework,
      filePath,
      fieldName: 'file',
      fields: const {'folder': 'student'},
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData['data'] != null) {
        return resData['data'] as Map<String, dynamic>;
      }
    }
    throw Exception(response.error ?? 'Failed to upload file.');
  }

  /// Submit or draft student homework
  Future<bool> submitAssignment(
    String assignmentId, {
    String submissionText = '',
    bool isFinal = true,
    List<Map<String, dynamic>> attachments = const [],
  }) async {
    final response = await _httpHelper.post(
      ApiEndpoints.studentSubmitAssignment(assignmentId),
      data: {
        'submissionText': submissionText,
        'final': isFinal,
        'attachments': attachments,
      },
    );

    if (response.isSuccess) {
      return true;
    }
    throw Exception(response.error ?? 'Failed to submit assignment.');
  }
}
