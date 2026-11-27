import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/student_attendance_model.dart';

class StudentAttendanceService {
  final THttpHelper _httpHelper;

  StudentAttendanceService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  Future<StudentAttendanceDataModel> fetchStudentAttendance() async {
    final response = await _httpHelper.get(ApiEndpoints.studentAttendance);

    if (response.isSuccess && response.data != null) {
      final resData = response.data;
      Map<String, dynamic> data = {};
      if (resData is Map<String, dynamic>) {
        data = resData['data'] is Map<String, dynamic>
            ? resData['data'] as Map<String, dynamic>
            : resData;
      }
      return StudentAttendanceDataModel.fromJson(data);
    } else {
      throw Exception(response.error ?? 'Failed to load student attendance.');
    }
  }
}
