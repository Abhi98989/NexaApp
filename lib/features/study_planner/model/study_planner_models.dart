class StudyTaskModel {
  final String id;
  final String title;
  final String description;
  final String? subject;
  final DateTime startDate;
  final DateTime targetFinishDate;
  final bool isCompleted;
  final String priority; // 'high', 'medium', 'low'

  const StudyTaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.subject,
    required this.startDate,
    required this.targetFinishDate,
    this.isCompleted = false,
    this.priority = 'medium',
  });

  bool get isOverdue {
    if (isCompleted) return false;
    final now = DateTime.now();
    final endOfTargetDay = DateTime(
      targetFinishDate.year,
      targetFinishDate.month,
      targetFinishDate.day,
      23,
      59,
      59,
    );
    return now.isAfter(endOfTargetDay);
  }

  bool get isDueToday {
    final now = DateTime.now();
    return !isCompleted &&
        now.year == targetFinishDate.year &&
        now.month == targetFinishDate.month &&
        now.day == targetFinishDate.day;
  }

  StudyTaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    DateTime? startDate,
    DateTime? targetFinishDate,
    bool? isCompleted,
    String? priority,
  }) {
    return StudyTaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      startDate: startDate ?? this.startDate,
      targetFinishDate: targetFinishDate ?? this.targetFinishDate,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'startDate': startDate.toIso8601String(),
      'targetFinishDate': targetFinishDate.toIso8601String(),
      'isCompleted': isCompleted,
      'priority': priority,
    };
  }

  factory StudyTaskModel.fromJson(Map<String, dynamic> json) {
    return StudyTaskModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      subject: json['subject'] as String?,
      startDate: DateTime.tryParse(json['startDate']?.toString() ?? '') ??
          DateTime.now(),
      targetFinishDate:
          DateTime.tryParse(json['targetFinishDate']?.toString() ?? '') ??
              DateTime.now().add(const Duration(days: 1)),
      isCompleted: json['isCompleted'] as bool? ?? false,
      priority: json['priority'] as String? ?? 'medium',
    );
  }
}

class StudyNoteModel {
  final String id;
  final String title;
  final String content;
  final String? subject;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int colorHex;

  const StudyNoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.subject,
    required this.createdAt,
    required this.updatedAt,
    this.colorHex = 0xFF064E3B,
  });

  StudyNoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? subject,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? colorHex,
  }) {
    return StudyNoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      subject: subject ?? this.subject,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'subject': subject,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'colorHex': colorHex,
    };
  }

  factory StudyNoteModel.fromJson(Map<String, dynamic> json) {
    return StudyNoteModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      subject: json['subject'] as String?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      colorHex: json['colorHex'] as int? ?? 0xFF064E3B,
    );
  }
}

class FocusSessionModel {
  final String id;
  final String? subject;
  final int durationMinutes;
  final DateTime completedAt;

  const FocusSessionModel({
    required this.id,
    this.subject,
    required this.durationMinutes,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'durationMinutes': durationMinutes,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory FocusSessionModel.fromJson(Map<String, dynamic> json) {
    return FocusSessionModel(
      id: json['id'] as String? ?? '',
      subject: json['subject'] as String?,
      durationMinutes: json['durationMinutes'] as int? ?? 25,
      completedAt: DateTime.tryParse(json['completedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
