import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/home/screens/home_screen.dart';

/// Onboarding = the three artworks shown exactly as designed, swipeable,
/// with invisible tap zones placed over the baked-in "Skip" and CTA buttons.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  // Artwork pixel size. Every Rect below is in this coordinate space, so the tap
  // zones stay aligned with the drawn buttons on any screen size.
  static const _imgW = 852.0;
  static const _imgH = 1846.0;

  static const _slides = <_Slide>[
    _Slide(
      asset: 'assets/images/onboarding_1.png',
      skip: Rect.fromLTWH(631, 43, 184, 79),
      cta: Rect.fromLTWH(158, 1543, 536, 104),
    ),
    _Slide(
      asset: 'assets/images/onboarding_2.png',
      skip: Rect.fromLTWH(612, 38, 202, 80),
      cta: Rect.fromLTWH(176, 1585, 500, 115),
    ),
    _Slide(
      asset: 'assets/images/onboarding_3.png',
      skip: Rect.fromLTWH(617, 31, 199, 77),
      cta: Rect.fromLTWH(165, 1627, 525, 125),
    ),
  ];

  final PageController _controller = PageController();
  late final AnimationController _pulse;
  int _page = 0;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode all pages up front so swiping never shows a blank frame.
    for (final s in _slides) {
      precacheImage(AssetImage(s.asset), context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _finish() {
    if (_leaving) return;
    _leaving = true;
    Navigator.pushReplacement(context, toonRoute(const HomeScreen()));
  }

  void _next() {
    if (_page >= _slides.length - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    }
  }

  Widget _page_(int i) {
    final s = _slides[i];
    return Stack(
      fit: StackFit.expand,
      children: [
        // Blurred copy fills any leftover space on unusual screen ratios.
        RepaintBoundary(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Image.asset(s.asset, fit: BoxFit.cover),
          ),
        ),
        FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: _imgW,
            height: _imgH,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset(s.asset, fit: BoxFit.fill)),
                _TapZone(rect: s.skip, label: 'Skip', onTap: _finish),
                _TapZone(
                  rect: s.cta,
                  label: i == _slides.length - 1 ? 'Get started' : 'Next',
                  onTap: _next,
                  pulse: _pulse,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF140B45),
      body: PageView.builder(
        controller: _controller,
        itemCount: _slides.length,
        onPageChanged: (i) {
          HapticFeedback.selectionClick();
          setState(() => _page = i);
        },
        itemBuilder: (_, i) => _page_(i),
      ),
    );
  }
}

/// Invisible button over the artwork: press feedback + a soft pulsing glow.
class _TapZone extends StatefulWidget {
  final Rect rect;
  final String label;
  final VoidCallback onTap;
  final Animation<double>? pulse;
  const _TapZone({required this.rect, required this.label, required this.onTap, this.pulse});

  @override
  State<_TapZone> createState() => _TapZoneState();
}

class _TapZoneState extends State<_TapZone> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.rect;
    final radius = BorderRadius.circular(r.height / 2);
    return Positioned(
      left: r.left,
      top: r.top,
      width: r.width,
      height: r.height,
      child: Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          child: AnimatedBuilder(
            animation: widget.pulse ?? const AlwaysStoppedAnimation(0.0),
            builder: (_, _) {
              final p = widget.pulse?.value ?? 0.0;
              return AnimatedScale(
                scale: _down ? .96 : 1,
                duration: const Duration(milliseconds: 90),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: Colors.white.withValues(alpha: _down ? .22 : 0),
                    border: widget.pulse == null
                        ? null
                        : Border.all(color: Colors.white.withValues(alpha: .10 + .30 * p), width: 3),
                    boxShadow: widget.pulse == null
                        ? null
                        : [BoxShadow(color: Colors.white.withValues(alpha: .22 * p), blurRadius: 26, spreadRadius: 3 * p)],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Slide {
  final String asset;
  final Rect skip;
  final Rect cta;
  const _Slide({required this.asset, required this.skip, required this.cta});
}