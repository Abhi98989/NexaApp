import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class StudentTheme {
  static ThemeData get theme {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.studentRoyalPurple,
          brightness: Brightness.light,
          primary: AppColors.studentRoyalPurple,
          secondary: AppColors.studentElectricPink,
          tertiary: AppColors.studentIndigo,
          error: AppColors.studentAlertRed,
          surface: AppColors.studentCard,
        ).copyWith(
          onSurface: AppColors.studentTextMain,
          onSurfaceVariant: AppColors.studentTextMuted,
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'SF Pro Display',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.studentOffWhite,
      dividerColor: AppColors.studentBorder,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.studentTextMain,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.studentTextMain,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.studentTextMain,
        ),
        bodyLarge: TextStyle(color: AppColors.studentTextMain),
        bodyMedium: TextStyle(color: AppColors.studentTextMain),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: AppColors.studentCard,
        foregroundColor: AppColors.studentTextMain,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.studentRoyalPurple,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.studentRoyalPurple,
          side: const BorderSide(color: AppColors.studentBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.studentCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.studentBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.studentBrightHighlight,
        selectedColor: AppColors.studentElectricPink.withValues(alpha: 0.20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
