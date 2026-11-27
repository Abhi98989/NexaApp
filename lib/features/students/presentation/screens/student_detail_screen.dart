import 'package:material_ui/material_ui.dart';

class StudentDetailScreen extends StatelessWidget {
  const StudentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text(
          'Student Detail',
          style: TextStyle(color: Color(0xFF0F172A), fontSize: 14),
        ),
      ),
    );
  }
}
