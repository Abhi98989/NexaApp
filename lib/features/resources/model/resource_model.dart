import 'package:material_ui/material_ui.dart';

class ResourceCategoryModel {
  final String id;
  final String name;
  final String categoryGroup;
  final String? description;
  final String? icon;
  final String? color;
  final bool isActive;

  const ResourceCategoryModel({
    required this.id,
    required this.name,
    this.categoryGroup = 'General',
    this.description,
    this.icon,
    this.color,
    this.isActive = true,
  });

  factory ResourceCategoryModel.fromJson(Map<String, dynamic> json) {
    return ResourceCategoryModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'General').toString(),
      categoryGroup:
          (json['category_group'] ?? json['categoryGroup'] ?? 'General')
              .toString(),
      description: json['description']?.toString(),
      icon: json['icon']?.toString(),
      color: json['color']?.toString(),
      isActive:
          json['is_active'] == true ||
          json['isActive'] == true ||
          json['is_active'] == null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category_group': categoryGroup,
    'description': description,
    'icon': icon,
    'color': color,
    'is_active': isActive,
  };
}

class ResourceTargetModel {
  final String? targetId;
  final String? programId;
  final String? classId;
  final String? className;
  final String? sectionId;
  final String? sectionName;
  final String? subjectId;
  final String? subjectName;
  final String? chapterId;
  final String? chapterTitle;
  final String? topicId;
  final String? topicTitle;

  const ResourceTargetModel({
    this.targetId,
    this.programId,
    this.classId,
    this.className,
    this.sectionId,
    this.sectionName,
    this.subjectId,
    this.subjectName,
    this.chapterId,
    this.chapterTitle,
    this.topicId,
    this.topicTitle,
  });

  String get displayName {
    final parts = <String>[];
    if (className != null && className!.isNotEmpty) parts.add(className!);
    if (sectionName != null && sectionName!.isNotEmpty) parts.add(sectionName!);
    if (subjectName != null && subjectName!.isNotEmpty) parts.add(subjectName!);
    return parts.isNotEmpty ? parts.join(' • ') : 'All Classes';
  }

  factory ResourceTargetModel.fromJson(Map<String, dynamic> json) {
    return ResourceTargetModel(
      targetId: json['target_id']?.toString() ?? json['id']?.toString(),
      programId: json['program_id']?.toString(),
      classId: json['class_id']?.toString(),
      className:
          json['class_name']?.toString() ?? json['className']?.toString(),
      sectionId: json['section_id']?.toString(),
      sectionName:
          json['section_name']?.toString() ?? json['sectionName']?.toString(),
      subjectId: json['subject_id']?.toString(),
      subjectName:
          json['subject_name']?.toString() ?? json['subjectName']?.toString(),
      chapterId: json['chapter_id']?.toString(),
      chapterTitle: json['chapter_title']?.toString(),
      topicId: json['topic_id']?.toString(),
      topicTitle: json['topic_title']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'target_id': targetId,
    'program_id': programId,
    'class_id': classId,
    'class_name': className,
    'section_id': sectionId,
    'section_name': sectionName,
    'subject_id': subjectId,
    'subject_name': subjectName,
    'chapter_id': chapterId,
    'chapter_title': chapterTitle,
    'topic_id': topicId,
    'topic_title': topicTitle,
  };
}

class ResourceStatsModel {
  final int total;
  final int published;
  final int drafts;
  final int pendingReview;
  final int thisMonth;

  const ResourceStatsModel({
    this.total = 0,
    this.published = 0,
    this.drafts = 0,
    this.pendingReview = 0,
    this.thisMonth = 0,
  });

  factory ResourceStatsModel.fromJson(Map<String, dynamic> json) {
    return ResourceStatsModel(
      total: int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      published: int.tryParse(json['published']?.toString() ?? '0') ?? 0,
      drafts: int.tryParse(json['drafts']?.toString() ?? '0') ?? 0,
      pendingReview:
          int.tryParse(json['pending_review']?.toString() ?? '0') ?? 0,
      thisMonth: int.tryParse(json['this_month']?.toString() ?? '0') ?? 0,
    );
  }
}

class ResourceModel {
  final String id;
  final String title;
  final String? description;
  final String? categoryId;
  final String? categoryName;
  final String? categoryGroup;
  final String
  resourceType; // 'PDF', 'DOCUMENT', 'VIDEO', 'IMAGE', 'LINK', 'AUDIO', 'OTHER'
  final String? fileUrl;
  final String? thumbnailUrl;
  final int fileSize; // in bytes
  final String? uploadedBy;
  final String? uploaderName;
  final String uploaderRole;
  final String status; // 'PUBLISHED', 'DRAFT', 'PENDING_REVIEW'
  final String visibility; // 'EVERYONE', 'TEACHERS_ONLY', 'STUDENTS_ONLY'
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int viewCount;
  final int downloadCount;
  final int saveCount;
  final bool isSaved;
  final List<ResourceTargetModel> targets;

  const ResourceModel({
    required this.id,
    required this.title,
    this.description,
    this.categoryId,
    this.categoryName,
    this.categoryGroup,
    this.resourceType = 'PDF',
    this.fileUrl,
    this.thumbnailUrl,
    this.fileSize = 0,
    this.uploadedBy,
    this.uploaderName,
    this.uploaderRole = 'ADMIN',
    this.status = 'PUBLISHED',
    this.visibility = 'EVERYONE',
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.viewCount = 0,
    this.downloadCount = 0,
    this.saveCount = 0,
    this.isSaved = false,
    this.targets = const [],
  });

  String get displayCategory => categoryName ?? categoryGroup ?? 'General';

  String get displayTargets {
    if (targets.isEmpty) return 'All Classes';
    final nonNullNames = targets
        .map((t) => t.displayName)
        .where((name) => name.isNotEmpty && name != 'All Classes')
        .toList();
    if (nonNullNames.isEmpty) return 'All Classes';
    return nonNullNames.join(', ');
  }

  String get formattedFileSize {
    if (fileSize <= 0) return 'Link';
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  IconData get typeIcon {
    final t = resourceType.toUpperCase();
    if (t == 'PDF') return Icons.picture_as_pdf_rounded;
    if (t == 'VIDEO') return Icons.play_circle_fill_rounded;
    if (t == 'IMAGE') return Icons.image_rounded;
    if (t == 'DOCUMENT' || t == 'DOCX' || t == 'DOC') {
      return Icons.description_rounded;
    }
    if (t == 'SHEET' || t == 'XLSX' || t == 'CSV') {
      return Icons.table_chart_rounded;
    }
    if (t == 'PRESENTATION' || t == 'PPT' || t == 'PPTX') {
      return Icons.slideshow_rounded;
    }
    if (t == 'AUDIO') return Icons.audiotrack_rounded;
    if (t == 'LINK') return Icons.link_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Color get typeColor {
    final t = resourceType.toUpperCase();
    if (t == 'PDF') return const Color(0xFFE11D48); // Rose / Red
    if (t == 'VIDEO') return const Color(0xFFD97706); // Amber / Orange
    if (t == 'IMAGE') return const Color(0xFF059669); // Emerald
    if (t == 'DOCUMENT' || t == 'DOCX' || t == 'DOC') {
      return const Color(0xFF2563EB); // Blue
    }
    if (t == 'SHEET' || t == 'XLSX' || t == 'CSV') {
      return const Color(0xFF16A34A); // Green
    }
    if (t == 'PRESENTATION' || t == 'PPT') {
      return const Color(0xFFEA580C); // Dark Orange
    }
    if (t == 'AUDIO') return const Color(0xFF9333EA); // Purple
    if (t == 'LINK') return const Color(0xFF0284C7); // Sky
    return const Color(0xFF64748B); // Slate
  }

  factory ResourceModel.fromJson(Map<String, dynamic> json) {
    // Parse targets
    List<ResourceTargetModel> parsedTargets = [];
    final rawTargets = json['targets'];
    if (rawTargets is List) {
      for (final t in rawTargets) {
        if (t is Map) {
          parsedTargets.add(
            ResourceTargetModel.fromJson(Map<String, dynamic>.from(t)),
          );
        }
      }
    }

    int parsedSize = 0;
    if (json['file_size'] is int) {
      parsedSize = json['file_size'] as int;
    } else if (json['file_size'] != null) {
      parsedSize = int.tryParse(json['file_size'].toString()) ?? 0;
    }

    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      try {
        return DateTime.parse(d.toString());
      } catch (_) {
        return null;
      }
    }

    return ResourceModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Resource').toString(),
      description: json['description']?.toString(),
      categoryId: json['category_id']?.toString(),
      categoryName: json['category_name']?.toString(),
      categoryGroup: json['category_group']?.toString(),
      resourceType: (json['resource_type'] ?? 'PDF').toString().toUpperCase(),
      fileUrl: json['file_url']?.toString(),
      thumbnailUrl: json['thumbnail_url']?.toString(),
      fileSize: parsedSize,
      uploadedBy: json['uploaded_by']?.toString(),
      uploaderName: json['uploader_name']?.toString(),
      uploaderRole: (json['uploader_role'] ?? 'ADMIN').toString(),
      status: (json['status'] ?? 'PUBLISHED').toString().toUpperCase(),
      visibility: (json['visibility'] ?? 'EVERYONE').toString().toUpperCase(),
      publishedAt: parseDate(json['published_at']),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      viewCount: int.tryParse(json['view_count']?.toString() ?? '0') ?? 0,
      downloadCount:
          int.tryParse(json['download_count']?.toString() ?? '0') ?? 0,
      saveCount: int.tryParse(json['save_count']?.toString() ?? '0') ?? 0,
      isSaved: json['is_saved'] == true || json['isSaved'] == true,
      targets: parsedTargets,
    );
  }

  ResourceModel copyWith({
    String? id,
    String? title,
    String? description,
    String? categoryId,
    String? categoryName,
    String? categoryGroup,
    String? resourceType,
    String? fileUrl,
    String? thumbnailUrl,
    int? fileSize,
    String? uploadedBy,
    String? uploaderName,
    String? uploaderRole,
    String? status,
    String? visibility,
    DateTime? publishedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? viewCount,
    int? downloadCount,
    int? saveCount,
    bool? isSaved,
    List<ResourceTargetModel>? targets,
  }) {
    return ResourceModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryGroup: categoryGroup ?? this.categoryGroup,
      resourceType: resourceType ?? this.resourceType,
      fileUrl: fileUrl ?? this.fileUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      fileSize: fileSize ?? this.fileSize,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploaderName: uploaderName ?? this.uploaderName,
      uploaderRole: uploaderRole ?? this.uploaderRole,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      publishedAt: publishedAt ?? this.publishedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      viewCount: viewCount ?? this.viewCount,
      downloadCount: downloadCount ?? this.downloadCount,
      saveCount: saveCount ?? this.saveCount,
      isSaved: isSaved ?? this.isSaved,
      targets: targets ?? this.targets,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (description != null) 'description': description,
    if (categoryId != null) 'category_id': categoryId,
    if (categoryName != null) 'category_name': categoryName,
    if (categoryGroup != null) 'category_group': categoryGroup,
    'resource_type': resourceType,
    if (fileUrl != null) 'file_url': fileUrl,
    if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
    'file_size': fileSize,
    if (uploadedBy != null) 'uploaded_by': uploadedBy,
    if (uploaderName != null) 'uploader_name': uploaderName,
    'uploader_role': uploaderRole,
    'status': status,
    'visibility': visibility,
    if (publishedAt != null) 'published_at': publishedAt!.toIso8601String(),
    if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    'view_count': viewCount,
    'download_count': downloadCount,
    'save_count': saveCount,
    'is_saved': isSaved,
    'targets': targets.map((t) => t.toJson()).toList(),
  };
}
