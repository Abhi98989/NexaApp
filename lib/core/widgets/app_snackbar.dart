import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../app.dart';
import '../constants/app_colors.dart';

enum AppSnackbarType { success, error, warning, info }

/// Global minimalist floating toast / snackbar manager.
/// Renders a clean white surface card with a subtle semantic accent stripe,
/// tinted icon badge, and smooth slide + fade + scale animations.
class AppSnackbar {
  static OverlayEntry? _activeEntry;
  static _AnimatedToastState? _activeState;

  /// Hides any currently active toast / snackbar immediately.
  static void hide(BuildContext context) {
    _dismissActive(immediate: false);
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  }

  /// Clears all queued and active toasts / snackbars immediately.
  static void clear(BuildContext context) {
    _dismissActive(immediate: true);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.clearSnackBars();
  }

  static void _dismissActive({bool immediate = false}) {
    final entry = _activeEntry;
    final state = _activeState;
    if (immediate || state == null) {
      _activeEntry = null;
      _activeState = null;
      try {
        entry?.remove();
      } catch (_) {}
    } else {
      state.dismiss();
    }
  }

  /// Shows a success message with emerald accent and check icon.
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2600),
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

  /// Shows an error message with rose accent and alert icon.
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

  /// Shows a warning message with amber accent and warning icon.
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

  /// Shows an informational message with deep forest accent.
  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2600),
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

  /// Core display method for minimalist animated floating message card.
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    Duration duration = const Duration(milliseconds: 2600),
    SnackBarAction? action,
  }) {
    if (!context.mounted) return;

    // Clear any prior toast or legacy ScaffoldMessenger snackbar immediately
    _dismissActive(immediate: true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.clearSnackBars();

    final overlay =
        appNavigatorKey.currentState?.overlay ??
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayCtx) => _AnimatedToast(
        message: message,
        type: type,
        duration: duration,
        action: action,
        onStateCreated: (state) {
          if (_activeEntry == entry) {
            _activeState = state;
          }
        },
        onRemoved: () {
          if (_activeEntry == entry) {
            _activeEntry = null;
            _activeState = null;
          }
          try {
            entry.remove();
          } catch (_) {}
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }
}

class _AnimatedToast extends StatefulWidget {
  final String message;
  final AppSnackbarType type;
  final Duration duration;
  final SnackBarAction? action;
  final ValueChanged<_AnimatedToastState> onStateCreated;
  final VoidCallback onRemoved;

  const _AnimatedToast({
    required this.message,
    required this.type,
    required this.duration,
    required this.action,
    required this.onStateCreated,
    required this.onRemoved,
  });

  @override
  State<_AnimatedToast> createState() => _AnimatedToastState();
}

class _AnimatedToastState extends State<_AnimatedToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _scaleAnim;
  Timer? _timer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    widget.onStateCreated(this);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 190),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    _scaleAnim = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    _controller.forward();
    _timer = Timer(widget.duration, dismiss);
  }

  Future<void> dismiss() async {
    if (_isDismissing) return;
    _isDismissing = true;
    _timer?.cancel();
    if (mounted) {
      try {
        await _controller.reverse();
      } catch (_) {}
    }
    widget.onRemoved();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  ({Color accent, Color softBg, IconData icon}) _palette() {
    switch (widget.type) {
      case AppSnackbarType.success:
        return (
          accent: const Color(0xFF059669),
          softBg: const Color(0xFFECFDF5),
          icon: Icons.check_rounded,
        );
      case AppSnackbarType.error:
        return (
          accent: const Color(0xFFDC2626),
          softBg: const Color(0xFFFEF2F2),
          icon: Icons.error_outline_rounded,
        );
      case AppSnackbarType.warning:
        return (
          accent: const Color(0xFFD97706),
          softBg: const Color(0xFFFFFBEB),
          icon: Icons.warning_amber_rounded,
        );
      case AppSnackbarType.info:
        return (
          accent: AppColors.deepForest,
          softBg: const Color(0xFFF0FDF4),
          icon: Icons.info_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette();
    final mq = MediaQuery.of(context);
    final bottomOffset = mq.viewInsets.bottom + mq.padding.bottom + 18;

    return Positioned(
      left: 16,
      right: 16,
      bottom: bottomOffset,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Dismissible(
              key: ValueKey('app_toast_${widget.message}_${widget.type.name}'),
              direction: DismissDirection.horizontal,
              onDismissed: (_) {
                _timer?.cancel();
                _isDismissing = true;
                widget.onRemoved();
              },
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.22),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 6),
                      ),
                      BoxShadow(
                        color: palette.accent.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Subtle left semantic accent stripe
                          Container(width: 3.5, color: palette.accent),

                          // Content area
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
                              child: Row(
                                children: [
                                  // Soft tinted icon badge
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: palette.softBg,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      palette.icon,
                                      color: palette.accent,
                                      size: 17,
                                    ),
                                  ),
                                  const SizedBox(width: 11),

                                  // Clean message text
                                  Expanded(
                                    child: Text(
                                      widget.message,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        height: 1.35,
                                        letterSpacing: -0.1,
                                      ),
                                    ),
                                  ),

                                  // Optional action pill (e.g. Undo / Open)
                                  if (widget.action != null) ...[
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () {
                                        widget.action!.onPressed();
                                        dismiss();
                                      },
                                      style: TextButton.styleFrom(
                                        backgroundColor: palette.softBg,
                                        foregroundColor: palette.accent,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        widget.action!.label,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],

                                  // Subtle close icon
                                  const SizedBox(width: 2),
                                  InkWell(
                                    onTap: dismiss,
                                    borderRadius: BorderRadius.circular(8),
                                    child: const Padding(
                                      padding: EdgeInsets.all(6),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
