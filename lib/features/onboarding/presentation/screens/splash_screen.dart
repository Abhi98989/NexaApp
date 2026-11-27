import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/image_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/app_bootstrapper_service.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../auth/provider/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _titleOffset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _logoScale = Tween<double>(
      begin: 0.92,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _logoOpacity = Tween<double>(
      begin: 0.82,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _titleOffset = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startBootstrap();
      }
    });
  }

  Future<void> _startBootstrap() async {
    // 1. Brief brand animation (350ms) for smooth entrance without feeling sluggish
    final minBrandTimer = Future.delayed(const Duration(milliseconds: 350));

    // 2. Perform auto-login from instant memory/local storage
    AppBootstrapperService.statusNotifier.value = 'Securing session...';
    final authProvider = context.read<AuthProvider>();
    await authProvider.tryAutoLogin();

    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      // 3. Parallel role-targeted warmup in background without blocking splash navigation
      unawaited(
        AppBootstrapperService.bootstrapRoleData(
          context,
          roleCode: authProvider.roleCode,
        ),
      );

      // Ensure brief minBrandTimer completes before navigation (<400ms total)
      await minBrandTimer;
      if (!mounted) return;

      Navigator.of(context).pushReplacementNamed(
        AppRouter.dashboard,
        arguments: authProvider.roleCode,
      );
    } else {
      await minBrandTimer;
      if (!mounted) return;

      final hasSeenOnboarding =
          LocalStorage().getDataSync('has_seen_onboarding') ??
          await LocalStorage().getData('has_seen_onboarding');
      if (!mounted) return;
      if (hasSeenOnboarding == 'true' || hasSeenOnboarding == true) {
        Navigator.of(context).pushReplacementNamed(AppRouter.login);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRouter.onboarding);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (TickerMode.valuesOf(context).enabled && !isTest) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      if (_controller.isAnimating) {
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
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SplashBackgroundPainter(
                    progress: _controller.value,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 680;
                      final logoSize = compact ? 132.0 : 174.0;
                      return Column(
                        children: [
                          const Spacer(flex: 3),
                          FadeTransition(
                            opacity: _logoOpacity,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: Container(
                                height: logoSize,
                                width: logoSize,
                                padding: EdgeInsets.all(compact ? 18 : 24),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFD6EFE2),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF00614E,
                                      ).withValues(alpha: 0.16),
                                      blurRadius: 34,
                                      offset: const Offset(0, 18),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    ImageConstants.logo,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: compact ? 14 : 22),
                          SlideTransition(
                            position: _titleOffset,
                            child: const _BrandTitle(),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Smart Education for the Next Generation',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: const Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          const Spacer(flex: 4),
                          _LoadingDots(progress: _controller.value),
                          const SizedBox(height: 16),
                          ValueListenableBuilder<String>(
                            valueListenable:
                                AppBootstrapperService.statusNotifier,
                            builder: (context, status, _) {
                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: Text(
                                  status,
                                  key: ValueKey<String>(status),
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: const Color(0xFF005C4A),
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.2,
                                      ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: compact ? 20 : 34),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: RichText(
        textAlign: TextAlign.center,
        text: const TextSpan(
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
            color: Color(0xFF001A3D),
          ),
          children: [
            TextSpan(
              text: 'Nexa',
              style: TextStyle(color: Color(0xFF008D69)),
            ),
            TextSpan(
              text: 'Edu',
              style: TextStyle(color: Color(0xFF001A3D)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  const _LoadingDots({required this.progress});
  final double progress;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final distance = ((progress * 3) - index).abs();
        final active = (1 - distance).clamp(0.0, 1.0);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 7),
          height: 16 + (active * 4),
          width: 16 + (active * 4),
          decoration: BoxDecoration(
            color: Color.lerp(
              const Color(0xFF9BD8C2),
              const Color(0xFF00A76F),
              active,
            ),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  const _SplashBackgroundPainter({required this.progress});

  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE8FFF2), Color(0xFFFFFCF4), AppColors.white],
        stops: [0, 0.46, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final softGreen = Paint()
      ..color = const Color(0xFFCDEEDB).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    final paleGreen = Paint()
      ..color = const Color(0xFFE4F6EA).withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    final teal = Paint()
      ..color = const Color(0xFF007F68).withValues(alpha: 0.82)
      ..style = PaintingStyle.fill;
    final line = Paint()
      ..color = const Color(0xFFA6D8BE).withValues(alpha: 0.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawOval(
      Rect.fromLTWH(
        -size.width * 0.35,
        -size.height * 0.08,
        size.width * 0.9,
        size.height * 0.25,
      ),
      paleGreen,
    );

    final waveLift = 18 * progress;
    final bottomWave = Path()
      ..moveTo(0, size.height * 0.88 - waveLift)
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.8,
        size.width * 0.55,
        size.height * 0.96 - waveLift,
        size.width,
        size.height * 0.78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomWave, softGreen);

    final darkWave = Path()
      ..moveTo(size.width * 0.72, size.height)
      ..cubicTo(
        size.width * 0.82,
        size.height * 0.91 + (10 * progress),
        size.width * 0.92,
        size.height * 0.88,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(darkWave, teal);

    final orbit = Path()
      ..moveTo(size.width * 0.16, size.height * 0.36)
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * (0.21 + progress * 0.015),
        size.width * 0.86,
        size.height * 0.36,
      );
    canvas.drawPath(orbit, line);

    for (var i = 0; i < 18; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.75 + (i % 6) * 20, 24 + (i ~/ 6) * 20),
        1.8,
        paleGreen,
      );
    }
    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(
        Offset(16 + (i % 4) * 18, size.height * 0.78 + (i ~/ 4) * 18),
        1.6,
        softGreen,
      );
    }

    final leftDot = Offset(size.width * 0.16, size.height * 0.36);
    final rightDot = Offset(size.width * 0.86, size.height * 0.36);
    canvas.drawCircle(leftDot, 5 + (progress * 2), softGreen);
    canvas.drawCircle(rightDot, 6, softGreen);
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
