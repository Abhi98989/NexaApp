class CommentModel {
  final String id;
  final String noticeId;
  final String? parentCommentId;
  final String authorName;
  final String authorRole; // 'Student • Class 8A', 'Principal Office'
  final String authorAvatarUrl;
  final String content;
  final String timeAgo;
  final DateTime? createdAt;
  final int likeCount;
  final bool isLiked;
  final bool isAuthor;

  const CommentModel({
    required this.id,
    this.noticeId = '',
    this.parentCommentId,
    required this.authorName,
    required this.authorRole,
    required this.authorAvatarUrl,
    required this.content,
    required this.timeAgo,
    this.createdAt,
    this.likeCount = 0,
    this.isLiked = false,
    this.isAuthor = false,
  });

  bool get isMine => isAuthor;

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    if (json['created_at'] != null) {
      parsedDate = DateTime.tryParse(json['created_at'].toString());
    }

    String computeTimeAgo(DateTime? date) {
      if (date == null) return 'Recently';
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${date.day}/${date.month}/${date.year}';
    }

    final likes = (json['like_count'] is num)
        ? (json['like_count'] as num).toInt()
        : int.tryParse(json['like_count']?.toString() ?? '0') ?? 0;

    // Database returns `comment_text` column from notice_comments table!
    final text = (json['comment_text'] ?? json['text'] ?? json['content'] ?? json['body'] ?? '').toString();

    final avatar = (json['author_avatar'] ?? json['author_avatar_url'] ?? json['profile_image_url'] ?? json['creator_avatar'] ?? '').toString();

    return CommentModel(
      id: (json['id'] ?? '').toString(),
      noticeId: (json['notice_id'] ?? '').toString(),
      parentCommentId: json['parent_comment_id']?.toString(),
      authorName: (json['author_name'] ?? 'User').toString(),
      authorRole: (json['author_role'] ?? 'Member').toString(),
      authorAvatarUrl: avatar,
      content: text,
      timeAgo: computeTimeAgo(parsedDate),
      createdAt: parsedDate,
      likeCount: likes,
      isLiked: json['is_liked'] == true,
      isAuthor: json['is_author'] == true,
    );
  }

  CommentModel copyWith({
    int? likeCount,
    bool? isLiked,
  }) {
    return CommentModel(
      id: id,
      noticeId: noticeId,
      parentCommentId: parentCommentId,
      authorName: authorName,
      authorRole: authorRole,
      authorAvatarUrl: authorAvatarUrl,
      content: content,
      timeAgo: timeAgo,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      isAuthor: isAuthor,
    );
  }
}
