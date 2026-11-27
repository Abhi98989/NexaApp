class SubjectProgressModel {
  final String name;
  final int percent;
  final int completed;
  final int total;
  final String? color;

  const SubjectProgressModel({
    required this.name,
    required this.percent,
    required this.completed,
    required this.total,
    this.color,
  });

  factory SubjectProgressModel.fromJson(Map<String, dynamic> json) {
    return SubjectProgressModel(
      name: (json['name'] ?? '').toString(),
      percent: (json['percent'] is num) ? (json['percent'] as num).toInt() : int.tryParse(json['percent']?.toString() ?? '0') ?? 0,
      completed: (json['completed'] is num) ? (json['completed'] as num).toInt() : int.tryParse(json['completed']?.toString() ?? '0') ?? 0,
      total: (json['total'] is num) ? (json['total'] as num).toInt() : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      color: json['color']?.toString(),
    );
  }
}

class NextTopicModel {
  final String subject;
  final String chapter;
  final String topic;
  final String dateStr;

  const NextTopicModel({
    required this.subject,
    required this.chapter,
    required this.topic,
    required this.dateStr,
  });

  factory NextTopicModel.fromJson(Map<String, dynamic> json) {
    return NextTopicModel(
      subject: (json['subject'] ?? json['subjectName'] ?? '').toString(),
      chapter: (json['chapter'] ?? json['chapterTitle'] ?? '').toString(),
      topic: (json['topic'] ?? json['topicTitle'] ?? '').toString(),
      dateStr: (json['dateStr'] ?? json['plannedDate'] ?? '').toString(),
    );
  }
}

class ScheduleItemModel {
  final String period;
  final String subject;
  final String? badge;

  const ScheduleItemModel({
    required this.period,
    required this.subject,
    this.badge,
  });

  factory ScheduleItemModel.fromJson(Map<String, dynamic> json) {
    return ScheduleItemModel(
      period: (json['period'] ?? '').toString(),
      subject: (json['subject'] ?? json['subject_name'] ?? '').toString(),
      badge: json['badge']?.toString(),
    );
  }
}

class MySubjectModel {
  final String name;
  final String grade;
  final int percent;
  final String topics;

  const MySubjectModel({
    required this.name,
    required this.grade,
    required this.percent,
    required this.topics,
  });

  factory MySubjectModel.fromJson(Map<String, dynamic> json) {
    return MySubjectModel(
      name: (json['name'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      percent: (json['percent'] is num) ? (json['percent'] as num).toInt() : int.tryParse(json['percent']?.toString() ?? '0') ?? 0,
      topics: (json['topics'] ?? '0/0 Topics').toString(),
    );
  }
}

class StudentProgressDataModel {
  final String studentName;
  final int overallProgress;
  final int completedTopics;
  final int inProgressTopics;
  final int upcomingTopics;
  final List<SubjectProgressModel> subjectProgress;
  final NextTopicModel? nextTopic;
  final List<ScheduleItemModel> todaySchedule;
  final List<MySubjectModel> mySubjects;

  const StudentProgressDataModel({
    required this.studentName,
    required this.overallProgress,
    required this.completedTopics,
    required this.inProgressTopics,
    required this.upcomingTopics,
    required this.subjectProgress,
    this.nextTopic,
    required this.todaySchedule,
    required this.mySubjects,
  });

  factory StudentProgressDataModel.fromJson(Map<String, dynamic> json) {
    return StudentProgressDataModel(
      studentName: (json['studentName'] ?? 'Student').toString(),
      overallProgress: (json['overallProgress'] is num)
          ? (json['overallProgress'] as num).toInt()
          : int.tryParse(json['overallProgress']?.toString() ?? '0') ?? 0,
      completedTopics: (json['completedTopics'] is num)
          ? (json['completedTopics'] as num).toInt()
          : int.tryParse(json['completedTopics']?.toString() ?? '0') ?? 0,
      inProgressTopics: (json['inProgressTopics'] is num)
          ? (json['inProgressTopics'] as num).toInt()
          : int.tryParse(json['inProgressTopics']?.toString() ?? '0') ?? 0,
      upcomingTopics: (json['upcomingTopics'] is num)
          ? (json['upcomingTopics'] as num).toInt()
          : int.tryParse(json['upcomingTopics']?.toString() ?? '0') ?? 0,
      subjectProgress: (json['subjectProgress'] is List)
          ? (json['subjectProgress'] as List)
              .map((e) => SubjectProgressModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      nextTopic: (json['nextTopic'] != null && json['nextTopic'] is Map<String, dynamic>)
          ? NextTopicModel.fromJson(json['nextTopic'] as Map<String, dynamic>)
          : null,
      todaySchedule: (json['todaySchedule'] is List)
          ? (json['todaySchedule'] as List)
              .map((e) => ScheduleItemModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      mySubjects: (json['mySubjects'] is List)
          ? (json['mySubjects'] as List)
              .map((e) => MySubjectModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}
