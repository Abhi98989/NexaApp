import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/image_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/local_storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _ambientController;
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _roles.length - 1;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // Disable continuous repeating animation in automated widget tests
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (!isTest) {
      _ambientController.repeat(reverse: true);
    } else {
      _ambientController.value = 0.5;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  Future<void> _goToExplore() async {
    await LocalStorage().saveData('has_seen_onboarding', 'true');
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRouter.explore);
  }

  Future<void> _goToLogin() async {
    await LocalStorage().saveData('has_seen_onboarding', 'true');
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRouter.login);
  }

  void _continue() {
    if (_isLastPage) {
      _goToLogin();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Pinned Top Bar (Branding + Skip)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 18, 0),
              child: SizedBox(
                height: 55,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Brand Logo + Title
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          ImageConstants.logo,
                          height: 52,
                          width: 52,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.school_rounded,
                            color: AppColors.deepForest,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Nexa',
                                    style: TextStyle(
                                      color: AppColors.deepForest,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'EDU',
                                    style: TextStyle(color: Color(0xFF0F172A)),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Learn • Manage • Grow',
                              style: TextStyle(
                                fontSize: 8.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Skip Action Button
                    if (!_isLastPage)
                      TextButton(
                        key: const ValueKey('onboarding_skip_button'),
                        onPressed: _goToExplore,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(color: AppColors.border, width: 1),
                          ),
                          elevation: 1,
                          shadowColor: Colors.black.withValues(alpha: 0.05),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
            ),

            // 2. Central Content PageView with Parallax & Fluid Slide Transitions
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _roles.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double pageOffset = 0.0;
                      if (_pageController.position.haveDimensions) {
                        pageOffset =
                            (_pageController.page ??
                                _pageController.initialPage.toDouble()) -
                            index;
                      } else {
                        pageOffset = (_currentPage - index).toDouble();
                      }

                      final double absOffset = pageOffset.abs().clamp(0.0, 1.0);
                      final double scale = 1.0 - (absOffset * 0.12);
                      final double opacity = (1.0 - (absOffset * 0.75)).clamp(
                        0.0,
                        1.0,
                      );

                      return Opacity(
                        opacity: opacity,
                        child: Transform.scale(
                          scale: scale,
                          child: _GrandHeroSlide(
                            role: _roles[index],
                            ambientController: _ambientController,
                            pageOffset: pageOffset,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 3. Pinned Bottom Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dot Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_roles.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 5.5,
                        width: isActive ? 28 : 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.deepForest
                              : const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 12),

                  // Main Interactive Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      key: const ValueKey('onboarding_primary_button'),
                      onPressed: _continue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepForest,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: AppColors.deepForest.withValues(
                          alpha: 0.35,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isLastPage
                                ? 'Get Started with NexaEDU'
                                : 'Continue',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _isLastPage
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_forward_ios_rounded,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  // Institutional Login Link
                  GestureDetector(
                    key: const ValueKey('onboarding_sign_in_container'),
                    onTap: _goToLogin,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 13,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Accounts are provided by school admin • ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'Log in',
                            style: TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Feature Badge Model
// ============================================================================
class _FloatingFeature {
  final String title;
  final IconData icon;

  const _FloatingFeature(this.title, this.icon);
}

// ============================================================================
// Model Data for Onboarding Roles
// ============================================================================
class _RoleOnboardingModel {
  final String roleBadge;
  final IconData roleIcon;
  final String title;
  final String subtitle;
  final String assetPath;
  final List<_FloatingFeature> leftFeatures;
  final List<_FloatingFeature> rightFeatures;

  const _RoleOnboardingModel({
    required this.roleBadge,
    required this.roleIcon,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.leftFeatures,
    required this.rightFeatures,
  });
}

final List<_RoleOnboardingModel> _roles = [
  // Role 1: Teachers
  _RoleOnboardingModel(
    roleBadge: 'Teachers',
    roleIcon: Icons.co_present_rounded,
    title: 'Everything You Need\nto Teach Better',
    subtitle: 'Save time, stay organized and inspire your students.',
    assetPath: ImageConstants.onboardTeacher,
    leftFeatures: const [
      _FloatingFeature('My Classes', Icons.meeting_room_outlined),
      _FloatingFeature('Attendance', Icons.how_to_reg_outlined),
      _FloatingFeature('Lesson Plans', Icons.menu_book_outlined),
      _FloatingFeature('Timetable', Icons.schedule_outlined),
    ],
    rightFeatures: const [
      _FloatingFeature('Assignments', Icons.assignment_outlined),
      _FloatingFeature('Study Notes', Icons.folder_outlined),
      _FloatingFeature('Parent Chat', Icons.chat_bubble_outline_rounded),
      _FloatingFeature('Gradebook', Icons.grade_outlined),
    ],
  ),

  // Role 2: Students
  _RoleOnboardingModel(
    roleBadge: 'Students',
    roleIcon: Icons.school_rounded,
    title: 'Learn, Track & Achieve\nYour Goals',
    subtitle: 'Your entire academic journey right at your fingertips.',
    assetPath: ImageConstants.onboardStudent,
    leftFeatures: const [
      _FloatingFeature('Class Routine', Icons.calendar_month_outlined),
      _FloatingFeature('Attendance', Icons.fact_check_outlined),
      _FloatingFeature('Digital Notes', Icons.local_library_outlined),
      _FloatingFeature('E-Library', Icons.menu_book_outlined),
    ],
    rightFeatures: const [
      _FloatingFeature('Homework', Icons.task_alt_rounded),
      _FloatingFeature('Exam Marks', Icons.trending_up_rounded),
      _FloatingFeature('Fee Status', Icons.receipt_long_outlined),
      _FloatingFeature('Notice Board', Icons.campaign_outlined),
    ],
  ),

  // Role 3: Administrators
  _RoleOnboardingModel(
    roleBadge: 'Administrators',
    roleIcon: Icons.admin_panel_settings_rounded,
    title: 'Complete Control of\nYour Institution',
    subtitle: 'Manage your entire school or college with real-time tools.',
    assetPath: ImageConstants.onboardAdmin,
    leftFeatures: const [
      _FloatingFeature('Students & Staff', Icons.people_outline_rounded),
      _FloatingFeature('Live Attendance', Icons.analytics_outlined),
      _FloatingFeature('Admissions', Icons.app_registration_rounded),
      _FloatingFeature('Fee Collection', Icons.payments_outlined),
    ],
    rightFeatures: const [
      _FloatingFeature('Reports', Icons.description_outlined),
      _FloatingFeature('SMS Broadcast', Icons.notifications_active_outlined),
      _FloatingFeature('Accounts', Icons.account_balance_wallet_outlined),
      _FloatingFeature('Exam Config', Icons.assignment_turned_in_outlined),
    ],
  ),
];

// ============================================================================
// Dead-Center Character Slide with Parallax Animation and 8 Floating Badges
// ============================================================================
class _GrandHeroSlide extends StatelessWidget {
  const _GrandHeroSlide({
    required this.role,
    required this.ambientController,
    required this.pageOffset,
  });

  final _RoleOnboardingModel role;
  final AnimationController ambientController;
  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableH = constraints.maxHeight;
        final availableW = constraints.maxWidth;
        final stageH = (availableH * 0.65).clamp(240.0, 360.0);
        final charW = (availableW * 0.46).clamp(140.0, 186.0);
        final charH = stageH * 0.90;
        final glowSize = stageH * 0.96;

        return Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Role Badge Pill
                  Transform.translate(
                    offset: Offset(pageOffset * 16.0, 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepForest.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.deepForest.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            role.roleIcon,
                            size: 14,
                            color: AppColors.deepForest,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            role.roleBadge,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepForest,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // 2. Title with Subtle Parallax
                  Transform.translate(
                    offset: Offset(pageOffset * 22.0, 0),
                    child: Text(
                      role.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.5,
                        height: 1.18,
                      ),
                    ),
                  ),

                  const SizedBox(height: 3),

                  // 3. Subtitle with Subtle Parallax
                  Transform.translate(
                    offset: Offset(pageOffset * 26.0, 0),
                    child: Text(
                      role.subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.3,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 4. Center Character + Radial Spread + 8 Floating Badges (DEAD CENTER)
                  SizedBox(
                    height: stageH,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // A. DeepForest Radial Spread Glow Background
                        AnimatedBuilder(
                          animation: ambientController,
                          builder: (context, child) {
                            final pulse =
                                0.94 +
                                (math.sin(
                                      ambientController.value * 2 * math.pi,
                                    ) *
                                    0.06);
                            return Transform.scale(
                              scale: pulse,
                              child: Container(
                                width: glowSize,
                                height: glowSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      AppColors.deepForest.withValues(
                                        alpha: 0.24,
                                      ),
                                      AppColors.deepForest.withValues(
                                        alpha: 0.08,
                                      ),
                                      Colors.transparent,
                                    ],
                                    radius: 0.68,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // B. Main Center Character (Large, Perfectly Centered & 100% Unclipped!)
                        Transform.translate(
                          offset: Offset(pageOffset * 28.0, 0),
                          child: AnimatedBuilder(
                            animation: ambientController,
                            builder: (context, child) {
                              final floatY =
                                  math.sin(
                                    ambientController.value * 2 * math.pi,
                                  ) *
                                  4.0;
                              return Transform.translate(
                                offset: Offset(0, floatY),
                                child: child,
                              );
                            },
                            child: Container(
                              width: charW,
                              height: charH,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: AppColors.deepForest.withValues(
                                    alpha: 0.25,
                                  ),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.deepForest.withValues(
                                      alpha: 0.2,
                                    ),
                                    blurRadius: 26,
                                    offset: const Offset(0, 10),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // Mint backdrop
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          const Color(0xFFF1FDF7),
                                          AppColors.deepForest.withValues(
                                            alpha: 0.08,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // High-Res Centered Character
                                  Image.asset(
                                    role.assetPath,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                    errorBuilder:
                                        (context, error, stackTrace) => Center(
                                          child: Icon(
                                            role.roleIcon,
                                            size: 76,
                                            color: AppColors.deepForest
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                  ),

                                  // Bottom subtle gradient vignette
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    height: 54,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            const Color(
                                              0xFF0F172A,
                                            ).withValues(alpha: 0.38),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // C. Floating Left Badges (With Responsive Swiping Glide)
                        Positioned(
                          left: 0,
                          top: 12,
                          bottom: 12,
                          child: Transform.translate(
                            offset: Offset(-pageOffset * 48.0, 0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: List.generate(
                                role.leftFeatures.length,
                                (i) {
                                  final item = role.leftFeatures[i];
                                  return AnimatedBuilder(
                                    animation: ambientController,
                                    builder: (context, child) {
                                      final floatOffset =
                                          math.sin(
                                            ambientController.value *
                                                    2 *
                                                    math.pi +
                                                (i * 0.8),
                                          ) *
                                          3.5;
                                      return Transform.translate(
                                        offset: Offset(0, floatOffset),
                                        child: _FloatingChip(
                                          item: item,
                                          isLeft: true,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        // D. Floating Right Badges (With Responsive Swiping Glide)
                        Positioned(
                          right: 0,
                          top: 12,
                          bottom: 12,
                          child: Transform.translate(
                            offset: Offset(pageOffset * 48.0, 0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(
                                role.rightFeatures.length,
                                (i) {
                                  final item = role.rightFeatures[i];
                                  return AnimatedBuilder(
                                    animation: ambientController,
                                    builder: (context, child) {
                                      final floatOffset =
                                          math.sin(
                                            ambientController.value *
                                                    2 *
                                                    math.pi +
                                                (i * 0.8 + 1.2),
                                          ) *
                                          3.5;
                                      return Transform.translate(
                                        offset: Offset(0, floatOffset),
                                        child: _FloatingChip(
                                          item: item,
                                          isLeft: false,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// Modern Glassmorphic Floating Chip Widget (Enhanced with AppColors.deepForest)
// ============================================================================
class _FloatingChip extends StatelessWidget {
  const _FloatingChip({required this.item, required this.isLeft});

  final _FloatingFeature item;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 110),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.deepForest.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForest.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.deepForest.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(item.icon, size: 12, color: AppColors.deepForest),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              item.title,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
                height: 1.15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
