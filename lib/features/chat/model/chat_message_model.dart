import 'chat_room_model.dart';

class ChatMessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String? senderName;
  final String? senderAvatar;
  final String messageType;
  final String content;
  final String? attachmentUrl;
  final String? attachmentName;
  final DateTime timestamp;
  final bool isRead;

  ChatMessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.senderName,
    this.senderAvatar,
    this.messageType = 'TEXT',
    required this.content,
    this.attachmentUrl,
    this.attachmentName,
    required this.timestamp,
    this.isRead = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    DateTime? msgTime;
    if (json['created_at'] != null) {
      msgTime = DateTime.tryParse(json['created_at'].toString());
    } else if (json['timestamp'] != null) {
      msgTime = DateTime.tryParse(json['timestamp'].toString());
    }

    return ChatMessageModel(
      id: (json['id'] ?? '').toString(),
      conversationId: (json['conversation_id'] ?? json['roomId'] ?? '').toString(),
      senderId: (json['sender_user_id'] ?? json['senderId'] ?? '').toString(),
      senderName: json['sender_name'],
      senderAvatar: ChatRoomModel.sanitizeUrl(json['sender_avatar']),
      messageType: json['message_type'] ?? 'TEXT',
      content: (json['content'] ?? '').toString(),
      attachmentUrl: ChatRoomModel.sanitizeUrl(json['attachment_url']),
      attachmentName: json['attachment_name'],
      timestamp: msgTime ?? DateTime.now(),
      isRead: json['is_read'] ?? json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_user_id': senderId,
      'sender_name': senderName,
      'sender_avatar': senderAvatar,
      'message_type': messageType,
      'content': content,
      'attachment_url': attachmentUrl,
      'attachment_name': attachmentName,
      'created_at': timestamp.toIso8601String(),
      'is_read': isRead,
    };
  }
}
