class ExamResultModel {
  const ExamResultModel({
    required this.student,
    required this.exam,
    required this.gpa,
    required this.published,
  });

  final String student;
  final String exam;
  final double gpa;
  final bool published;
}
