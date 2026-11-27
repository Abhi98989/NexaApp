import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class TeacherTheme {
  static ThemeData get theme {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.teacherTealDark,
          brightness: Brightness.light,
          primary: AppColors.teacherTealDark,
          secondary: AppColors.teacherMustardGold,
          tertiary: AppColors.teacherDeepForest,
          error: AppColors.teacherAlertRed,
          surface: AppColors.teacherCard,
        ).copyWith(
          onSurface: AppColors.teacherDeepForest,
          onSurfaceVariant: AppColors.teacherTextMuted,
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'SF Pro Display',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.teacherCream,
      dividerColor: AppColors.teacherBorder,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.teacherDeepForest,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.teacherDeepForest,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.teacherDeepForest,
        ),
        bodyLarge: TextStyle(color: AppColors.teacherDeepForest),
        bodyMedium: TextStyle(color: AppColors.teacherDeepForest),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: AppColors.teacherCard,
        foregroundColor: AppColors.teacherDeepForest,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.teacherTealDark,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.teacherTealDark,
          side: const BorderSide(color: AppColors.teacherBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.teacherCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.teacherBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
