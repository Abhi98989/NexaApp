enum ImageCategory { event, achievement, meeting, function }

class SchoolImageModel {
  final String id;
  final String title;
  final String description;
  final ImageCategory category;
  final String imageUrl;
  final DateTime uploadDate;

  SchoolImageModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.uploadDate,
  });
}
