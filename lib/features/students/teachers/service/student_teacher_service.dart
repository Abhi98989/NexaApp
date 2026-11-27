import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/teacher_directory_model.dart';

class StudentTeacherService {
  final THttpHelper _httpHelper;

  StudentTeacherService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  Future<StudentTeachersDirectoryResponse> fetchStudentTeachers() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentTeachers);

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final payload = (resData is Map<String, dynamic> && resData['data'] != null)
            ? resData['data']
            : resData;

        final rawMyTeachers = (payload['my_teachers'] as List<dynamic>?) ??
            (payload['teachers'] as List<dynamic>?) ??
            [];
        final rawOtherStaff = (payload['other_staff'] as List<dynamic>?) ?? [];

        final myTeachers = rawMyTeachers
            .map((t) => TeacherDirectoryItem.fromJson(Map<String, dynamic>.from(t)))
            .toList();

        final otherStaff = rawOtherStaff
            .map((s) => TeacherDirectoryItem.fromJson(Map<String, dynamic>.from(s)))
            .toList();

        return StudentTeachersDirectoryResponse(
          myTeachers: myTeachers,
          otherStaff: otherStaff,
        );
      }

      if (!response.isSuccess && response.error != null) {
        throw Exception(response.error);
      }

      return const StudentTeachersDirectoryResponse(myTeachers: [], otherStaff: []);
    } catch (e) {
      throw Exception('Failed to load teachers directory: $e');
    }
  }
}
