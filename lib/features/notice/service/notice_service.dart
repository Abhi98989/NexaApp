import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import '../model/notice_model.dart';
import '../model/comment_model.dart';
import '../model/create_notice_dto.dart';

class NoticeService {
  final THttpHelper _httpHelper;

  NoticeService({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  bool? _canPublish;
  bool? get canPublish => _canPublish;

  // 1. Fetch Student Notices
  Future<List<NoticeModel>> fetchStudentNotices() async {
    try {
      _canPublish = false;
      final response = await _httpHelper.get(ApiEndpoints.studentNotices);

      if (response.data != null && response.data is Map) {
        final map = response.data as Map;
        final list = map['data'] as List? ?? [];
        try {
          LocalStorage().saveData('cached_notices', jsonEncode(list));
        } catch (_) {}
        return list.map((e) => NoticeModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      } else if (response.data != null && response.data is List) {
        final list = response.data as List;
        try {
          LocalStorage().saveData('cached_notices', jsonEncode(list));
        } catch (_) {}
        return list
            .map((e) => NoticeModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching student notices: $e. Checking cache.');
      final cached = _getCachedNotices();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  // 2. Fetch Teacher Notices
  Future<List<NoticeModel>> fetchTeacherNotices() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.teacherNotices);

      if (response.data != null && response.data is Map) {
        final map = response.data as Map;
        if (map['can_publish'] != null) {
          _canPublish = map['can_publish'] == true;
        }
        final list = map['data'] as List? ?? [];
        try {
          LocalStorage().saveData('cached_notices', jsonEncode(list));
        } catch (_) {}
        return list.map((e) => NoticeModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      } else if (response.data != null && response.data is List) {
        final list = response.data as List;
        try {
          LocalStorage().saveData('cached_notices', jsonEncode(list));
        } catch (_) {}
        return list
            .map((e) => NoticeModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching teacher notices: $e. Checking cache.');
      final cached = _getCachedNotices();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  // 3. Fetch Admin Notices
  Future<List<NoticeModel>> fetchAdminNotices() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.adminNotices);
      if (response.data != null && response.data is Map) {
        final map = response.data as Map;
        if (map['can_publish'] != null) {
          _canPublish = map['can_publish'] == true;
        } else {
          _canPublish = true;
        }
        final list = map['data'] as List? ?? [];
        try {
          LocalStorage().saveData('cached_notices', jsonEncode(list));
        } catch (_) {}
        return list.map((e) => NoticeModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      }
      _canPublish = true;
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching admin notices: $e. Checking cache.');
      final cached = _getCachedNotices();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  List<NoticeModel> _getCachedNotices() {
    try {
      final cachedStr = LocalStorage().getDataSync('cached_notices');
      if (cachedStr is String && cachedStr.isNotEmpty) {
        final list = jsonDecode(cachedStr) as List;
        return list.map((e) => NoticeModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      }
    } catch (_) {}
    return [];
  }

  // 4. Toggle Reaction
  Future<bool> toggleReaction(String noticeId, {String reactionType = 'LIKE'}) async {
    try {
      final response = await _httpHelper.post(
        ApiEndpoints.noticeReact(noticeId),
        data: {'reaction_type': reactionType},
      );
      if (response.data != null && response.data is Map) {
        return response.data['reacted'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('❌ Error toggling reaction: $e');
      rethrow;
    }
  }

  // 5. Fetch Comments
  Future<List<CommentModel>> fetchComments(String noticeId) async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.noticeComments(noticeId));
      if (response.data != null && response.data is Map) {
        final list = response.data['data'] as List? ?? [];
        return list.map((e) => CommentModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      } else if (response.data != null && response.data is List) {
        return (response.data as List)
            .map((e) => CommentModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching comments: $e');
      rethrow;
    }
  }

  // 6. Post Comment
  Future<CommentModel> postComment(String noticeId, String text, {String? parentCommentId}) async {
    try {
      final Map<String, dynamic> payload = {'text': text};
      if (parentCommentId != null && parentCommentId.isNotEmpty) {
        payload['parent_comment_id'] = parentCommentId;
      }
      final response = await _httpHelper.post(
        ApiEndpoints.noticeComments(noticeId),
        data: payload,
      );
      if (response.data != null && response.data is Map) {
        final data = response.data['data'] ?? response.data;
        return CommentModel.fromJson(Map<String, dynamic>.from(data as Map));
      }
      throw Exception('Failed to parse posted comment');
    } catch (e) {
      debugPrint('❌ Error posting comment: $e');
      rethrow;
    }
  }

  // 7. Delete Comment
  Future<void> deleteComment(String noticeId, String commentId) async {
    try {
      await _httpHelper.delete('${ApiEndpoints.noticeComments(noticeId)}?comment_id=$commentId');
    } catch (e) {
      debugPrint('❌ Error deleting comment: $e');
      rethrow;
    }
  }

  // 8. Log Share
  Future<void> logShare(String noticeId) async {
    try {
      await _httpHelper.post(ApiEndpoints.noticeShare(noticeId), data: {});
    } catch (e) {
      debugPrint('❌ Error logging notice share: $e');
    }
  }

  // 9. Upload File (Image / Document)
  Future<String> uploadNoticeFile(String filePath) async {
    try {
      final response = await _httpHelper.uploadFile(ApiEndpoints.fileUpload, filePath);
      if (response.data != null && response.data is Map) {
        final data = response.data['data'] ?? response.data;
        return (data['url'] ?? '').toString();
      }
      throw Exception('Failed to upload file');
    } catch (e) {
      debugPrint('❌ Error uploading notice file: $e');
      rethrow;
    }
  }

  // 10. Create Notice
  Future<NoticeModel> createNotice(CreateNoticeDto dto) async {
    try {
      final response = await _httpHelper.post(
        ApiEndpoints.adminNotices,
        data: dto.toJson(),
      );
      if (response.data != null && response.data is Map) {
        final data = response.data['data'] ?? response.data;
        return NoticeModel.fromJson(Map<String, dynamic>.from(data as Map));
      }
      throw Exception('Failed to create notice');
    } catch (e) {
      debugPrint('❌ Error creating notice: $e');
      rethrow;
    }
  }

  // 11. Update Notice
  Future<void> updateNotice(String noticeId, CreateNoticeDto dto) async {
    try {
      final response = await _httpHelper.put(
        ApiEndpoints.adminNoticeDetail(noticeId),
        data: dto.toJson(),
      );
      if (response.data != null && response.data is Map && response.data['success'] == false) {
        throw Exception(response.data['message'] ?? 'Failed to update notice');
      }
    } catch (e) {
      debugPrint('❌ Error updating notice: $e');
      rethrow;
    }
  }

  // 12. Delete Notice
  Future<void> deleteNotice(String noticeId) async {
    try {
      await _httpHelper.delete(ApiEndpoints.adminNoticeDetail(noticeId));
    } catch (e) {
      debugPrint('❌ Error deleting notice: $e');
      rethrow;
    }
  }
}
