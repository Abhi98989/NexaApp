import 'package:material_ui/material_ui.dart';

import 'dark_theme.dart';
import 'light_theme.dart';
import 'student_theme.dart';
import 'teacher_theme.dart';

class AppTheme {
  static ThemeData get light => LightTheme.theme;
  static ThemeData get admin => LightTheme.theme;
  static ThemeData get teacher => TeacherTheme.theme;
  static ThemeData get student => StudentTheme.theme;
  static ThemeData get dark => DarkTheme.theme;
}
