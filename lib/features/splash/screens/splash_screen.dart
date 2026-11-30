import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/block_cell.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/onboarding/screens/onboarding_screen.dart';

/// Signature moment: seven crystals orbit the logo, then the loader lights
/// them up one by one.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _orbit;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();
    _orbit = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
    _logoScale = Tween<double>(begin: .5, end: 1).animate(
      CurvedAnimation(parent: _intro, curve: const Interval(0, .5, curve: Curves.elasticOut)),
    );
    _logoFade = CurvedAnimation(parent: _intro, curve: const Interval(0, .25, curve: Curves.easeOut));
    _timer = Timer(const Duration(milliseconds: 3200), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(toonRoute(const OnboardingScreen()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _orbit.dispose();
    super.dispose();
  }

  Widget _orbitRing(double stage) {
    return AnimatedBuilder(
      animation: _orbit,
      builder: (_, _) {
        final items = <(double, Widget)>[];
        for (var i = 0; i < CosmicColors.all.length; i++) {
          final a = _orbit.value * math.pi * 2 + i * math.pi * 2 / CosmicColors.all.length;
          final s = math.sin(a);
          final depth = (s + 1) / 2; // 0 = behind the logo, 1 = in front
          items.add((
          s,
          Transform.translate(
            offset: Offset(math.cos(a) * stage * .46, s * stage * .15),
            child: Transform.scale(
              scale: .7 + .4 * depth,
              child: Opacity(
                opacity: .5 + .5 * depth,
                child: Transform.rotate(angle: a, child: BlockCell(color: CosmicColors.all[i], size: 24)),
              ),
            ),
          ),
          ));
        }
        items.sort((x, y) => x.$1.compareTo(y.$1));
        return Transform.rotate(
          angle: -.28,
          child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [for (final it in items) it.$2]),
        );
      },
    );
  }

  Widget _gemLoader() {
    return AnimatedBuilder(
      animation: _intro,
      builder: (_, _) {
        final lit = _intro.value * CosmicColors.all.length;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < CosmicColors.all.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedScale(
                  scale: i < lit ? 1 : .82,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  child: i < lit
                      ? BlockCell(color: CosmicColors.all[i], size: 28)
                      : const BlockCell(color: null, isEmpty: true, size: 28),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final stage = math.min(size.width * .86, 380.0);
    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: stage,
                        height: stage,
                        child: FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                SunBurst(size: stage),
                                Image.asset(
                                  AppAssets.logoFull,
                                  width: stage * .66,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const AnimatedToonTitle('BLOCK NOVA', size: 42),
                                ),
                                IgnorePointer(child: _orbitRing(stage)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const AnimatedToonTitle(
                        'ULTIMATE PUZZLE ADVENTURE',
                        size: 15,
                        delay: Duration(milliseconds: 700),
                        stroke: Toon.nebulaMagenta,
                      ),
                      const SizedBox(height: 44),
                      _gemLoader(),
                      const SizedBox(height: 14),
                      const StrokeText('LOADING FUN...', size: 13, stroke: Toon.outline, strokeWidth: 4, letterSpacing: 2.5),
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