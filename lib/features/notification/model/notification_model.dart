import 'package:sikshya_nexa/core/constants/api_endpoints.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/shared/enums/user_role.dart';

class NotificationModel {
  final String id;
  final String actorName;
  final String actorAvatarUrl;
  final String actionText;
  final String targetText;
  final String timeAgo;
  final bool isRead;
  final String type;
  final DateTime? createdAt;
  final String? relatedEntityType;
  final String? relatedEntityId;
  final String? imageUrl;
  final String? rawActorRole;

  const NotificationModel({
    required this.id,
    required this.actorName,
    this.actorAvatarUrl = '',
    required this.actionText,
    required this.targetText,
    required this.timeAgo,
    this.isRead = false,
    required this.type,
    this.createdAt,
    this.relatedEntityType,
    this.relatedEntityId,
    this.imageUrl,
    this.rawActorRole,
  });

  String get title => actorName;
  String get message => targetText;

  /// Discovers who generated or is the subject of this notification:
  /// Uses the canonical UserRole enum (schoolAdmin, teacher, student, parent, accountant, librarian, superAdmin).
  UserRole get actorRole {
    final t = type.toLowerCase();
    final cleanT = cleanTitle.toLowerCase();
    final rType = (relatedEntityType ?? '').toLowerCase();

    // 0. Teacher remarks & Feedback from teacher: Always Teacher
    if (cleanT.contains('teacher remark') ||
        cleanT.contains('teacher') ||
        (t.contains('feedback') && !cleanT.contains('admin')) ||
        (rType.contains('feedback') && !cleanT.contains('admin'))) {
      return UserRole.teacher;
    }

    if (rawActorRole != null && rawActorRole!.isNotEmpty) {
      final parsed = UserRole.fromString(rawActorRole!);
      // If server returned schoolAdmin for a teacher remark, correct it
      if (parsed == UserRole.schoolAdmin &&
          (cleanT.contains('teacher') ||
              cleanT.contains('remark') ||
              t.contains('feedback') ||
              rType.contains('feedback'))) {
        return UserRole.teacher;
      }
      return parsed;
    }

    // 1. Library
    if (t.contains('library') ||
        t.contains('book') ||
        rType.contains('library') ||
        rType.contains('book')) {
      return UserRole.librarian;
    }

    // 2. Fees / Accountant
    if (t.contains('fee') ||
        t.contains('invoice') ||
        t.contains('payment') ||
        rType.contains('fee')) {
      return UserRole.accountant;
    }

    // 3. Student (student attendance, exam results/grades, student remarks)
    if (t.contains('student') ||
        cleanT.contains('student') ||
        rType.contains('student')) {
      return UserRole.student;
    }

    // 4. Teacher (homework, teacher attendance, staff meetings, assignments)
    if (t.contains('teacher') ||
        cleanT.contains('teacher') ||
        t.contains('homework') ||
        t.contains('assignment') ||
        t.contains('meeting') ||
        rType.contains('homework') ||
        rType.contains('assignment') ||
        rType.contains('teacher') ||
        rType.contains('meeting')) {
      return UserRole.teacher;
    }

    // 5. Parent / Family
    if (t.contains('parent') || rType.contains('parent')) {
      return UserRole.parent;
    }

    // 6. Direct User chat / message
    if (t.contains('chat') ||
        t.contains('message') ||
        rType.contains('chat') ||
        rType.contains('message')) {
      return UserRole.student;
    }

    // 7. School Administration (notices, circulars, announcements, alerts, exams)
    return UserRole.schoolAdmin;
  }

  /// Alias for backward compatibility
  UserRole get actorType => actorRole;

  /// Human-friendly actor designation from UserRole
  String get actorTypeLabel => actorRole.label;

  /// Clean title stripped of leading emojis and status icons
  String get cleanTitle {
    final emojiRegex = RegExp(
      r'^[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE00}-\u{FE0F}\u{200D}\u{203C}\u{2049}\u{2122}\u{2194}-\u{21AA}\u{2300}-\u{23FF}\u{2B05}-\u{2B55}\s]+',
      unicode: true,
    );
    final cleaned = actorName.replaceFirst(emojiRegex, '').trim();
    return cleaned.isNotEmpty ? cleaned : actorName;
  }

  /// 2-letter uppercase initials for profile avatar fallback
  String get avatarInitials {
    final remarkMatch = RegExp(
      r'Teacher Remark from\s+([^•\n]+)',
      caseSensitive: false,
    ).firstMatch(cleanTitle);
    final text =
        (remarkMatch != null
            ? remarkMatch.group(1)?.trim()
            : cleanTitle.trim()) ??
        '';
    if (text.isEmpty) return 'N';
    final parts = text
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      final first = parts[0][0].toUpperCase();
      final second = parts[1][0].toUpperCase();
      return '$first$second';
    }
    return text.length >= 2
        ? text.substring(0, 2).toUpperCase()
        : text[0].toUpperCase();
  }

  /// Rich modern gradient for circular profile avatar background
  LinearGradient get avatarGradient {
    final t = type.toLowerCase();
    final cleanT = cleanTitle.toLowerCase();

    if (cleanT.contains('teacher') || actorRole == UserRole.teacher) {
      return const LinearGradient(
        colors: [Color(0xFF0284C7), Color(0xFF0369A1)], // Rich sky / ocean blue
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (t.contains('urgent') ||
        t.contains('emergency') ||
        t.contains('alert')) {
      return const LinearGradient(
        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (t.contains('meeting') || t.contains('live')) {
      return const LinearGradient(
        colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (t.contains('attendance')) {
      return const LinearGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (t.contains('notice') || t.contains('announcement')) {
      return const LinearGradient(
        colors: [Color(0xFF0D5C3A), Color(0xFF064E3B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (t.contains('exam') || t.contains('grade') || t.contains('result')) {
      return const LinearGradient(
        colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (t.contains('fee') || t.contains('invoice') || t.contains('payment')) {
      return const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF059669)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    return const LinearGradient(
      colors: [Color(0xFF334155), Color(0xFF1E293B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  /// Semantic badge icon placed in the bottom-right corner of the Facebook-style avatar
  IconData get badgeIcon {
    final t = type.toLowerCase();
    final cleanT = cleanTitle.toLowerCase();
    final rType = (relatedEntityType ?? '').toLowerCase();

    if (t.contains('feedback') ||
        cleanT.contains('teacher remark') ||
        rType.contains('feedback')) {
      return Icons.reviews_rounded;
    }
    if (t.contains('meeting') || t.contains('live')) {
      return Icons.videocam_rounded;
    }
    if (t.contains('notice') || t.contains('announcement')) {
      return Icons.campaign_rounded;
    }
    if (t.contains('attendance')) return Icons.check_rounded;
    if (t.contains('assignment') || t.contains('homework')) {
      return Icons.assignment_rounded;
    }
    if (t.contains('fee') ||
        t.contains('finance') ||
        t.contains('invoice') ||
        t.contains('payment')) {
      return Icons.receipt_long_rounded;
    }
    if (t.contains('exam') || t.contains('grade') || t.contains('result')) {
      return Icons.school_rounded;
    }
    if (t.contains('leave')) return Icons.event_busy_rounded;
    if (t.contains('library') || t.contains('book')) {
      return Icons.menu_book_rounded;
    }
    if (t.contains('timetable') || t.contains('substitution')) {
      return Icons.schedule_rounded;
    }
    if (t.contains('gallery')) return Icons.photo_library_rounded;
    if (t.contains('resource')) return Icons.folder_open_rounded;
    if (t.contains('chat') || t.contains('message')) {
      return Icons.chat_bubble_rounded;
    }
    if (t.contains('urgent') ||
        t.contains('emergency') ||
        t.contains('alert')) {
      return Icons.priority_high_rounded;
    }
    return Icons.notifications_rounded;
  }

  /// Human-readable category label
  String get categoryLabel {
    final t = type.toLowerCase();
    final cleanT = cleanTitle.toLowerCase();
    final rType = (relatedEntityType ?? '').toLowerCase();

    if (t.contains('feedback') ||
        cleanT.contains('teacher remark') ||
        rType.contains('feedback')) {
      return 'Feedback';
    }
    if (t.contains('meeting') || t.contains('live')) return 'Meeting';
    if (t.contains('notice') ||
        t.contains('announcement') ||
        t.contains('circular')) {
      return 'Notice';
    }
    if (t.contains('attendance')) return 'Attendance';
    if (t.contains('assignment') || t.contains('homework')) return 'Homework';
    if (t.contains('fee') ||
        t.contains('finance') ||
        t.contains('invoice') ||
        t.contains('payment')) {
      return 'Fees';
    }
    if (t.contains('exam') || t.contains('grade') || t.contains('result')) {
      return 'Exam';
    }
    if (t.contains('leave')) return 'Leave';
    if (t.contains('library') || t.contains('book')) return 'Library';
    if (t.contains('timetable') || t.contains('substitution')) {
      return 'Timetable';
    }
    if (t.contains('gallery')) return 'Gallery';
    if (t.contains('resource')) return 'Resource';
    if (t.contains('chat') || t.contains('message')) return 'Chat';
    if (t.contains('urgent') ||
        t.contains('emergency') ||
        t.contains('alert')) {
      return 'Alert';
    }
    return 'General';
  }

  /// Semantic icon based on notification type
  IconData get icon => badgeIcon;

  /// Semantic accent color matching NexaEdu institutional guidelines
  Color get accentColor {
    final t = type.toLowerCase();
    final cleanT = cleanTitle.toLowerCase();
    final rType = (relatedEntityType ?? '').toLowerCase();

    if (t.contains('feedback') ||
        cleanT.contains('teacher remark') ||
        rType.contains('feedback')) {
      return const Color(0xFF0284C7); // Sky Blue
    }
    if (t.contains('urgent') ||
        t.contains('emergency') ||
        t.contains('alert')) {
      return const Color(0xFFDC2626); // Alert Red
    }
    if (t.contains('fee') || t.contains('finance') || t.contains('payment')) {
      return const Color(0xFF059669); // Emerald
    }
    if (t.contains('meeting')) {
      return const Color(0xFF0D9488); // Teal
    }
    if (t.contains('assignment') || t.contains('homework')) {
      return const Color(0xFF2563EB); // Blue
    }
    if (t.contains('attendance')) {
      return const Color(0xFFD97706); // Amber
    }
    if (t.contains('exam')) {
      return const Color(0xFF7C3AED); // Purple
    }
    if (t.contains('leave')) {
      return const Color(0xFF0D9488); // Teal
    }
    if (t.contains('library') || t.contains('book')) {
      return const Color(0xFFD97706); // Amber
    }
    if (t.contains('timetable') || t.contains('substitution')) {
      return const Color(0xFFEA580C); // Orange
    }
    if (t.contains('gallery')) {
      return const Color(0xFFDB2777); // Pink
    }
    if (t.contains('resource')) {
      return const Color(0xFF0891B2); // Cyan
    }
    if (t.contains('chat')) {
      return const Color(0xFF0284C7); // Sky
    }
    return AppColors.deepForest; // Deep Forest
  }

  /// Date group for chronological categorization
  String get dateGroup {
    if (createdAt == null) return 'Earlier';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(
      createdAt!.year,
      createdAt!.month,
      createdAt!.day,
    );
    final diffDays = today.difference(itemDate).inDays;

    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    if (diffDays < 7) return 'Earlier this week';
    if (diffDays < 30) return 'Earlier this month';
    return 'Older';
  }

  /// Detailed timestamp string
  String get formattedDateTime {
    if (createdAt == null) return timeAgo;
    return DateFormat('MMM d, y • h:mm a').format(createdAt!);
  }

  /// Safely resolves any relative URL to full absolute HTTPS URL on edu.thenexaedu.com
  static String resolveUrl(String? url) {
    if (url == null || url.trim().isEmpty || url.trim() == 'null') return '';
    final trimmed = url.trim();
    if (trimmed.toLowerCase().endsWith('.ico')) return '';
    if (trimmed.startsWith('data:image/')) {
      return trimmed;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '${ApiEndpoints.origin}$trimmed';
    }
    return '${ApiEndpoints.origin}/$trimmed';
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final title =
        json['title']?.toString() ??
        json['actor_name']?.toString() ??
        'Notification';
    final message =
        json['message']?.toString() ??
        json['target_text']?.toString() ??
        json['body']?.toString() ??
        '';
    final createdAtStr =
        json['created_at']?.toString() ?? json['sent_at']?.toString();
    DateTime? dt;
    String timeAgoStr = 'Just now';

    if (createdAtStr != null) {
      dt = DateTime.tryParse(createdAtStr);
      if (dt != null) {
        final diff = DateTime.now().difference(dt);
        if (diff.inMinutes < 1) {
          timeAgoStr = 'Just now';
        } else if (diff.inMinutes < 60) {
          timeAgoStr = '${diff.inMinutes}m ago';
        } else if (diff.inHours < 24) {
          timeAgoStr = '${diff.inHours}h ago';
        } else if (diff.inDays < 7) {
          timeAgoStr = '${diff.inDays}d ago';
        } else {
          timeAgoStr = DateFormat('MMM d').format(dt);
        }
      }
    }

    final notifType =
        json['notification_type']?.toString().toLowerCase() ??
        json['type']?.toString().toLowerCase() ??
        'general';
    final relType = json['related_entity_type']?.toString().toLowerCase() ?? '';
    final isTeacherFeedback =
        title.toLowerCase().contains('teacher remark') ||
        title.toLowerCase().contains('teacher') ||
        notifType.contains('feedback') ||
        relType.contains('feedback');

    final rawImg =
        json['image_url']?.toString() ??
        json['poster']?.toString() ??
        json['imageUrl']?.toString();
    final cleanImg = rawImg != null && rawImg.isNotEmpty && rawImg != 'null'
        ? resolveUrl(rawImg)
        : null;

    final rawAvatar =
        json['actor_avatar_url']?.toString() ??
        json['sender_avatar']?.toString() ??
        json['avatar_url']?.toString() ??
        json['profile_picture']?.toString() ??
        (!isTeacherFeedback ? json['institution_logo']?.toString() : null) ??
        '';
    final cleanAvatar = resolveUrl(rawAvatar);

    final rawRole =
        json['actor_role']?.toString() ?? json['sender_role']?.toString();
    final effectiveRole =
        (isTeacherFeedback &&
            (rawRole == null ||
                rawRole.toLowerCase().contains('school') ||
                rawRole.toLowerCase().contains('admin')))
        ? 'TEACHER'
        : rawRole;

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      actorName: title,
      actorAvatarUrl: cleanAvatar,
      actionText: json['action_text']?.toString() ?? '',
      targetText: message,
      timeAgo: timeAgoStr,
      isRead: json['is_read'] == true || json['read_at'] != null,
      type: notifType,
      createdAt: dt,
      relatedEntityType: json['related_entity_type']?.toString(),
      relatedEntityId: json['related_entity_id']?.toString(),
      imageUrl: cleanImg,
      rawActorRole: effectiveRole,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': actorName,
      'actor_name': actorName,
      'actor_avatar_url': actorAvatarUrl,
      'message': targetText,
      'notification_type': type,
      'is_read': isRead,
      'created_at': createdAt?.toIso8601String(),
      'related_entity_type': relatedEntityType,
      'related_entity_id': relatedEntityId,
      'image_url': imageUrl,
      'actor_role': rawActorRole,
    };
  }

  NotificationModel copyWith({
    bool? isRead,
    String? imageUrl,
    String? actorAvatarUrl,
    String? actorName,
    String? rawActorRole,
  }) {
    return NotificationModel(
      id: id,
      actorName: actorName ?? this.actorName,
      actorAvatarUrl: actorAvatarUrl ?? this.actorAvatarUrl,
      actionText: actionText,
      targetText: targetText,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
      type: type,
      createdAt: createdAt,
      relatedEntityType: relatedEntityType,
      relatedEntityId: relatedEntityId,
      imageUrl: imageUrl ?? this.imageUrl,
      rawActorRole: rawActorRole ?? this.rawActorRole,
    );
  }
}
