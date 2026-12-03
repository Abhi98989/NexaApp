import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/leave_model.dart';

class LeaveRepository {
  final THttpHelper _httpHelper;

  LeaveRepository({THttpHelper? httpHelper})
    : _httpHelper = httpHelper ?? THttpHelper();

  // 1. Student Fetch Own Leaves
  Future<List<LeaveModel>> fetchStudentLeaves() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.studentLeave);
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        List<dynamic> list = [];
        if (resData is Map && resData['data'] is List) {
          list = resData['data'];
        } else if (resData is List) {
          list = resData;
        }
        return list
            .map((e) => LeaveModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error in fetchStudentLeaves: $e');
      return [];
    }
  }

  // 2. Teacher Fetch Own Leaves
  Future<List<LeaveModel>> fetchTeacherOwnLeaves() async {
    try {
      final response = await _httpHelper.get(
        '${ApiEndpoints.teacherLeave}?view=own',
      );
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        List<dynamic> list = [];
        if (resData is Map && resData['data'] is List) {
          list = resData['data'];
        } else if (resData is List) {
          list = resData;
        }
        return list
            .map((e) => LeaveModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error in fetchTeacherOwnLeaves: $e');
      return [];
    }
  }

  // 3. Class Teacher Fetch Student Leaves for their assigned Class
  Future<Map<String, dynamic>> fetchClassStudentLeaves() async {
    try {
      final response = await _httpHelper.get(
        ApiEndpoints.teacherClassStudentsLeave,
      );
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map) {
          final isClassTeacher = resData['isClassTeacher'] == true;
          final rawList = resData['data'] is List
              ? resData['data'] as List
              : [];
          final leaves = rawList
              .map((e) => LeaveModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          return {'isClassTeacher': isClassTeacher, 'leaves': leaves};
        }
      }
      return {'isClassTeacher': false, 'leaves': <LeaveModel>[]};
    } catch (e) {
      debugPrint('Error in fetchClassStudentLeaves: $e');
      return {'isClassTeacher': false, 'leaves': <LeaveModel>[]};
    }
  }

  // 4. Fast Urgent Pending Count
  Future<Map<String, dynamic>> fetchPendingLeaveCounts() async {
    try {
      final response = await _httpHelper.get(
        ApiEndpoints.teacherPendingLeaveCount,
      );
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map && resData['data'] is Map) {
          return Map<String, dynamic>.from(resData['data']);
        }
      }
      return {
        'pendingStudentsCount': 0,
        'ownPendingCount': 0,
        'hasUrgent': false,
      };
    } catch (e) {
      debugPrint('Error in fetchPendingLeaveCounts: $e');
      return {
        'pendingStudentsCount': 0,
        'ownPendingCount': 0,
        'hasUrgent': false,
      };
    }
  }

  // 5. Fetch Leave Categories dynamically from Server
  Future<List<String>> fetchLeaveCategories(bool isStudent) async {
    try {
      final roleParam = isStudent ? 'STUDENT' : 'TEACHER';
      final response = await _httpHelper.get(
        '${ApiEndpoints.leaveCategories}?applicableTo=$roleParam',
      );
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        List<dynamic> list = [];
        if (resData is Map && resData['data'] is List) {
          list = resData['data'];
        } else if (resData is List) {
          list = resData;
        }
        final names = list
            .map((e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
            .where((name) => name.isNotEmpty)
            .toList();
        if (names.isNotEmpty) return names;
      }
    } catch (e) {
      debugPrint('Error in fetchLeaveCategories: $e');
    }
    // Fallback defaults if offline or empty
    return isStudent
        ? [
            'Sick Leave',
            'Medical / Doctor Appointment',
            'Family Event',
            'Emergency Leave',
            'Religious / Festival',
            'Other',
          ]
        : [
            'Sick Leave',
            'Casual / Work Leave',
            'Medical / Emergency',
            'Maternity / Paternity',
            'Festival / Religious',
            'Other',
          ];
  }

  // 6. Apply for Student Leave
  Future<(bool, String?)> applyStudentLeave(LeaveModel leave) async {
    try {
      final payload = {
        'leaveType': leave.leaveType,
        'startDate': leave.startDate.toIso8601String().split('T')[0],
        'endDate': leave.endDate.toIso8601String().split('T')[0],
        'reason': leave.reason,
        'isUrgent': leave.isUrgent,
        if (leave.attachmentUrl != null) 'attachmentUrl': leave.attachmentUrl,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.studentLeave,
        data: payload,
      );

      final message = response.error ?? (response.data is Map ? response.data['message']?.toString() : null);
      return (response.isSuccess, message);
    } catch (e) {
      debugPrint('Error in applyStudentLeave: $e');
      return (false, e.toString());
    }
  }

  // 7. Apply for Teacher / Staff Leave
  Future<(bool, String?)> applyTeacherLeave(LeaveModel leave) async {
    try {
      final payload = {
        'action': 'apply',
        'leaveType': leave.leaveType,
        'startDate': leave.startDate.toIso8601String().split('T')[0],
        'endDate': leave.endDate.toIso8601String().split('T')[0],
        'reason': leave.reason,
        'isUrgent': leave.isUrgent,
        if (leave.attachmentUrl != null) 'attachmentUrl': leave.attachmentUrl,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.teacherLeave,
        data: payload,
      );

      final message = response.error ?? (response.data is Map ? response.data['message']?.toString() : null);
      return (response.isSuccess, message);
    } catch (e) {
      debugPrint('Error in applyTeacherLeave: $e');
      return (false, e.toString());
    }
  }

  // 7. Teacher Review Student Leave
  Future<bool> reviewStudentLeave({
    required String leaveId,
    required String status,
    String? remarks,
  }) async {
    try {
      final payload = {
        'action': 'review_student',
        'leaveId': leaveId,
        'status': status,
        'remarks': remarks,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.teacherLeave,
        data: payload,
      );

      return response.isSuccess;
    } catch (e) {
      debugPrint('Error in reviewStudentLeave: $e');
      return false;
    }
  }

  // 8. Update Pending Leave (Student or Teacher)
  Future<(bool, String?)> updateLeave(LeaveModel leave, bool isStudent) async {
    try {
      final endpoint = isStudent ? ApiEndpoints.studentLeave : ApiEndpoints.teacherLeave;
      final payload = {
        'leaveId': leave.id,
        'leaveType': leave.leaveType,
        'startDate': leave.startDate.toIso8601String().split('T')[0],
        'endDate': leave.endDate.toIso8601String().split('T')[0],
        'reason': leave.reason,
        'isUrgent': leave.isUrgent,
        if (leave.attachmentUrl != null) 'attachmentUrl': leave.attachmentUrl,
      };

      final response = await _httpHelper.put(
        endpoint,
        data: payload,
      );

      final message = response.error ?? (response.data is Map ? response.data['message']?.toString() : null);
      return (response.isSuccess, message);
    } catch (e) {
      debugPrint('Error in updateLeave: $e');
      return (false, e.toString());
    }
  }

  // 9. Cancel / Delete Pending Leave (Student or Teacher)
  Future<bool> cancelLeave(String leaveId, bool isStudent) async {
    try {
      final endpoint = isStudent ? ApiEndpoints.studentLeave : ApiEndpoints.teacherLeave;
      final response = await _httpHelper.delete(
        '$endpoint?id=$leaveId',
      );
      return response.isSuccess;
    } catch (e) {
      debugPrint('Error in cancelLeave: $e');
      return false;
    }
  }

  // 10. Admin Fetch All School Leaves (Staff + Students) with Stats
  Future<Map<String, dynamic>> fetchAdminLeaves({
    String type = 'all',
    String status = 'ALL',
    String search = '',
  }) async {
    try {
      final params = <String>['type=$type', 'status=$status'];
      if (search.trim().isNotEmpty) {
        params.add('search=${Uri.encodeQueryComponent(search.trim())}');
      }
      final response = await _httpHelper.get(
        '${ApiEndpoints.adminLeave}?${params.join('&')}',
      );
      if (response.isSuccess && response.data is Map) {
        final resData = response.data as Map;
        final rawList = resData['data'] is List ? resData['data'] as List : [];
        final leaves = rawList
            .map((e) => LeaveModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        final stats = resData['stats'] is Map
            ? Map<String, dynamic>.from(resData['stats'] as Map)
            : <String, dynamic>{};
        return {'leaves': leaves, 'stats': stats};
      }
      return {'leaves': <LeaveModel>[], 'stats': <String, dynamic>{}};
    } catch (e) {
      debugPrint('Error in fetchAdminLeaves: $e');
      return {'leaves': <LeaveModel>[], 'stats': <String, dynamic>{}};
    }
  }

  // 11. Admin Review Any Leave (Staff or Student)
  Future<bool> reviewAdminLeave({
    required String leaveId,
    required String status,
    String? remarks,
  }) async {
    try {
      final response = await _httpHelper.post(
        ApiEndpoints.adminLeave,
        data: {
          'leaveId': leaveId,
          'status': status,
          if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
        },
      );
      return response.isSuccess;
    } catch (e) {
      debugPrint('Error in reviewAdminLeave: $e');
      return false;
    }
  }

  // Backward compatibility alias
  Future<bool> cancelStudentLeave(String leaveId) => cancelLeave(leaveId, true);
}
