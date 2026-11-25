import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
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
      title: 'DRAG & PLACE',
      subtitle: 'Pick colorful 3D shapes and place them on the board with smooth drag-and-drop controls.',
      hero: AppAssets.blocksCluster,
      accents: [AppAssets.blockTPurple, AppAssets.blockSquareGreen, AppAssets.blockLine4Yellow],
    ),
    _OnboardSlide(
      title: 'CLEAR LINES',
      subtitle: 'Fill rows or columns to blast lines, build combos, and chase a new best score.',
      hero: AppAssets.trophy,
      accents: [AppAssets.star1, AppAssets.star2, AppAssets.star3],
    ),
    _OnboardSlide(
      title: 'USE BOOSTERS',
      subtitle: 'Hammer, Bomb, Shuffle, and Undo help you escape tight spots and keep the run alive.',
      hero: AppAssets.chest,
      accents: [AppAssets.hammer, AppAssets.bomb, AppAssets.shuffle, AppAssets.undo],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.pushReplacement(context, toonRoute(const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _slides.length - 1;
    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
                        child: Row(
                          children: [
                            Image.asset(AppAssets.logoSymbol, height: 38, errorBuilder: (_, _, _) => const SizedBox()),
                            const Spacer(),
                            TextButton(
                              onPressed: _finishOnboarding,
                              child: const StrokeText('SKIP', size: 15, strokeWidth: 4),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 400,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _slides.length,
                          onPageChanged: (i) => setState(() => _currentPage = i),
                          itemBuilder: (context, index) {
                            final slide = _slides[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 22),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 160,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const SunBurst(size: 240),
                                        PopIn(
                                          duration: const Duration(milliseconds: 800),
                                          child: Image.asset(
                                            slide.hero,
                                            width: 120,
                                            height: 120,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) => Image.asset(AppAssets.logoSymbol, width: 110),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (int i = 0; i < slide.accents.length; i++)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 6),
                                          child: PopIn(
                                            delay: Duration(milliseconds: 500 + i * 140),
                                            from: const Offset(0, 30),
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: Toon.cream,
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(color: Toon.creamBorder, width: 3),
                                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), offset: const Offset(0, 4), blurRadius: 5)],
                                              ),
                                              child: Image.asset(slide.accents[i], width: 36, height: 36, fit: BoxFit.contain,
                                                  errorBuilder: (_, _, _) => const SizedBox(width: 36, height: 36)),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  AnimatedToonTitle(slide.title, size: 30),
                                  const SizedBox(height: 8),
                                  PopIn(
                                    delay: const Duration(milliseconds: 600),
                                    from: const Offset(0, 40),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 420),
                                      child: ToonPanel(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        radius: 20,
                                        child: Text(
                                          slide.subtitle,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 14, height: 1.4, color: Toon.ink, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 30 : 12,
                            height: 12,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: active ? Toon.gold : Colors.white.withValues(alpha: .45),
                              border: Border.all(color: Toon.outline, width: 2),
                            ),
                          );
                        }),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
                        child: ToonButton(
                          label: isLast ? 'START PLAYING' : 'NEXT',
                          icon: isLast ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
                          colors: isLast ? const [Color(0xFFFFD94D), Toon.orange] : const [Color(0xFF6BE58C), Toon.green],
                          pulse: isLast,
                          onTap: () {
                            if (!isLast) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 400),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardSlide {
  final String title;
  final String subtitle;
  final String hero;
  final List<String> accents;
  const _OnboardSlide({
    required this.title,
    required this.subtitle,
    required this.hero,
    required this.accents,
  });
}
