class LessonPlanModel {
  final String id;
  final String classId;
  final String subject;
  final String topic;
  final String date; // Using string for simplicity (e.g. YYYY-MM-DD)
  final String description;
  final bool isCompleted;

  LessonPlanModel({
    required this.id,
    required this.classId,
    required this.subject,
    required this.topic,
    required this.date,
    required this.description,
    this.isCompleted = false,
  });

  factory LessonPlanModel.fromJson(Map<String, dynamic> json) {
    return LessonPlanModel(
      id: json['id'] ?? '',
      classId: json['classId'] ?? '',
      subject: json['subject'] ?? '',
      topic: json['topic'] ?? '',
      date: json['date'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'classId': classId,
      'subject': subject,
      'topic': topic,
      'date': date,
      'description': description,
      'isCompleted': isCompleted,
    };
  }
}
