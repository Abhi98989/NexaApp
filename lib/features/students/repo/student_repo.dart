import '../../../shared/models/student_model.dart';

abstract class StudentRepo {
  List<StudentModel> getStudents();
}
