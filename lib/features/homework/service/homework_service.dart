import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/homework_model.dart';

class HomeworkService {
  final THttpHelper _httpHelper;

  HomeworkService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetch all assignments created by this teacher and creation options
  Future<TeacherAssignmentsResponseModel> fetchAssignmentsAndOptions() async {
    final response = await _httpHelper.get(ApiEndpoints.teacherAssignments);

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        final data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
        return TeacherAssignmentsResponseModel.fromJson(data);
      }
    }
    throw Exception(response.error ?? 'Failed to load teacher assignments.');
  }

  /// Upload a file to the server and get its metadata
  Future<Map<String, dynamic>> uploadFile(String filePath) async {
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
    throw Exception(response.error ?? 'Failed to upload file.');
  }

  /// Create a new homework assignment
  Future<TeacherHomeworkModel> createAssignment(
    Map<String, dynamic> payload,
  ) async {
    final response = await _httpHelper.post(
      ApiEndpoints.teacherAssignments,
      data: payload,
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        final data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
        return TeacherHomeworkModel.fromJson(data);
      }
    }
    throw Exception(response.error ?? 'Failed to create assignment.');
  }

  /// Update an existing assignment
  Future<TeacherHomeworkModel> updateAssignment(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final response = await _httpHelper.patch(
      ApiEndpoints.teacherAssignmentDetail(id),
      data: payload,
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        final data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
        return TeacherHomeworkModel.fromJson(data);
      }
    }
    throw Exception(response.error ?? 'Failed to update assignment.');
  }

  /// Archive an assignment (soft delete — sets status to ARCHIVED)
  Future<bool> archiveAssignment(String id) async {
    final response = await _httpHelper.delete(
      '${ApiEndpoints.teacherAssignmentDetail(id)}?action=archive',
    );

    if (response.isSuccess) {
      return true;
    }
    throw Exception(response.error ?? 'Failed to archive assignment.');
  }

  /// Permanently delete an assignment and all its submissions/attachments
  Future<bool> deleteAssignment(String id) async {
    final response = await _httpHelper.delete(
      '${ApiEndpoints.teacherAssignmentDetail(id)}?permanent=true',
    );

    if (response.isSuccess) {
      return true;
    }
    throw Exception(response.error ?? 'Failed to delete assignment.');
  }

  /// Fetch all student submissions for a specific homework
  Future<List<TeacherSubmissionModel>> fetchSubmissions(
    String homeworkId,
  ) async {
    final response = await _httpHelper.get(
      ApiEndpoints.teacherAssignmentSubmissions(homeworkId),
    );

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        final rawSubmissions = (resData['data'] is List
            ? resData['data']
            : (resData['submissions'] is List ? resData['submissions'] : [])) as List;
        return rawSubmissions
            .map(
              (s) => TeacherSubmissionModel.fromJson(s as Map<String, dynamic>),
            )
            .toList();
      } else if (resData is List) {
        return resData
            .map(
              (s) => TeacherSubmissionModel.fromJson(s as Map<String, dynamic>),
            )
            .toList();
      }
    }
    throw Exception(response.error ?? 'Failed to load submissions.');
  }

  /// Mark / Grade a student submission as complete with optional marks and remarks
  Future<bool> gradeSubmission(
    String homeworkId,
    String submissionId, {
    double? obtainedMarks,
    String? remarks,
  }) async {
    final Map<String, dynamic> body = {};
    if (obtainedMarks != null) {
      body['obtainedMarks'] = obtainedMarks;
    }
    if (remarks != null && remarks.trim().isNotEmpty) {
      body['remarks'] = remarks.trim();
    }

    final response = await _httpHelper.patch(
      ApiEndpoints.teacherEvaluateSubmission(homeworkId, submissionId),
      data: body,
    );

    if (response.isSuccess) {
      return true;
    }
    throw Exception(response.error ?? 'Failed to evaluate submission.');
  }
}
