import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../auth/mpin_screen.dart';

/// Immutable slide definition for the Sherry Bank onboarding flow.
class OnboardingSlide {
  final String titleTop;
  final String titleHighlight;
  final String description;
  final String imageAsset;

  const OnboardingSlide({
    required this.titleTop,
    required this.titleHighlight,
    required this.description,
    required this.imageAsset,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  int _currentPage = 0;

  static const List<OnboardingSlide> _slides = [
    OnboardingSlide(
      titleTop: 'Your Bank,',
      titleHighlight: 'In Your Hands',
      description:
          'Access your accounts, send money, pay bills and manage your finances — anytime, anywhere.',
      imageAsset: AppAssets.onboard1,
    ),
    OnboardingSlide(
      titleTop: 'Manage Your Money',
      titleHighlight: 'with Ease',
      description:
          'Send money, pay bills, track your spending, manage your cards — all in one place.',
      imageAsset: AppAssets.onboard2,
    ),
    OnboardingSlide(
      titleTop: 'Safe, Simple &',
      titleHighlight: 'Always With You',
      description:
          'Your security is our top priority. Enjoy a seamless banking experience with 24/7 support, anytime, anywhere.',
      imageAsset: AppAssets.onboard3,
    ),
  ];

  // Keep 3-dot visual progress indicator matching the 3-step Figma onboarding design.
  int get _indicatorCount => math.max(3, _slides.length);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _navigateToMpin() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const MpinScreen(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  void _onNextPressed() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _navigateToMpin();
    }
  }

  void _onBackPressed() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Soft corner pastel waves matching the Figma brand canvas
            const Positioned.fill(
              child: CustomPaint(
                painter: _OnboardingBackdropPainter(),
              ),
            ),

            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Brand header logo
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Image.asset(
                          AppAssets.logo,
                          height: 76,
                          fit: BoxFit.contain,
                        ),
                      ),

                      // Interactive PageView for onboarding slides
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _slides.length,
                          onPageChanged: (index) {
                            setState(() => _currentPage = index);
                          },
                          itemBuilder: (context, index) {
                            return _OnboardingSlideView(slide: _slides[index]);
                          },
                        ),
                      ),

                      // Pagination dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_indicatorCount, (index) {
                          final bool isActive = index == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            width: isActive ? 9 : 8,
                            height: isActive ? 9 : 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive
                                  ? AppColors.brandMint
                                  : AppColors.dotInactive,
                            ),
                          );
                        }),
                      ),

                      // Bottom Skip/Back & Next/Get Started controls
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: _currentPage == 0
                                      ? TextButton(
                                          key: const ValueKey('skip_btn'),
                                          onPressed: _navigateToMpin,
                                          style: TextButton.styleFrom(
                                            foregroundColor: AppColors.skipText,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 12,
                                            ),
                                          ),
                                          child: Text(
                                            'Skip',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.skipText,
                                            ),
                                          ),
                                        )
                                      : TextButton(
                                          key: const ValueKey('back_btn'),
                                          onPressed: _onBackPressed,
                                          style: TextButton.styleFrom(
                                            foregroundColor: AppColors.skipText,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 12,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.arrow_back_rounded,
                                                size: 18,
                                                color: AppColors.skipText,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Back',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.skipText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.brandMint.withValues(
                                          alpha: 0.28,
                                        ),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _onNextPressed,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.brandMint,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _currentPage == _slides.length - 1
                                              ? 'Get Started'
                                              : 'Next',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideView extends StatelessWidget {
  final OnboardingSlide slide;

  const _OnboardingSlideView({required this.slide});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxHeight < 460;
        final double titleSize = isCompact ? 26 : 31;
        final double descSize = isCompact ? 14 : 15;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 3D hero artwork
              Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: isCompact ? 8 : 16,
                    ),
                    child: Image.asset(
                      slide.imageAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              SizedBox(height: isCompact ? 6 : 12),

              // Two-tone headline matching Figma layout
              Text(
                slide.titleTop,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: titleSize,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandNavy,
                  height: 1.15,
                  letterSpacing: -0.6,
                ),
              ),
              Text(
                slide.titleHighlight,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: titleSize,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandMint,
                  height: 1.18,
                  letterSpacing: -0.6,
                ),
              ),

              SizedBox(height: isCompact ? 8 : 14),

              // Supporting copy
              Text(
                slide.description,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: descSize,
                  fontWeight: FontWeight.w400,
                  color: AppColors.lightTextSecondary,
                  height: 1.55,
                ),
              ),

              SizedBox(height: isCompact ? 14 : 24),
            ],
          ),
        );
      },
    );
  }
}

/// Draws subtle top-left mint and bottom-right lavender curves so white
/// illustrations blend seamlessly while preserving the Figma corner accents.
class _OnboardingBackdropPainter extends CustomPainter {
  const _OnboardingBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint mintPaint = Paint()
      ..color = AppColors.brandMint.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final Path topLeftWave = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.42, 0)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.09,
        0,
        size.height * 0.14,
      )
      ..close();
    canvas.drawPath(topLeftWave, mintPaint);

    final Paint lavenderPaint = Paint()
      ..color = AppColors.brandPurple.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final Path bottomRightWave = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width * 0.45, size.height)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.90,
        size.width,
        size.height * 0.78,
      )
      ..close();
    canvas.drawPath(bottomRightWave, lavenderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}