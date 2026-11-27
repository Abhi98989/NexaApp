import '../../../shared/models/sample_data.dart';
import '../../../shared/models/student_model.dart';
import 'student_repo.dart';

class StudentRepoImpl implements StudentRepo {
  @override
  List<StudentModel> getStudents() => SampleData.students;
}
