import 'package:material_ui/material_ui.dart';

/// A lightweight, high-performance sweeping shimmer gradient container.
class ShimmerLoading extends StatefulWidget {
  final Widget child;
  final bool isLoading;

  const ShimmerLoading({super.key, required this.child, this.isLoading = true});

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.isLoading) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ShimmerLoading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: const Alignment(-2.0, -0.3),
              end: const Alignment(2.0, 0.3),
              stops: const [0.1, 0.3, 0.5, 0.7, 0.9],
              colors: const [
                Color(0xFFE2E8F0),
                Color(0xFFEDF2F7),
                Color(0xFFFFFFFF),
                Color(0xFFEDF2F7),
                Color(0xFFE2E8F0),
              ],
              transform: _SlidingGradientTransform(
                slidePercent: _controller.value,
              ),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});
  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      bounds.width * (slidePercent * 2 - 1),
      0.0,
      0.0,
    );
  }
}

/// A basic rounded rectangle box for skeleton loading layouts.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 8,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Skeleton mimic for a single Notice / School Feed Card.
class NoticeCardSkeleton extends StatelessWidget {
  const NoticeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author avatar & metadata row
          Row(
            children: [
              const SkeletonBox(width: 40, height: 40, borderRadius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SkeletonBox(width: 120, height: 14, borderRadius: 4),
                    SizedBox(height: 6),
                    SkeletonBox(width: 80, height: 10, borderRadius: 3),
                  ],
                ),
              ),
              const SkeletonBox(width: 60, height: 22, borderRadius: 12),
            ],
          ),
          const SizedBox(height: 16),
          // Title
          const SkeletonBox(
            width: double.infinity,
            height: 18,
            borderRadius: 4,
          ),
          const SizedBox(height: 8),
          const SkeletonBox(width: 200, height: 18, borderRadius: 4),
          const SizedBox(height: 12),
          // Body lines
          const SkeletonBox(
            width: double.infinity,
            height: 12,
            borderRadius: 4,
          ),
          const SizedBox(height: 6),
          const SkeletonBox(
            width: double.infinity,
            height: 12,
            borderRadius: 4,
          ),
          const SizedBox(height: 6),
          const SkeletonBox(width: 160, height: 12, borderRadius: 4),
          const SizedBox(height: 16),
          // Footer chips & action row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              SkeletonBox(width: 70, height: 24, borderRadius: 12),
              SkeletonBox(width: 100, height: 24, borderRadius: 12),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton mimic for a single Learning Resource Card.
class ResourceCardSkeleton extends StatelessWidget {
  const ResourceCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Row(
        children: [
          // File Icon Box
          const SkeletonBox(width: 44, height: 44, borderRadius: 6),
          const SizedBox(width: 12),
          // Title, Category, File info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonBox(width: 160, height: 14, borderRadius: 4),
                SizedBox(height: 6),
                SkeletonBox(width: 100, height: 11, borderRadius: 3),
                SizedBox(height: 6),
                SkeletonBox(width: 80, height: 10, borderRadius: 3),
              ],
            ),
          ),
          // Action button
          const SkeletonBox(width: 36, height: 36, borderRadius: 6),
        ],
      ),
    );
  }
}

/// Skeleton mimic for the Resources 3-card stats header.
class ResourceStatsSkeleton extends StatelessWidget {
  const ResourceStatsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonBox(width: 40, height: 10, borderRadius: 3),
                SizedBox(height: 6),
                SkeletonBox(width: 30, height: 18, borderRadius: 4),
                SizedBox(height: 4),
                SkeletonBox(width: 60, height: 8, borderRadius: 3),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// Skeleton for Chat List conversation tiles.
class ChatTileSkeleton extends StatelessWidget {
  const ChatTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7E5E4)),
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 48, height: 48, borderRadius: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonBox(width: 130, height: 13, borderRadius: 4),
                SizedBox(height: 8),
                SkeletonBox(width: 200, height: 11, borderRadius: 4),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const SkeletonBox(width: 40, height: 10, borderRadius: 3),
        ],
      ),
    );
  }
}

/// Skeleton for Chat Message bubbles in thread.
class ChatMessageSkeleton extends StatelessWidget {
  const ChatMessageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7E5E4)),
            ),
            child: const SkeletonBox(width: 180, height: 28, borderRadius: 8),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7E5E4)),
            ),
            child: const SkeletonBox(width: 220, height: 36, borderRadius: 8),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7E5E4)),
            ),
            child: const SkeletonBox(width: 140, height: 20, borderRadius: 8),
          ),
        ),
      ],
    );
  }
}
