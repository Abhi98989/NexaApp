import 'package:material_ui/material_ui.dart';

class AddStudentScreen extends StatelessWidget {
  const AddStudentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text(
          'Add Student',
          style: TextStyle(color: Color(0xFF0F172A), fontSize: 14),
        ),
      ),
    );
  }
}
