import 'package:flutter/foundation.dart';
import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:sikshya_nexa/core/network/network_exceptions.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import '../model/chat_room_model.dart';
import '../model/chat_message_model.dart';

class ChatRepository {
  final THttpHelper _httpHelper = THttpHelper();

  Future<List<ChatRoomModel>> fetchChatRooms() async {
    final response = await _httpHelper.get(ApiEndpoints.chatConversations);
    if (!response.isSuccess) {
      throw NetworkException(
        response.error ?? 'Failed to load conversations',
        statusCode: response.statusCode,
      );
    }
    if (response.data != null) {
      final resData = response.data;
      final list = (resData is Map && resData['data'] is List)
          ? resData['data'] as List
          : (resData is List ? resData : []);
      return list
          .map((item) => ChatRoomModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  Future<List<ChatMessageModel>> fetchMessages(String conversationId) async {
    final response = await _httpHelper.get(ApiEndpoints.chatMessages(conversationId));
    if (!response.isSuccess) {
      throw NetworkException(
        response.error ?? 'Failed to load messages',
        statusCode: response.statusCode,
      );
    }
    if (response.data != null) {
      final resData = response.data;
      final list = (resData is Map && resData['data'] is List)
          ? resData['data'] as List
          : (resData is List ? resData : []);
      return list
          .map((item) => ChatMessageModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  Future<ChatMessageModel?> sendMessage({
    required String conversationId,
    required String content,
    String? attachmentUrl,
    String? attachmentName,
  }) async {
    try {
      final payload = {
        'content': content,
        'messageType': attachmentUrl != null ? 'FILE' : 'TEXT',
        'attachmentUrl': attachmentUrl,
        'attachmentName': attachmentName,
      };

      final response = await _httpHelper.post(
        ApiEndpoints.chatMessages(conversationId),
        data: payload,
      );

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final dataMap = (resData is Map && resData['data'] is Map)
            ? resData['data'] as Map
            : (resData is Map ? resData : null);
        if (dataMap != null) {
          return ChatMessageModel.fromJson(Map<String, dynamic>.from(dataMap));
        }
      }
      return null;
    } catch (e) {
      debugPrint("ChatRepository.sendMessage error: $e");
      return null;
    }
  }

  Future<List<ChatContactModel>> fetchRecipients({String search = ''}) async {
    try {
      String endpoint = ApiEndpoints.chatRecipients;
      if (search.trim().isNotEmpty) {
        endpoint += '?search=${Uri.encodeComponent(search.trim())}';
      }

      final response = await _httpHelper.get(endpoint);
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        final list = (resData is Map && resData['data'] is List)
            ? resData['data'] as List
            : (resData is List ? resData : []);
        return list.map((item) => ChatContactModel.fromJson(Map<String, dynamic>.from(item))).toList();
      }
      return [];
    } catch (e) {
      debugPrint("ChatRepository.fetchRecipients error: $e");
      return [];
    }
  }

  Future<String?> createConversation(String recipientUserId) async {
    try {
      final response = await _httpHelper.post(
        ApiEndpoints.chatConversations,
        data: {'recipientUserId': recipientUserId},
      );

      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map && resData['data'] is Map) {
          return resData['data']['conversationId']?.toString();
        }
      }
      return null;
    } catch (e) {
      debugPrint("ChatRepository.createConversation error: $e");
      return null;
    }
  }

  Future<int> fetchTotalUnreadCount() async {
    try {
      final response = await _httpHelper.get(ApiEndpoints.chatUnreadCount);
      if (response.isSuccess && response.data != null) {
        final resData = response.data;
        if (resData is Map) {
          return int.tryParse(resData['totalUnread']?.toString() ?? '0') ?? 0;
        }
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}
