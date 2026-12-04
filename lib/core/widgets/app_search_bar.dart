import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

/// Unified minimalist search bar used across the app.
/// Features smooth focus border animation, automatic clear button,
/// and optional trailing action (e.g. filter or scanner button).
class AppSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final Widget? trailing;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry? margin;
  final Color fillColor;
  final double borderRadius;
  final double height;

  const AppSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.margin,
    this.fillColor = Colors.white,
    this.borderRadius = 12,
    this.height = 44,
  });

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _isFocused = false;
  bool _hasText = false;

  TextEditingController get _controller =>
      widget.controller ?? (_internalController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_handleTextChanged);
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleTextChanged);
      _controller.addListener(_handleTextChanged);
      _hasText = _controller.text.isNotEmpty;
    }
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChanged);
      _focusNode.addListener(_handleFocusChanged);
      _isFocused = _focusNode.hasFocus;
    }
  }

  void _handleTextChanged() {
    final nowHasText = _controller.text.isNotEmpty;
    if (nowHasText != _hasText && mounted) {
      setState(() => _hasText = nowHasText);
    }
  }

  void _handleFocusChanged() {
    final nowFocused = _focusNode.hasFocus;
    if (nowFocused != _isFocused && mounted) {
      setState(() => _isFocused = nowFocused);
    }
  }

  void _handleClear() {
    _controller.clear();
    if (widget.onClear != null) {
      widget.onClear!();
    } else {
      widget.onChanged?.call('');
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _focusNode.removeListener(_handleFocusChanged);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bar = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.fillColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: _isFocused
              ? AppColors.deepForest.withValues(alpha: 0.45)
              : const Color(0xFFE2E8F0),
          width: _isFocused ? 1.2 : 1,
        ),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: AppColors.deepForest.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(
            Icons.search_rounded,
            size: 19,
            color: _isFocused
                ? AppColors.deepForest
                : const Color(0xFF94A3B8),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF94A3B8),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: _hasText
                ? GestureDetector(
                    key: const ValueKey('clear'),
                    onTap: _handleClear,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(key: ValueKey('empty'), width: 6),
          ),
          if (widget.trailing != null) ...[
            widget.trailing!,
            const SizedBox(width: 6),
          ] else
            const SizedBox(width: 4),
        ],
      ),
    );

    if (widget.margin != null) {
      return Padding(padding: widget.margin!, child: bar);
    }
    return bar;
  }
}
