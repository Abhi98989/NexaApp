import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/t_http_helper.dart';
import '../model/feedback_model.dart';

class FeedbackRepository {
  final THttpHelper _httpHelper;

  FeedbackRepository({THttpHelper? httpHelper})
      : _httpHelper = httpHelper ?? THttpHelper();

  Future<List<FeedbackModel>> fetchFeedbacks({
    String view = 'all',
    String category = 'ALL',
    String status = 'ALL',
    String search = '',
  }) async {
    try {
      final queryParams = <String, String>{
        'view': view,
        'category': category,
        'status': status,
        if (search.isNotEmpty) 'search': search,
      };

      final queryString = Uri(queryParameters: queryParams).query;
      final endpoint = '${ApiEndpoints.feedbacks}?$queryString';

      final response = await _httpHelper.get(endpoint);

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        List<dynamic> list = [];
        if (resData is Map && resData['data'] is List) {
          list = resData['data'];
        } else if (resData is List) {
          list = resData;
        }
        return list
            .map((item) => FeedbackModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetchFeedbacks: $e');
      return [];
    }
  }

  Future<FeedbackModel?> fetchFeedbackDetail(String id) async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.feedbackDetail(id));

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map && resData['data'] != null) {
          return FeedbackModel.fromJson(Map<String, dynamic>.from(resData['data']));
        } else if (resData is Map) {
          return FeedbackModel.fromJson(Map<String, dynamic>.from(resData));
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error fetchFeedbackDetail: $e');
      return null;
    }
  }

  Future<List<FeedbackReplyModel>> fetchReplies(String id) async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.feedbackReplies(id));

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        List<dynamic> list = [];
        if (resData is Map && resData['data'] is List) {
          list = resData['data'];
        } else if (resData is List) {
          list = resData;
        }
        return list
            .map((r) => FeedbackReplyModel.fromJson(Map<String, dynamic>.from(r)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetchReplies: $e');
      return [];
    }
  }

  Future<FeedbackReplyModel?> postReply(String id, String message) async {
    try {
      final response = await _httpHelper.post(
        ApiEndpoints.feedbackReplies(id),
        data: {'message': message},
      );

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map && resData['data'] != null) {
          return FeedbackReplyModel.fromJson(Map<String, dynamic>.from(resData['data']));
        } else if (resData is Map) {
          return FeedbackReplyModel.fromJson(Map<String, dynamic>.from(resData));
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error postReply: $e');
      return null;
    }
  }

  Future<bool> submitFeedback({
    required String targetType,
    String? targetUserId,
    required String category,
    String topic = 'GENERAL',
    required String title,
    required String description,
    double? rating,
    String priority = 'MEDIUM',
    bool isAnonymous = false,
  }) async {
    try {
      final payload = {
        'targetType': targetType,
        'targetUserId': targetUserId,
        'category': category,
        'topic': topic,
        'title': title,
        'description': description,
        if (rating != null) 'rating': rating.toInt(),
        'priority': priority,
        'isAnonymous': isAnonymous,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.feedbacks,
        data: payload,
      );

      return response.isSuccess;
    } catch (e) {
      debugPrint('Error submitFeedback: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> fetchOptions() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.feedbackOptions);

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map && resData['data'] is Map) {
          return Map<String, dynamic>.from(resData['data']);
        } else if (resData is Map) {
          return Map<String, dynamic>.from(resData);
        }
      }
      return {};
    } catch (e) {
      debugPrint('Error fetchOptions: $e');
      return {};
    }
  }
}
