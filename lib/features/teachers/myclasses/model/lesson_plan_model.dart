class LessonPlanTopicModel {
  final String id;
  final String chapterId;
  final String title;
  final String? description;
  final int orderIndex;
  final String status; // 'completed', 'in_progress', 'pending'
  final int? allocatedPeriods;
  final String? plannedDate;
  final String? actualDate;

  const LessonPlanTopicModel({
    required this.id,
    required this.chapterId,
    required this.title,
    this.description,
    this.orderIndex = 0,
    this.status = 'pending',
    this.allocatedPeriods,
    this.plannedDate,
    this.actualDate,
  });

  bool get isCompleted => status == 'completed';

  factory LessonPlanTopicModel.fromJson(Map<String, dynamic> json) {
    return LessonPlanTopicModel(
      id: (json['id'] ?? '').toString(),
      chapterId: (json['chapter_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      orderIndex: json['order_index'] is int
          ? json['order_index'] as int
          : int.tryParse(json['order_index']?.toString() ?? '0') ?? 0,
      status: (json['status'] ?? 'pending').toString(),
      allocatedPeriods: json['allocated_periods'] is int
          ? json['allocated_periods'] as int
          : int.tryParse(json['allocated_periods']?.toString() ?? ''),
      plannedDate: json['planned_date']?.toString(),
      actualDate: json['actual_date']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapter_id': chapterId,
        'title': title,
        'description': description,
        'order_index': orderIndex,
        'status': status,
        'allocated_periods': allocatedPeriods,
        'planned_date': plannedDate,
        'actual_date': actualDate,
      };

  LessonPlanTopicModel copyWith({
    String? id,
    String? chapterId,
    String? title,
    String? description,
    int? orderIndex,
    String? status,
    int? allocatedPeriods,
    String? plannedDate,
    String? actualDate,
  }) {
    return LessonPlanTopicModel(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      title: title ?? this.title,
      description: description ?? this.description,
      orderIndex: orderIndex ?? this.orderIndex,
      status: status ?? this.status,
      allocatedPeriods: allocatedPeriods ?? this.allocatedPeriods,
      plannedDate: plannedDate ?? this.plannedDate,
      actualDate: actualDate ?? this.actualDate,
    );
  }
}

class LessonPlanChapterModel {
  final String id;
  final String lessonPlanId;
  final String title;
  final String? description;
  final int orderIndex;
  final String? startDate;
  final String? endDate;
  final int? allocatedPeriods;
  final String status;
  final List<LessonPlanTopicModel> topics;

  const LessonPlanChapterModel({
    required this.id,
    required this.lessonPlanId,
    required this.title,
    this.description,
    this.orderIndex = 0,
    this.startDate,
    this.endDate,
    this.allocatedPeriods,
    this.status = 'pending',
    this.topics = const [],
  });

  int get completedTopicsCount =>
      topics.where((t) => t.isCompleted).length;

  double get progressPercentage => topics.isEmpty
      ? 0.0
      : (completedTopicsCount / topics.length).clamp(0.0, 1.0);

  String get derivedStatus {
    if (topics.isNotEmpty) {
      final allCompleted = topics.every((t) => t.isCompleted);
      final anyStarted = topics.any((t) =>
          t.isCompleted ||
          t.status.toLowerCase() == 'in_progress' ||
          t.status.toLowerCase() == 'in-progress');
      if (allCompleted) return 'completed';
      if (anyStarted) return 'in-progress';
      return 'upcoming';
    }
    final s = status.toLowerCase();
    if (s == 'completed') return 'completed';
    if (s == 'in_progress' || s == 'in-progress') return 'in-progress';
    return 'upcoming';
  }

  factory LessonPlanChapterModel.fromJson(Map<String, dynamic> json) {
    List<LessonPlanTopicModel> parsedTopics = [];
    final rawTopics = json['topics'];
    if (rawTopics is List) {
      parsedTopics = rawTopics
          .whereType<Map>()
          .map((t) => LessonPlanTopicModel.fromJson(Map<String, dynamic>.from(t)))
          .toList();
    }

    return LessonPlanChapterModel(
      id: (json['id'] ?? '').toString(),
      lessonPlanId: (json['lesson_plan_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      orderIndex: json['order_index'] is int
          ? json['order_index'] as int
          : int.tryParse(json['order_index']?.toString() ?? '0') ?? 0,
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      allocatedPeriods: json['allocated_periods'] is int
          ? json['allocated_periods'] as int
          : int.tryParse(json['allocated_periods']?.toString() ?? ''),
      status: (json['status'] ?? 'pending').toString(),
      topics: parsedTopics,
    );
  }
}

class ClassDetailedInfoModel {
  final String assignmentId;
  final String assignmentType;
  final String classId;
  final String subjectId;
  final String? sectionId;
  final String className;
  final String? sectionName;
  final String subjectName;
  final String? academicYearName;
  final int studentsCount;

  const ClassDetailedInfoModel({
    required this.assignmentId,
    this.assignmentType = 'SUBJECT_TEACHER',
    required this.classId,
    required this.subjectId,
    this.sectionId,
    required this.className,
    this.sectionName,
    required this.subjectName,
    this.academicYearName,
    this.studentsCount = 0,
  });

  String get fullClassName {
    if (sectionName != null && sectionName!.isNotEmpty) {
      return '$className - $sectionName';
    }
    return className;
  }

  factory ClassDetailedInfoModel.fromJson(Map<String, dynamic> json) {
    return ClassDetailedInfoModel(
      assignmentId: (json['assignment_id'] ?? '').toString(),
      assignmentType: (json['assignment_type'] ?? 'SUBJECT_TEACHER').toString(),
      classId: (json['class_id'] ?? '').toString(),
      subjectId: (json['subject_id'] ?? '').toString(),
      sectionId: json['section_id']?.toString(),
      className: (json['class_name'] ?? 'Class').toString(),
      sectionName: json['section_name']?.toString(),
      subjectName: (json['subject_name'] ?? 'Subject').toString(),
      academicYearName: json['academic_year_name']?.toString(),
      studentsCount: json['students_count'] is int
          ? json['students_count'] as int
          : int.tryParse(json['students_count']?.toString() ?? '0') ?? 0,
    );
  }
}

class ClassLessonPlanResponse {
  final ClassDetailedInfoModel? classInfo;
  final List<LessonPlanChapterModel> chapters;
  final List<Map<String, dynamic>> otherSubjects;
  final List<Map<String, dynamic>> todaysPlan;

  const ClassLessonPlanResponse({
    this.classInfo,
    this.chapters = const [],
    this.otherSubjects = const [],
    this.todaysPlan = const [],
  });

  int get totalTopicsCount =>
      chapters.fold(0, (sum, ch) => sum + ch.topics.length);

  int get completedTopicsCount =>
      chapters.fold(0, (sum, ch) => sum + ch.completedTopicsCount);

  double get overallProgress => totalTopicsCount == 0
      ? 0.0
      : (completedTopicsCount / totalTopicsCount).clamp(0.0, 1.0);

  factory ClassLessonPlanResponse.fromJson(Map<String, dynamic> json) {
    ClassDetailedInfoModel? info;
    if (json['classInfo'] is Map<String, dynamic>) {
      info = ClassDetailedInfoModel.fromJson(
        json['classInfo'] as Map<String, dynamic>,
      );
    }

    List<LessonPlanChapterModel> chaptersList = [];
    if (json['chapters'] is List) {
      chaptersList = (json['chapters'] as List)
          .whereType<Map>()
          .map((c) => LessonPlanChapterModel.fromJson(Map<String, dynamic>.from(c)))
          .toList();
    }

    List<Map<String, dynamic>> otherSubs = [];
    if (json['otherSubjects'] is List) {
      otherSubs = (json['otherSubjects'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    List<Map<String, dynamic>> todayPlans = [];
    if (json['todaysPlan'] is List) {
      todayPlans = (json['todaysPlan'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return ClassLessonPlanResponse(
      classInfo: info,
      chapters: chaptersList,
      otherSubjects: otherSubs,
      todaysPlan: todayPlans,
    );
  }
}
