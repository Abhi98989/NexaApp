class StudentModel {
  const StudentModel({
    required this.name,
    required this.className,
    required this.section,
    required this.roll,
    required this.parent,
    required this.phone,
    required this.feeDue,
    required this.attendanceRate,
    required this.grade,
    required this.status,
  });

  final String name;
  final String className;
  final String section;
  final int roll;
  final String parent;
  final String phone;
  final int feeDue;
  final double attendanceRate;
  final String grade;
  final String status;
}
