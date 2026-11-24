import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/features/onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _floatController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _tagSlide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.75, curve: Curves.elasticOut),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _tagSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _introController,
            curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic),
          ),
        );

    _introController.forward();
    _timer = Timer(const Duration(milliseconds: 2800), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: const OnboardingScreen(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _introController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.splashBg,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Image.asset(
              AppAssets.bg,
              fit: BoxFit.cover,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.deepPurple.withValues(alpha: 0.25),
                  AppColors.deepPurple.withValues(alpha: 0.35),
                  const Color(0xFF0B0520).withValues(alpha: 0.78),
                ],
              ),
            ),
          ),
          _floatingBlock(
            top: size.height * 0.08,
            left: size.width * 0.08,
            asset: AppAssets.blockTPurple,
            width: 72,
            phase: 0,
          ),
          _floatingBlock(
            top: size.height * 0.14,
            right: size.width * 0.08,
            asset: AppAssets.blockCornerOrange,
            width: 64,
            phase: 0.7,
          ),
          _floatingBlock(
            bottom: size.height * 0.22,
            left: size.width * 0.06,
            asset: AppAssets.blockSquareGreen,
            width: 58,
            phase: 1.2,
          ),
          _floatingBlock(
            bottom: size.height * 0.18,
            right: size.width * 0.07,
            asset: AppAssets.blockLBlue,
            width: 66,
            phase: 1.8,
          ),
          _floatingBlock(
            top: size.height * 0.52,
            left: size.width * 0.14,
            asset: AppAssets.blocksCluster,
            width: 54,
            phase: 0.3,
            opacity: 0.7,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.neonCyan.withValues(alpha: 0.22),
                                  blurRadius: 50,
                                  spreadRadius: 4,
                                ),
                                BoxShadow(
                                  color: AppColors.pink.withValues(alpha: 0.12),
                                  blurRadius: 60,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              AppAssets.logoFull,
                              width: size.width * 0.72,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Image.asset(
                                AppAssets.logoSymbol,
                                width: 160,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          SlideTransition(
                            position: _tagSlide,
                            child: FadeTransition(
                              opacity: _logoFade,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.cardDark.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.neonCyan.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: const Text(
                                  'ULTIMATE PUZZLE ADVENTURE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  FadeTransition(
                    opacity: _logoFade,
                    child: Column(
                      children: [
                        Container(
                          width: size.width * 0.55,
                          height: 10,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: AnimatedBuilder(
                              animation: _introController,
                              builder: (_, _) => FractionallySizedBox(
                                widthFactor: 0.25 + (_introController.value * 0.75),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.neonCyan,
                                        AppColors.electricBlue,
                                        AppColors.pink,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.neonCyan.withValues(alpha: 0.7),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Loading blocks...',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _floatingBlock({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required String asset,
    required double width,
    required double phase,
    double opacity = 0.95,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (_, child) {
          final t = _floatController.value * math.pi * 2 + phase;
          return Transform.translate(
            offset: Offset(0, math.sin(t) * 8),
            child: Transform.rotate(
              angle: math.sin(t * 0.8) * 0.06,
              child: Opacity(opacity: opacity, child: child),
            ),
          );
        },
        child: Image.asset(
          asset,
          width: width,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
