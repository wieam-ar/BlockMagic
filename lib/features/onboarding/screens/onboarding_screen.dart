import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/home/screens/home_screen.dart';

/// Native onboarding: real widgets instead of baked-in artwork, so everything
/// is crisp, animated and smooth on any screen ratio.
///
/// - Parallax: background, hero and text move at different speeds while swiping.
/// - No blur filters, no giant full-screen images per page (cheap on Android).
/// - Hero items float (ToonBob), dots stretch smoothly, last CTA pulses.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  bool _leaving = false;

  static const _slides = <_Slide>[
    _Slide(
      title: 'DROP & CLEAR',
      body: 'Drag the pieces onto the board and fill full rows or columns to clear them.',
      color: Toon.nebulaCyan,
      kind: _Hero.board,
    ),
    _Slide(
      title: 'POWER BOOSTERS',
      body: 'Undo, Shuffle, Hammer and Bomb rescue you from tight spots.',
      color: Toon.nebulaMagenta,
      kind: _Hero.boosters,
    ),
    _Slide(
      title: 'COMBO & WIN',
      body: 'Chain clears for big combos, beat your record and collect rewards.',
      color: Toon.gold,
      kind: _Hero.rewards,
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final a in [
      AppAssets.background,
      AppAssets.mascot,
      AppAssets.blocksCluster,
      AppAssets.hammer,
      AppAssets.bomb,
      AppAssets.shuffle,
      AppAssets.undo,
      AppAssets.trophy,
      AppAssets.star1,
      AppAssets.star2,
      AppAssets.star3,
      AppAssets.coins,
      AppAssets.diamond,
    ]) {
      precacheImage(AssetImage(a), context, onError: (_, _) {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Fractional page position (smooth while dragging).
  double get _p {
    final c = _controller;
    if (c.hasClients && c.position.haveDimensions) return c.page ?? _page.toDouble();
    return _page.toDouble();
  }

  void _finish() {
    if (_leaving) return;
    _leaving = true;
    HapticFeedback.lightImpact();
    Navigator.pushReplacement(context, toonRoute(const HomeScreen()));
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_page >= _slides.length - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 520), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: Toon.space0,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Slow parallax background.
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, child) => Transform.translate(offset: Offset(-_p * 10, 0), child: child),
              child: Transform.scale(
                scale: 1.12,
                child: Image.asset(
                  AppAssets.background,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Toon.skyTop, Toon.skyMid, Toon.skyBottom],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Dark vignette so text always reads well.
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33140B45), Color(0x00140B45), Color(0xCC140B45)],
                  stops: [0, .45, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _skipBar(last),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _slides.length,
                    onPageChanged: (i) {
                      HapticFeedback.selectionClick();
                      setState(() => _page = i);
                    },
                    itemBuilder: (_, i) => _SlideView(index: i, slide: _slides[i], controller: _controller, fallbackPage: () => _page),
                  ),
                ),
                _footer(last),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skipBar(bool last) {
    return SizedBox(
      height: 56,
      child: Align(
        alignment: Alignment.centerRight,
        child: AnimatedOpacity(
          opacity: last ? 0 : 1,
          duration: const Duration(milliseconds: 250),
          child: IgnorePointer(
            ignoring: last,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _finish,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    color: Toon.outline.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Toon.creamBorder.withValues(alpha: .6), width: 2),
                  ),
                  child: const Text(
                    'SKIP',
                    style: TextStyle(color: Toon.ink, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.6),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer(bool last) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 6, 28, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, _) {
              final p = _p;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    Builder(builder: (_) {
                      final t = (1 - (p - i).abs()).clamp(0.0, 1.0).toDouble();
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 10 + 24 * t,
                        height: 10,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Color.lerp(Colors.white.withValues(alpha: .35), _slides[i].color, t),
                          border: Border.all(color: Toon.outline, width: 2),
                        ),
                      );
                    }),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ToonButton(
              label: last ? "LET'S PLAY!" : 'NEXT',
              icon: last ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
              fontSize: 20,
              pulse: last,
              onTap: _next,
            ),
          ),
        ],
      ),
    );
  }
}

enum _Hero { board, boosters, rewards }

class _Slide {
  const _Slide({required this.title, required this.body, required this.color, required this.kind});
  final String title;
  final String body;
  final Color color;
  final _Hero kind;
}

/// One page: hero (fast parallax) + text (slow parallax).
class _SlideView extends StatelessWidget {
  const _SlideView({required this.index, required this.slide, required this.controller, required this.fallbackPage});

  final int index;
  final _Slide slide;
  final PageController controller;
  final int Function() fallbackPage;

  double get _p {
    if (controller.hasClients && controller.position.haveDimensions) return controller.page ?? fallbackPage().toDouble();
    return fallbackPage().toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final heroSize = math.min(w * .86, 360.0);

    final hero = SizedBox(
      width: heroSize,
      height: heroSize,
      child: _HeroArt(kind: slide.kind, color: slide.color, size: heroSize),
    );

    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: StrokeText(slide.title, size: 34, color: slide.color, stroke: toonDarken(slide.color, .3), strokeWidth: 10),
          ),
          const SizedBox(height: 12),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Toon.ink, fontSize: 16, height: 1.35, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, _) {
          // hero / text are built once above; only their transforms change.
          final d = index - _p; // -1 … 0 … 1
          final a = d.abs().clamp(0.0, 1.0).toDouble();
          return Opacity(
            opacity: (1 - a * .9).clamp(0.0, 1.0).toDouble(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  flex: 6,
                  child: Transform.translate(
                    offset: Offset(d * w * .25, 0), // hero drifts faster
                    child: Transform.scale(scale: 1 - .14 * a, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: hero))),
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  flex: 3,
                  child: Transform.translate(
                    offset: Offset(-d * w * .12, 0), // text lags behind
                    child: Center(child: text),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ───────────────────────── hero artwork ─────────────────────────

class _HeroArt extends StatelessWidget {
  const _HeroArt({required this.kind, required this.color, required this.size});
  final _Hero kind;
  final Color color;
  final double size;

  Widget _img(String asset, double s, IconData fallback) => Image.asset(
    asset,
    width: s,
    height: s,
    fit: BoxFit.contain,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => Icon(fallback, color: color, size: s * .7),
  );

  Widget _at(double ax, double ay, Widget child) => Align(alignment: Alignment(ax, ay), child: child);

  @override
  Widget build(BuildContext context) {
    final glow = Center(
      child: Container(
        width: size * .95,
        height: size * .95,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color.withValues(alpha: .55), color.withValues(alpha: 0)]),
        ),
      ),
    );

    switch (kind) {
      case _Hero.board:
      case _Hero.boosters:
        final s = size * .36;
        Widget medal(String asset, IconData icon, Color c) => ToonMedallion(color: c, icon: icon, asset: asset, size: s);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            glow,
            _at(-.55, -.55, ToonBob(amplitude: 6, child: medal(AppAssets.undo, Icons.undo_rounded, Toon.nebulaCyan))),
            _at(.55, -.55, ToonBob(amplitude: 6, phase: .25, child: medal(AppAssets.shuffle, Icons.shuffle_rounded, Toon.nebulaViolet))),
            _at(-.55, .55, ToonBob(amplitude: 6, phase: .5, child: medal(AppAssets.hammer, Icons.build_rounded, Toon.orange))),
            _at(.55, .55, ToonBob(amplitude: 6, phase: .75, child: medal(AppAssets.bomb, Icons.thunderstorm_rounded, Toon.red))),
          ],
        );
      case _Hero.rewards:
        return Stack(
          clipBehavior: Clip.none,
          children: [
            glow,
            _at(0, -.05, ToonBob(amplitude: 8, child: _img(AppAssets.trophy, size * .62, Icons.emoji_events_rounded))),
            _at(-.85, -.75, ToonBob(amplitude: 5, phase: .2, child: _img(AppAssets.star3, size * .24, Icons.star_rounded))),
            _at(.85, -.6, ToonBob(amplitude: 5, phase: .6, child: _img(AppAssets.star2, size * .2, Icons.star_rounded))),
            _at(-.8, .8, ToonBob(amplitude: 6, phase: .4, child: _img(AppAssets.coins, size * .26, Icons.monetization_on_rounded))),
            _at(.8, .8, ToonBob(amplitude: 6, phase: .8, child: _img(AppAssets.diamond, size * .26, Icons.diamond_rounded))),
          ],
        );
    }
  }
}