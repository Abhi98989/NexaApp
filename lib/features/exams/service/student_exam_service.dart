import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/student_exam_models.dart';

class StudentExamService {
  final THttpHelper _httpHelper;

  StudentExamService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  /// Fetches student exams, routines, published results, and terms.
  Future<StudentExamPayloadModel> fetchStudentExams() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentExams);
      if (kDebugMode) {
        debugPrint('📥 Student Exams Response: ${response.data}');
      }

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map) {
          final map = Map<String, dynamic>.from(resData);
          final rawData = map['data'] ?? map;
          if (rawData is Map) {
            return StudentExamPayloadModel.fromJson(Map<String, dynamic>.from(rawData));
          }
        }
      }

      return const StudentExamPayloadModel();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching student exams: $e');
      }
      rethrow;
    }
  }

  /// Fetches issued official exam documents (Admit Cards, Mark Sheets, Certificates).
  Future<List<StudentExamDocumentModel>> fetchStudentDocuments() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentExamDocuments);
      if (kDebugMode) {
        debugPrint('📥 Student Exam Documents Response: ${response.data}');
      }

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        dynamic list = resData;
        if (resData is Map) {
          final map = Map<String, dynamic>.from(resData);
          list = map['data'] ?? resData;
        }
        if (list is List) {
          return list
              .whereType<Map>()
              .map((d) => StudentExamDocumentModel.fromJson(
                    Map<String, dynamic>.from(d),
                  ))
              .toList();
        }
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching student exam documents: $e');
      }
      rethrow;
    }
  }

  /// Fetches full document preview data for PDF rendering.
  Future<Map<String, dynamic>?> fetchDocumentDetail(
      String termId, String documentType) async {
    try {
      final response = await _httpHelper.get(
        ApiEndpoints.studentExamDocumentDetail(termId, documentType),
      );
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map) {
          final map = Map<String, dynamic>.from(resData);
          final data = map['data'] ?? map;
          if (data is Map) {
            return Map<String, dynamic>.from(data);
          }
        }
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching document detail: $e');
      }
      return null;
    }
  }
}
