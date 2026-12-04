import 'package:sikshya_nexa/core/constants/api_endpoints.dart';

class GalleryImageModel {
  final String id;
  final String albumId;
  final String imageUrl;
  final int imageSize;
  final String? createdAt;

  const GalleryImageModel({
    required this.id,
    required this.albumId,
    required this.imageUrl,
    this.imageSize = 0,
    this.createdAt,
  });

  String get fullImageUrl {
    if (imageUrl.isEmpty) return '';
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    final domainBase =
        ApiEndpoints.baseUrl.replaceAll(RegExp(r'/api/v\d+/?$'), '');
    if (imageUrl.startsWith('/')) {
      return '$domainBase$imageUrl';
    }
    return '$domainBase/$imageUrl';
  }

  factory GalleryImageModel.fromJson(Map<String, dynamic> json) {
    return GalleryImageModel(
      id: (json['id'] ?? '').toString(),
      albumId: (json['album_id'] ?? json['albumId'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? json['imageUrl'] ?? '').toString(),
      imageSize: json['image_size'] is int
          ? json['image_size'] as int
          : int.tryParse(json['image_size']?.toString() ?? '0') ?? 0,
      createdAt:
          json['created_at']?.toString() ?? json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'album_id': albumId,
    'image_url': imageUrl,
    'image_size': imageSize,
    if (createdAt != null) 'created_at': createdAt,
  };
}

class GalleryAlbumModel {
  final String id;
  final String title;
  final String? description;
  final String category;
  final String? createdBy;
  final String? creatorName;
  final String? createdAt;
  final List<GalleryImageModel> images;

  const GalleryAlbumModel({
    required this.id,
    required this.title,
    this.description,
    this.category = 'GENERAL',
    this.createdBy,
    this.creatorName,
    this.createdAt,
    this.images = const [],
  });

  int get imageCount => images.length;

  String get coverImageUrl {
    if (images.isNotEmpty && images.first.fullImageUrl.isNotEmpty) {
      return images.first.fullImageUrl;
    }
    return '';
  }

  String get dateFormatted {
    if (createdAt == null || createdAt!.isEmpty) return '';
    try {
      final parsed = DateTime.tryParse(createdAt!);
      if (parsed == null) return createdAt!;
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
    } catch (_) {
      return createdAt!;
    }
  }

  factory GalleryAlbumModel.fromJson(Map<String, dynamic> json) {
    var rawImages = json['images'];
    List<GalleryImageModel> parsedImages = [];
    if (rawImages is List) {
      parsedImages = rawImages
          .map((img) => GalleryImageModel.fromJson(img as Map<String, dynamic>))
          .toList();
    }

    return GalleryAlbumModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Album').toString(),
      description: json['description']?.toString(),
      category: (json['category'] ?? 'GENERAL').toString().toUpperCase(),
      createdBy:
          json['created_by']?.toString() ?? json['createdBy']?.toString(),
      creatorName:
          json['creator_name']?.toString() ?? json['creatorName']?.toString(),
      createdAt:
          json['created_at']?.toString() ?? json['createdAt']?.toString(),
      images: parsedImages,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (description != null) 'description': description,
    'category': category,
    if (createdBy != null) 'created_by': createdBy,
    if (creatorName != null) 'creator_name': creatorName,
    if (createdAt != null) 'created_at': createdAt,
    'images': images.map((e) => e.toJson()).toList(),
  };
}
