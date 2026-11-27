class SyllabusModel {
  final String id;
  final String subject;
  final String totalTopics;
  final String completedTopics;
  final double completionPercentage;

  SyllabusModel({
    required this.id,
    required this.subject,
    required this.totalTopics,
    required this.completedTopics,
    required this.completionPercentage,
  });

  factory SyllabusModel.fromJson(Map<String, dynamic> json) {
    return SyllabusModel(
      id: json['id'] ?? '',
      subject: json['subject'] ?? '',
      totalTopics: json['totalTopics'] ?? '0',
      completedTopics: json['completedTopics'] ?? '0',
      completionPercentage: (json['completionPercentage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'totalTopics': totalTopics,
      'completedTopics': completedTopics,
      'completionPercentage': completionPercentage,
    };
  }
}
