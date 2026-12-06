import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
class ChatRoomModel {
  final String id;
  final String partnerUserId;
  final String partnerName;
  final String? partnerAvatar;
  final String? partnerRole;
  final String? partnerInstitutionName;
  final String? lastMessageText;
  final DateTime? lastMessageTime;
  final int unreadCount;

  ChatRoomModel({
    required this.id,
    required this.partnerUserId,
    required this.partnerName,
    this.partnerAvatar,
    this.partnerRole,
    this.partnerInstitutionName,
    this.lastMessageText,
    this.lastMessageTime,
    this.unreadCount = 0,
  });

  static String? sanitizeUrl(dynamic raw) {
    if (raw == null) return null;
    final str = raw.toString().trim();
    if (str.isEmpty || str == 'null') return null;
    if (str.startsWith('http://') || str.startsWith('https://')) return str;
    return '${ApiEndpoints.origin}${str.startsWith('/') ? '' : '/'}$str';
  }

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    DateTime? msgTime;
    if (json['last_message_at'] != null) {
      msgTime = DateTime.tryParse(json['last_message_at'].toString());
    } else if (json['lastMessageTime'] != null) {
      msgTime = DateTime.tryParse(json['lastMessageTime'].toString());
    }
    return ChatRoomModel(
      id: json['id']?.toString() ?? '',
      partnerUserId:
          (json['partner_user_id'] ??
                  json['partnerUserId'] ??
                  json['recipientId'] ??
                  '')
              .toString(),
      partnerName:
          (json['partner_name'] ??
                  json['partnerName'] ??
                  json['title'] ??
                  'Direct Chat')
              .toString(),
      partnerAvatar: sanitizeUrl(
        json['partner_avatar'] ?? json['partnerAvatar'],
      ),
      partnerRole: json['partner_role'] ?? json['partnerRole'],
      partnerInstitutionName:
          json['partner_institution_name'] ?? json['partnerInstitutionName'],
      lastMessageText:
          json['last_message_text'] ??
          json['lastMessageText'] ??
          json['lastMessage'],
      lastMessageTime: msgTime ?? DateTime.now(),
      unreadCount:
          int.tryParse(
            json['unread_count']?.toString() ??
                json['unreadCount']?.toString() ??
                '0',
          ) ??
          0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partner_user_id': partnerUserId,
      'partner_name': partnerName,
      'partner_avatar': partnerAvatar,
      'partner_role': partnerRole,
      'partner_institution_name': partnerInstitutionName,
      'last_message_text': lastMessageText,
      'last_message_at': lastMessageTime?.toIso8601String(),
      'unread_count': unreadCount,
    };
  }
}

class ChatContactModel {
  final String userId;
  final String name;
  final String role;
  final String? avatar;
  final String? institutionName;
  final String? subtitle;

  ChatContactModel({
    required this.userId,
    required this.name,
    required this.role,
    this.avatar,
    this.institutionName,
    this.subtitle,
  });

  factory ChatContactModel.fromJson(Map<String, dynamic> json) {
    return ChatContactModel(
      userId: (json['user_id'] ?? json['userId'] ?? json['id'] ?? '')
          .toString(),
      name: (json['name'] ?? json['full_name'] ?? json['fullName'] ?? 'User')
          .toString(),
      role: (json['role'] ?? json['role_code'] ?? 'MEMBER').toString(),
      avatar: ChatRoomModel.sanitizeUrl(
        json['avatar'] ?? json['avatar_url'] ?? json['profile_image_url'],
      ),
      institutionName: json['institution_name'] ?? json['institutionName'],
      subtitle: json['subtitle'],
    );
  }
}
