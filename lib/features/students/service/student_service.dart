import '../../../shared/models/student_model.dart';
import '../repo/student_repo.dart';

class StudentService {
  const StudentService(this._repo);

  final StudentRepo _repo;

  List<StudentModel> getStudents() => _repo.getStudents();
}
