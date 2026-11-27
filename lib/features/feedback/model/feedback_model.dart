enum FeedbackCategory {
  compliment,
  feedback,
  complaint,
}

enum FeedbackPriority {
  low,
  medium,
  high,
  urgent,
}

enum FeedbackStatus {
  open,
  inProgress,
  resolved,
  closed,
}

class FeedbackReplyModel {
  final String id;
  final String feedbackId;
  final String authorUserId;
  final String authorRole;
  final String authorName;
  final String? authorAvatar;
  final String message;
  final DateTime createdAt;

  FeedbackReplyModel({
    required this.id,
    required this.feedbackId,
    required this.authorUserId,
    required this.authorRole,
    required this.authorName,
    this.authorAvatar,
    required this.message,
    required this.createdAt,
  });

  factory FeedbackReplyModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is DateTime) return val;
      return DateTime.tryParse(val.toString()) ?? DateTime.now();
    }

    return FeedbackReplyModel(
      id: json['id']?.toString() ?? '',
      feedbackId: json['feedback_id']?.toString() ?? '',
      authorUserId: json['author_user_id']?.toString() ?? '',
      authorRole: json['author_role']?.toString() ?? 'USER',
      authorName: json['author_name']?.toString() ?? 'User',
      authorAvatar: json['author_avatar']?.toString(),
      message: json['message']?.toString() ?? '',
      createdAt: parseDate(json['created_at']),
    );
  }
}

class FeedbackModel {
  final String id;
  final String senderUserId;
  final String senderRole;
  final String senderName;
  final String? senderAvatar;
  final bool isAnonymous;
  final String targetType;
  final String? targetUserId;
  final String? targetName;
  final String? targetAvatar;
  final String category; // 'COMPLIMENT', 'FEEDBACK', 'COMPLAINT'
  final String topic;
  final String title;
  final String description;
  final double? rating;
  final String priority; // 'LOW', 'MEDIUM', 'HIGH', 'URGENT'
  final String status; // 'OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED'
  final String? adminNotes;
  final int repliesCount;
  final DateTime createdAt;
  final List<FeedbackReplyModel> replies;

  FeedbackModel({
    required this.id,
    required this.senderUserId,
    required this.senderRole,
    required this.senderName,
    this.senderAvatar,
    this.isAnonymous = false,
    required this.targetType,
    this.targetUserId,
    this.targetName,
    this.targetAvatar,
    required this.category,
    this.topic = 'GENERAL',
    required this.title,
    required this.description,
    this.rating,
    this.priority = 'MEDIUM',
    this.status = 'OPEN',
    this.adminNotes,
    this.repliesCount = 0,
    required this.createdAt,
    this.replies = const [],
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is DateTime) return val;
      return DateTime.tryParse(val.toString()) ?? DateTime.now();
    }

    double? parseRating(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString());
    }

    var repliesList = <FeedbackReplyModel>[];
    if (json['replies'] != null && json['replies'] is List) {
      repliesList = (json['replies'] as List)
          .map((r) => FeedbackReplyModel.fromJson(r))
          .toList();
    }

    return FeedbackModel(
      id: json['id']?.toString() ?? '',
      senderUserId: json['sender_user_id']?.toString() ?? '',
      senderRole: json['sender_role']?.toString() ?? 'STUDENT',
      senderName: json['sender_name']?.toString() ?? 'Anonymous',
      senderAvatar: json['sender_avatar']?.toString(),
      isAnonymous: json['is_anonymous'] == true,
      targetType: json['target_type']?.toString() ?? 'TEACHER',
      targetUserId: json['target_user_id']?.toString(),
      targetName: json['target_name']?.toString(),
      targetAvatar: json['target_avatar']?.toString(),
      category: (json['category']?.toString() ?? 'FEEDBACK').toUpperCase(),
      topic: json['topic']?.toString() ?? 'GENERAL',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      rating: parseRating(json['rating']),
      priority: (json['priority']?.toString() ?? 'MEDIUM').toUpperCase(),
      status: (json['status']?.toString() ?? 'OPEN').toUpperCase(),
      adminNotes: json['admin_notes']?.toString(),
      repliesCount: int.tryParse(json['replies_count']?.toString() ?? '0') ?? repliesList.length,
      createdAt: parseDate(json['created_at']),
      replies: repliesList,
    );
  }
}
