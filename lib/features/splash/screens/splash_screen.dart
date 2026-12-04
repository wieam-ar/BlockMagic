import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/onboarding/screens/onboarding_screen.dart';

/// Splash = the exact artwork (assets/images/splash.png) full-screen,
/// with the loading bar animated on top of it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // Put the picture here and declare it in pubspec.yaml.
  static const _imagePath = 'assets/images/splash.png';

  // The artwork's own pixel size. All overlay coordinates below are in this space,
  // so the bar stays perfectly aligned on every screen size.
  static const _imgW = 852.0;
  static const _imgH = 1846.0;

  // Inner area of the baked-in bar (where the yellow fill lives).
  static const _barLeft = 178.0;
  static const _barTop = 1294.0;
  static const _barWidth = 462.0;
  static const _barHeight = 37.0;

  // Colour of the empty part of the track (used to hide the baked-in fill).
  // If you see a visible patch, tweak this to match the image.
  static const _trackColor = Color(0xFF1B0F5C);

  static const _loadDuration = Duration(milliseconds: 3000);

  late final AnimationController _progress;
  late final Animation<double> _value;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _loadDuration);
    _value = CurvedAnimation(parent: _progress, curve: Curves.easeInOutCubic);

    _progress.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _navTimer = Timer(const Duration(milliseconds: 400), _goNext);
      }
    });

    // Wait for the image to be decoded so it never pops in, then start loading.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await precacheImage(const AssetImage(_imagePath), context);
      } catch (_) {}
      if (mounted) _progress.forward();
    });
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(toonRoute(const OnboardingScreen()));
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  Widget _animatedBar() {
    return AnimatedBuilder(
      animation: _value,
      builder: (_, _) {
        final t = _value.value;
        const r = BorderRadius.all(Radius.circular(_barHeight));
        return SizedBox(
          width: _barWidth,
          height: _barHeight,
          child: Stack(
            children: [
              // hides the static fill that is painted in the artwork
              Container(decoration: const BoxDecoration(color: _trackColor, borderRadius: r)),
              // animated fill
              Container(
                width: _barWidth * t,
                decoration: const BoxDecoration(
                  borderRadius: r,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFEE7A), Color(0xFFFFD43B), Color(0xFFFFA800)],
                  ),
                  boxShadow: [BoxShadow(color: Color(0x88FFD43B), blurRadius: 10)],
                ),
              ),
              // moving shine
              if (t > .05)
                Positioned(
                  left: math.max(0, _barWidth * t - 40),
                  top: 4,
                  child: Container(
                    width: 26,
                    height: 7,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _trackColor,
      body: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _imgW,
            height: _imgH,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset(_imagePath, fit: BoxFit.fill)),
                Positioned(left: _barLeft, top: _barTop, child: _animatedBar()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}