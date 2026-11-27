import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class DarkTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'SF Pro Display',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.adminSkySlate,
        brightness: Brightness.dark,
      ),
    );
  }
}
