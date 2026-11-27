class NoticeModel {
  final String id;
  final String category; // 'OFFICIAL', 'ACADEMIC', 'EVENT', 'EXAM', 'HOLIDAY', 'URGENT', 'GENERAL', 'CLASS_UPDATE'
  final String priority; // 'LOW', 'NORMAL', 'HIGH', 'URGENT'
  final String authorName;
  final String authorRole; // 'Principal Office', 'Class Teacher', etc.
  final String authorAvatarUrl;
  final bool isAuthorVerified;
  final String timeAgo;
  final DateTime? createdAt;
  
  final String title;
  final String? subheading;
  final String description; // body
  
  // Target & Context
  final String audienceType;
  final String? className;
  final String? sectionName;
  final String? institutionName;
  final bool isPublic;
  final bool isMine;
  
  // Attachments
  final String? imageUrl;
  final String? attachmentUrl;
  final String? pdfName;
  final String? pdfSize;
  
  // Event Specific Details
  final String? eventDate;
  final String? reopenDate;
  final String? targetAudience;
  
  // Engagement
  final int reactionCount;
  final int commentCount;
  final int shareCount;
  
  // State
  final bool isPinned;
  final bool isSaved;
  final bool isAcknowledged;
  final bool isReacted;

  const NoticeModel({
    required this.id,
    required this.category,
    this.priority = 'NORMAL',
    required this.authorName,
    required this.authorRole,
    required this.authorAvatarUrl,
    this.isAuthorVerified = false,
    required this.timeAgo,
    this.createdAt,
    required this.title,
    this.subheading,
    required this.description,
    this.audienceType = 'ALL',
    this.className,
    this.sectionName,
    this.institutionName,
    this.isPublic = false,
    this.isMine = false,
    this.imageUrl,
    this.attachmentUrl,
    this.pdfName,
    this.pdfSize,
    this.eventDate,
    this.reopenDate,
    this.targetAudience,
    this.reactionCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.isPinned = false,
    this.isSaved = false,
    this.isAcknowledged = false,
    this.isReacted = false,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    final rawCategory = (json['category'] ?? 'GENERAL').toString().toUpperCase();
    final rawPriority = (json['priority'] ?? 'NORMAL').toString().toUpperCase();
    
    // Parse time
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
      if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
      return '${date.day}/${date.month}/${date.year}';
    }

    final img = json['image_url']?.toString();
    final attach = json['attachment_url']?.toString();

    String? pdfN;
    String? pdfS;
    if (attach != null && attach.isNotEmpty) {
      pdfN = attach.split('/').last;
      if (pdfN.contains('?')) pdfN = pdfN.split('?').first;
      pdfS = 'PDF Document';
    }

    final likes = (json['likes_count'] is num)
        ? (json['likes_count'] as num).toInt()
        : int.tryParse(json['likes_count']?.toString() ?? '0') ?? 0;

    final comments = (json['comments_count'] is num)
        ? (json['comments_count'] as num).toInt()
        : int.tryParse(json['comments_count']?.toString() ?? '0') ?? 0;

    final shares = (json['shares_count'] is num)
        ? (json['shares_count'] as num).toInt()
        : int.tryParse(json['shares_count']?.toString() ?? '0') ?? 0;

    final hasLiked = json['has_liked'] == true || json['has_liked'] == 'true' || json['has_liked'] == 1;
    final isMine = json['is_mine'] == true || json['is_mine'] == 'true' || json['is_mine'] == 1;

    String authorName = (json['creator_name'] ?? json['author_name'] ?? json['institution_name'] ?? 'School Admin').toString();
    String authorRole = (json['creator_role'] ?? json['author_role'] ?? 'Administration').toString();
    if (json['class_name'] != null) {
      authorRole = '${json['class_name']}${json['section_name'] != null ? ' - ${json['section_name']}' : ''}';
    }

    return NoticeModel(
      id: (json['id'] ?? '').toString(),
      category: rawCategory,
      priority: rawPriority,
      authorName: authorName,
      authorRole: authorRole,
      authorAvatarUrl: (json['creator_avatar'] ?? json['author_avatar_url'] ?? json['author_avatar'] ?? json['profile_image_url'] ?? json['avatar_url'] ?? '').toString(),
      isAuthorVerified: rawCategory == 'OFFICIAL' || authorRole.toLowerCase().contains('admin') || authorRole.toLowerCase().contains('principal'),
      timeAgo: computeTimeAgo(parsedDate),
      createdAt: parsedDate,
      title: (json['title'] ?? '').toString(),
      subheading: json['subheading']?.toString(),
      description: (json['body'] ?? json['description'] ?? '').toString(),
      audienceType: (json['audience_type'] ?? 'ALL').toString(),
      className: json['class_name']?.toString(),
      sectionName: json['section_name']?.toString(),
      institutionName: json['institution_name']?.toString(),
      isPublic: json['is_public'] == true || json['is_public'] == 'true' || json['is_public'] == 1,
      isMine: isMine,
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
      attachmentUrl: (attach != null && attach.isNotEmpty) ? attach : null,
      pdfName: pdfN,
      pdfSize: pdfS,
      eventDate: json['event_date']?.toString(),
      reopenDate: json['reopen_date']?.toString(),
      targetAudience: json['target_audience']?.toString() ?? (json['audience_type'] != null ? 'For ${json['audience_type']}' : null),
      reactionCount: likes,
      commentCount: comments,
      shareCount: shares,
      isPinned: json['is_pinned'] == true || rawPriority == 'URGENT',
      isSaved: json['is_saved'] == true,
      isAcknowledged: json['is_acknowledged'] == true,
      isReacted: hasLiked,
    );
  }

  NoticeModel copyWith({
    bool? isSaved,
    bool? isAcknowledged,
    bool? isReacted,
    int? reactionCount,
    int? commentCount,
    int? shareCount,
  }) {
    return NoticeModel(
      id: id,
      category: category,
      priority: priority,
      authorName: authorName,
      authorRole: authorRole,
      authorAvatarUrl: authorAvatarUrl,
      isAuthorVerified: isAuthorVerified,
      timeAgo: timeAgo,
      createdAt: createdAt,
      title: title,
      subheading: subheading,
      description: description,
      audienceType: audienceType,
      className: className,
      sectionName: sectionName,
      institutionName: institutionName,
      isPublic: isPublic,
      isMine: isMine,
      imageUrl: imageUrl,
      attachmentUrl: attachmentUrl,
      pdfName: pdfName,
      pdfSize: pdfSize,
      eventDate: eventDate,
      reopenDate: reopenDate,
      targetAudience: targetAudience,
      reactionCount: reactionCount ?? this.reactionCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      isPinned: isPinned,
      isSaved: isSaved ?? this.isSaved,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      isReacted: isReacted ?? this.isReacted,
    );
  }
}
