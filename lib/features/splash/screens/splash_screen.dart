import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _float;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();
    _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))
      ..repeat(reverse: true);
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
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: ToonBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _block(top: size.height * .08, left: size.width * .08, asset: AppAssets.blockTPurple, w: 72, phase: 0),
            _block(top: size.height * .14, right: size.width * .08, asset: AppAssets.blockCornerOrange, w: 64, phase: .7),
            _block(bottom: size.height * .22, left: size.width * .06, asset: AppAssets.blockSquareGreen, w: 58, phase: 1.2),
            _block(bottom: size.height * .18, right: size.width * .07, asset: AppAssets.blockLBlue, w: 66, phase: 1.8),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          FadeTransition(
                            opacity: _logoFade,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SunBurst(size: size.width * .8),
                                  Image.asset(
                                    AppAssets.logoFull,
                                    width: size.width * .65,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => const AnimatedToonTitle('BLOCK NOVA', size: 42),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const AnimatedToonTitle(
                            'ULTIMATE PUZZLE ADVENTURE',
                            size: 16,
                            delay: Duration(milliseconds: 700),
                            stroke: Toon.outline,
                          ),
                          const SizedBox(height: 40),
                          Container(
                            width: size.width * .6,
                            height: 26,
                            padding: const EdgeInsets.all(3.5),
                            decoration: BoxDecoration(
                              color: Toon.outline,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white.withValues(alpha: .6), width: 2),
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: AnimatedBuilder(
                                animation: _intro,
                                builder: (_, _) => FractionallySizedBox(
                                  widthFactor: .12 + _intro.value * .88,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: const LinearGradient(colors: [Toon.gold, Toon.orange]),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const StrokeText('LOADING...', size: 16, strokeWidth: 5),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _block({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required String asset,
    required double w,
    required double phase,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: AnimatedBuilder(
        animation: _float,
        builder: (_, child) {
          final t = _float.value * math.pi * 2 + phase;
          return Transform.translate(
            offset: Offset(0, math.sin(t) * 10),
            child: Transform.rotate(angle: math.sin(t * .8) * .08, child: child),
          );
        },
        child: Image.asset(asset, width: w, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
      ),
    );
  }
}
