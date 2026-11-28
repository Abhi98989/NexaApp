import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import '../model/student_attendance_model.dart';
import '../service/student_attendance_service.dart';
import '../service/student_attendance_storage_service.dart';
import 'student_attendance_repo.dart';

class StudentAttendanceRepoImpl implements StudentAttendanceRepo {
  final StudentAttendanceService _service;
  final StudentAttendanceStorageService _storage;

  StudentAttendanceRepoImpl({
    StudentAttendanceService? service,
    StudentAttendanceStorageService? storage,
  })  : _service = service ?? StudentAttendanceService(),
        _storage = storage ?? StudentAttendanceStorageService();

  @override
  Future<StudentAttendanceDataModel> getStudentAttendance() async {
    try {
      final data = await _service.fetchStudentAttendance();
      // Cache data locally in background
      _storage.cacheStudentAttendance(data).catchError((e) {
        debugPrint('⚠️ [StudentAttendanceRepo] Failed to cache student attendance: $e');
      });
      return data;
    } catch (e) {
      if (!NetworkException.isConnectivityError(e)) rethrow;
      debugPrint('⚠️ [StudentAttendanceRepo] Network fetch failed: $e. Attempting cache fallback.');
      final cached = await _storage.getCachedStudentAttendance();
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }

  Future<StudentAttendanceDataModel?> getCachedAttendance() =>
      _storage.getCachedStudentAttendance();
}
