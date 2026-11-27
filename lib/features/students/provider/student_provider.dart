import '../repo/student_repo_impl.dart';
import '../service/student_service.dart';

final studentProvider = StudentService(StudentRepoImpl());
