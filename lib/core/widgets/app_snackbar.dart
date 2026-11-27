import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

enum AppSnackbarType { success, error, warning, info }

/// Global custom snackbar manager.
/// Provides unified brand styling, icons, and automatically dismisses prior
/// active or queued snackbars so messages never lag or stack up on screen.
class AppSnackbar {
  /// Hides any currently active snackbar immediately.
  static void hide(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  /// Clears all queued and active snackbars.
  static void clear(BuildContext context) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.clearSnackBars();
  }

  /// Shows a success snackbar with green accent and check icon.
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2500),
    SnackBarAction? action,
  }) {
    show(
      context,
      message: message,
      type: AppSnackbarType.success,
      duration: duration,
      action: action,
    );
  }

  /// Shows an error snackbar with red accent and alert icon.
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3500),
    SnackBarAction? action,
  }) {
    show(
      context,
      message: message,
      type: AppSnackbarType.error,
      duration: duration,
      action: action,
    );
  }

  /// Shows a warning snackbar with amber accent and warning icon.
  static void showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 3000),
    SnackBarAction? action,
  }) {
    show(
      context,
      message: message,
      type: AppSnackbarType.warning,
      duration: duration,
      action: action,
    );
  }

  /// Shows an informational snackbar with deep forest theme.
  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2500),
    SnackBarAction? action,
  }) {
    show(
      context,
      message: message,
      type: AppSnackbarType.info,
      duration: duration,
      action: action,
    );
  }

  /// Core display method for custom floating snackbar.
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    Duration duration = const Duration(milliseconds: 2500),
    SnackBarAction? action,
  }) {
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    // Hide previous snackbar instantly to prevent queue build-up
    messenger.hideCurrentSnackBar();
    messenger.clearSnackBars();

    Color bgColor;
    IconData icon;
    Color iconColor;

    switch (type) {
      case AppSnackbarType.success:
        bgColor = AppColors.deepForest;
        icon = Icons.check_circle_rounded;
        iconColor = AppColors.successGreen;
        break;
      case AppSnackbarType.error:
        bgColor = const Color(0xFF991B1B); // Rich deep red
        icon = Icons.error_rounded;
        iconColor = const Color(0xFFFCA5A5);
        break;
      case AppSnackbarType.warning:
        bgColor = const Color(0xFF92400E); // Rich deep amber
        icon = Icons.warning_amber_rounded;
        iconColor = AppColors.mustardGold;
        break;
      case AppSnackbarType.info:
        bgColor = AppColors.deepForest;
        icon = Icons.info_rounded;
        iconColor = AppColors.mustardGold;
        break;
    }

    final snackBar = SnackBar(
      elevation: 6,
      backgroundColor: bgColor,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.15), width: 1),
      ),
      duration: duration,
      action: action,
      content: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.3,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );

    messenger.showSnackBar(snackBar);
  }
}
