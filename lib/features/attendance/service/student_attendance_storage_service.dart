import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/student_attendance_model.dart';

class StudentAttendanceStorageService {
  static const String _storageKey = 'cached_student_attendance_data';
  final LocalStorage _storage;

  StudentAttendanceStorageService({LocalStorage? storage})
      : _storage = storage ?? LocalStorage();

  /// Cache the full student attendance response model locally
  Future<void> cacheStudentAttendance(StudentAttendanceDataModel data) async {
    try {
      final jsonStr = jsonEncode(data.toJson());
      await _storage.saveData(_storageKey, jsonStr);
    } catch (e) {
      debugPrint('⚠️ [StudentAttendanceStorage] Error caching attendance: $e');
    }
  }

  /// Retrieve cached student attendance data
  Future<StudentAttendanceDataModel?> getCachedStudentAttendance() async {
    try {
      final jsonStr = await _storage.getData(_storageKey);
      if (jsonStr is String && jsonStr.isNotEmpty) {
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
        return StudentAttendanceDataModel.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('⚠️ [StudentAttendanceStorage] Error reading cached attendance: $e');
    }
    return null;
  }

  /// Clear the cached attendance data (e.g. on logout)
  Future<void> clearCache() async {
    await _storage.removeData(_storageKey);
  }
}
