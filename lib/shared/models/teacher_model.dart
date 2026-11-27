class TeacherModel {
  const TeacherModel({
    required this.name,
    required this.subjects,
    required this.classes,
    required this.phone,
    required this.status,
  });

  final String name;
  final List<String> subjects;
  final List<String> classes;
  final String phone;
  final String status;
}
