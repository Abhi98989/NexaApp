import 'dart:convert';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../../../core/network/t_http_helper.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../model/student_fee_model.dart';

class StudentFeeService {
  final THttpHelper _httpHelper;

  StudentFeeService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  Future<StudentFeesResponse> fetchFees() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentFees);
      if (!response.isSuccess) {
        throw NetworkException(
          response.error ?? 'Failed to fetch fees',
          statusCode: response.statusCode,
        );
      }

      if (response.data != null) {
        final resData = response.data;
        if (resData is Map) {
          final map = Map<String, dynamic>.from(resData);
          final rawPayload = (map['data'] != null && map['data'] is Map) ? map['data'] : map;
          if (rawPayload is Map) {
            try {
              await SecureStorageService().write(
                'cached_student_fees',
                jsonEncode(rawPayload),
              );
            } catch (_) {}
            return StudentFeesResponse.fromJson(Map<String, dynamic>.from(rawPayload));
          }
        }
      }

      return const StudentFeesResponse(
        summary: FeeSummary(),
        invoices: [],
        payments: [],
        invoiceItems: [],
      );
    } catch (e) {
      if (NetworkException.isConnectivityError(e)) {
        final cachedStr =
            SecureStorageService().read('cached_student_fees') ??
            await SecureStorageService().readAsync('cached_student_fees');
        if (cachedStr != null && cachedStr.isNotEmpty) {
          try {
            final decoded = jsonDecode(cachedStr) as Map<String, dynamic>;
            return StudentFeesResponse.fromJson(decoded);
          } catch (_) {}
        }
      }
      rethrow;
    }
  }
}
