import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/widgets/primary_button.dart';
import 'package:blockmagic/features/home/screens/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardSlide> _slides = const [
    _OnboardSlide(
      title: 'Drag & Place Blocks',
      subtitle:
          'Pick colorful 3D shapes and place them on the board with smooth drag-and-drop controls.',
      background: AppAssets.bgAlt1,
      hero: AppAssets.blocksCluster,
      accents: [
        AppAssets.blockTPurple,
        AppAssets.blockSquareGreen,
        AppAssets.blockLine4Yellow,
      ],
    ),
    _OnboardSlide(
      title: 'Clear Lines & Score',
      subtitle:
          'Fill rows or columns to blast lines, build combos, and chase a new best score.',
      background: AppAssets.bgAlt2,
      hero: AppAssets.trophy,
      accents: [AppAssets.star1, AppAssets.star2, AppAssets.star3],
    ),
    _OnboardSlide(
      title: 'Use Powerful Boosters',
      subtitle:
          'Hammer, Bomb, Shuffle, and Undo help you escape tight spots and keep the run alive.',
      background: AppAssets.bgAlt3,
      hero: AppAssets.chest,
      accents: [
        AppAssets.hammer,
        AppAssets.bomb,
        AppAssets.shuffle,
        AppAssets.undo,
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, animation, _) =>
            FadeTransition(opacity: animation, child: const HomeScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: Image.asset(
              _slides[_currentPage].background,
              key: ValueKey(_slides[_currentPage].background),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => Image.asset(
                AppAssets.bg,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.deepPurple.withValues(alpha: 0.35),
                  AppColors.deepPurple.withValues(alpha: 0.55),
                  const Color(0xFF0B0520).withValues(alpha: 0.92),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Row(
                    children: [
                      Image.asset(AppAssets.logoSymbol, height: 34,
                          errorBuilder: (_, _, _) => const SizedBox()),
                      const Spacer(),
                      TextButton(
                        onPressed: _finishOnboarding,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const Spacer(flex: 2),
                            _SlideIllustration(slide: slide),
                            const Spacer(flex: 2),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.1,
                                shadows: [
                                  Shadow(color: AppColors.neonCyan, blurRadius: 18),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Text(
                                slide.subtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Spacer(flex: 3),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (index) {
                    final active = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: active
                            ? const LinearGradient(
                                colors: [AppColors.neonCyan, AppColors.electricBlue],
                              )
                            : null,
                        color: active ? null : Colors.white24,
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: AppColors.neonCyan.withValues(alpha: 0.6),
                                  blurRadius: 10,
                                ),
                              ]
                            : null,
                      ),
                    );
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: PrimaryGameButton(
                    label: _currentPage == _slides.length - 1 ? 'Start Playing' : 'Next',
                    icon: _currentPage == _slides.length - 1
                        ? Icons.play_arrow_rounded
                        : Icons.arrow_forward_rounded,
                    onTap: () {
                      if (_currentPage < _slides.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                        );
                      } else {
                        _finishOnboarding();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideIllustration extends StatelessWidget {
  final _OnboardSlide slide;
  const _SlideIllustration({required this.slide});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final heroSize = width * 0.42;
    return SizedBox(
      height: width * 0.72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: width * 0.62,
            height: width * 0.62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.electricBlue.withValues(alpha: 0.28),
                  AppColors.pink.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: heroSize + 40,
            height: heroSize + 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              color: AppColors.cardDark.withValues(alpha: 0.35),
              border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.2),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          Image.asset(
            slide.hero,
            width: heroSize,
            height: heroSize,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Image.asset(AppAssets.logoSymbol, width: heroSize),
          ),
          for (int i = 0; i < slide.accents.length; i++)
            _accent(slide.accents[i], i, slide.accents.length, width),
        ],
      ),
    );
  }

  Widget _accent(String asset, int index, int total, double width) {
    final angles = [-0.95, 0.95, -0.35, 0.35];
    final angle = angles[index % angles.length];
    final radius = width * 0.28;
    final dx = radius * (index.isEven ? -0.95 : 0.95) * (index > 1 ? 0.55 : 1.0);
    final dy = index < 2 ? -radius * 0.75 : radius * 0.78;
    final size = index < 2 ? 56.0 : 48.0;
    return Transform.translate(
      offset: Offset(dx + angle * 8, dy),
      child: Transform.rotate(
        angle: angle * 0.12,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.cardDark.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(color: AppColors.neonCyan.withValues(alpha: 0.12), blurRadius: 14),
            ],
          ),
          child: Image.asset(
            asset,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _OnboardSlide {
  final String title;
  final String subtitle;
  final String background;
  final String hero;
  final List<String> accents;
  const _OnboardSlide({
    required this.title,
    required this.subtitle,
    required this.background,
    required this.hero,
    required this.accents,
  });
}
