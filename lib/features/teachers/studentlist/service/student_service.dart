import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/student_model.dart';

class TeacherStudentsResponse {
  final List<AssignedClassModel> classes;
  final List<AssignedSectionModel> sections;
  final List<TeacherStudentModel> students;

  TeacherStudentsResponse({
    required this.classes,
    required this.sections,
    required this.students,
  });
}

class StudentService {
  final THttpHelper _httpHelper;

  StudentService({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  Future<TeacherStudentsResponse> fetchTeacherStudents({
    String? classId,
    String? sectionId,
  }) async {
    try {
      String endpoint = ApiEndpoints.teacherStudents;
      final params = <String>[];
      if (classId != null && classId.isNotEmpty && classId != 'ALL') {
        params.add('classId=$classId');
      }
      if (sectionId != null && sectionId.isNotEmpty && sectionId != 'ALL') {
        params.add('sectionId=$sectionId');
      }
      if (params.isNotEmpty) {
        endpoint += '?${params.join('&')}';
      }

      final response = await _httpHelper.get(endpoint);

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final payload =
            (resData is Map<String, dynamic> && resData['data'] != null)
            ? resData['data']
            : resData;

        final rawClasses = (payload['classes'] as List<dynamic>?) ?? [];
        final rawSections = (payload['sections'] as List<dynamic>?) ?? [];
        final rawStudents = (payload['students'] as List<dynamic>?) ?? [];

        final classes = rawClasses
            .map(
              (c) => AssignedClassModel.fromJson(Map<String, dynamic>.from(c)),
            )
            .toList();

        final sections = rawSections
            .map(
              (s) =>
                  AssignedSectionModel.fromJson(Map<String, dynamic>.from(s)),
            )
            .toList();

        final students = rawStudents
            .map(
              (s) => TeacherStudentModel.fromJson(Map<String, dynamic>.from(s)),
            )
            .toList();

        return TeacherStudentsResponse(
          classes: classes,
          sections: sections,
          students: students,
        );
      }

      if (!response.isSuccess && response.error != null) {
        throw Exception(response.error);
      }

      return TeacherStudentsResponse(classes: [], sections: [], students: []);
    } catch (e) {
      throw Exception('Failed to load teacher students: $e');
    }
  }

  // Backwards compatibility helper
  Future<List<TeacherStudentModel>> getStudentsByClass(String className) async {
    final res = await fetchTeacherStudents();
    if (className == 'All' || className.isEmpty) {
      return res.students;
    }
    return res.students
        .where((s) => s.className.toLowerCase() == className.toLowerCase())
        .toList();
  }
}
