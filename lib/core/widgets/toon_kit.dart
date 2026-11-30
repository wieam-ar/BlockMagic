import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';

/// JELLY POP design language.
///
/// Identity: candy-purple world, soft jelly shapes, chunky dark-grape outlines
/// and a hard "sticker lip" under every surface so things look squishy and
/// pressable. Text is bubbly sticker lettering (thick outline + 3D drop).
/// Signature motifs: polka spots, gloss pills, rising bubbles, 4-point
/// sparkles, light gingham.
///
/// Every legacy token / widget name is kept, so existing screens compile
/// unchanged and simply inherit the new look.
class Toon {
  /// Put a rounded display font here for the full effect, e.g. 'Fredoka',
  /// 'Baloo 2' or 'Lilita One' (add it with google_fonts or as an asset).
  static const String? fontFamily = null;

  // Candy night (kept under the old names)
  static const space0 = Color(0xFF2B1680);
  static const space1 = Color(0xFF3D25AE);
  static const space2 = Color(0xFF6A4BFF);

  // Accents
  static const nebulaViolet = Color(0xFF8B5CFF);
  static const nebulaMagenta = Color(0xFFFF5CCF);
  static const nebulaCyan = Color(0xFF38D9FF);

  // Legacy-named tokens
  static const skyTop = Color(0xFF9B7BFF);
  static const skyMid = Color(0xFF6A47F0);
  static const skyBottom = Color(0xFF3F25B0);
  static const outline = Color(0xFF241060); // chunky grape outline
  static const cream = Color(0xFF5B3FD6);
  static const creamDeep = Color(0xFF3B24A0);
  static const creamBorder = Color(0xFFDCD0FF);
  static const ink = Color(0xFFF6F2FF);
  static const red = Color(0xFFFF5C8A);
  static const redDark = Color(0xFF9A1F55);
  static const gold = Color(0xFFFFD84D);
  static const orange = Color(0xFFFF9A2E);
  static const green = Color(0xFF4BE08A);
  static const blue = Color(0xFF3FC1FF);
  static const purple = Color(0xFFB07BFF);
  static const pink = Color(0xFFFF6FD0);

  /// Candy spectrum used for underlines and confetti.
  static const prism = [nebulaCyan, Color(0xFF8B7BFF), nebulaMagenta, gold];
}

Color toonDarken(Color c, [double amt = .2]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness - amt).clamp(0.0, 1.0)).toColor();
}

Color toonLighten(Color c, [double amt = .2]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + amt).clamp(0.0, 1.0)).toColor();
}

/// Click sound + light haptic for every button.
void toonFeedback(BuildContext context) {
  try {
    context.read<AudioService>().play(Sfx.tap);
  } catch (_) {}
  HapticsUtils.lightImpact();
}

/// "Pop" page transition: the new page bounces in with a little overshoot,
/// the page underneath shrinks back.
Route<T> toonRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      final under = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return ScaleTransition(
        scale: Tween<double>(begin: 1, end: .94).animate(under),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: const Interval(0, .5, curve: Curves.easeOut)),
          child: ScaleTransition(
            scale: Tween<double>(begin: .86, end: 1).animate(enter),
            child: child,
          ),
        ),
      );
    },
  );
}

// ───────────────────────────── Text ─────────────────────────────

/// Sticker lettering: bright fill, thick outline and a 3D drop underneath.
/// `stroke` picks the outline colour (auto-darkened if too light);
/// pass [outlineColor] to force an exact one.
class StrokeText extends StatelessWidget {
  const StrokeText(
      this.text, {
        super.key,
        this.size = 24,
        this.color = Colors.white,
        this.stroke = Toon.outline,
        this.strokeWidth = 6,
        this.align = TextAlign.center,
        this.letterSpacing = .5,
        this.maxLines,
        this.outlineColor,
      });

  final String text;
  final double size;
  final Color color;
  final Color stroke;
  final double strokeWidth;
  final TextAlign align;
  final double letterSpacing;
  final int? maxLines;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(stroke);
    final edge = outlineColor ??
        (hsl.lightness > .36
            ? hsl.withLightness(.3).withSaturation(hsl.saturation.clamp(.5, 1.0).toDouble()).toColor()
            : stroke);
    final w = math.min(strokeWidth, size * .42);
    final lip = size * .07;
    final base = TextStyle(
      fontFamily: Toon.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: letterSpacing,
      height: 1.05,
    );

    Widget outlined(Color c) => Text(
      text,
      textAlign: align,
      maxLines: maxLines,
      style: base.copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeJoin = StrokeJoin.round
          ..color = c,
      ),
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(offset: Offset(0, lip), child: outlined(toonDarken(edge, .08))),
        outlined(edge),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(color, Colors.white, .45)!, color, Color.lerp(color, edge, .18)!],
            stops: const [0, .55, 1],
          ).createShader(r),
          child: Text(text, textAlign: align, maxLines: maxLines, style: base.copyWith(color: Colors.white)),
        ),
      ],
    );
  }
}

/// Title whose letters bounce in one by one, then hop in a gentle wave.
class AnimatedToonTitle extends StatefulWidget {
  const AnimatedToonTitle(
      this.text, {
        super.key,
        this.size = 32,
        this.color = Colors.white,
        this.stroke = Toon.outline,
        this.delay = Duration.zero,
        this.wave = true,
        this.stagger = 55,
      });

  final String text;
  final double size;
  final Color color;
  final Color stroke;
  final Duration delay;
  final bool wave;
  final int stagger;

  @override
  State<AnimatedToonTitle> createState() => _AnimatedToonTitleState();
}

class _AnimatedToonTitleState extends State<AnimatedToonTitle> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _wave;

  int get _total => widget.delay.inMilliseconds + 500 + widget.stagger * widget.text.length;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: Duration(milliseconds: _total))..forward();
    _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
    if (widget.wave) _wave.repeat();
  }

  @override
  void dispose() {
    _intro.dispose();
    _wave.dispose();
    super.dispose();
  }

  Widget _letter(int i, String ch) {
    final begin = ((widget.delay.inMilliseconds + i * widget.stagger) / _total).clamp(0.0, 1.0);
    final end = (begin + 500 / _total).clamp(0.0, 1.0);
    final raw = Interval(begin, end).transform(_intro.value);
    final pop = Curves.easeOutBack.transform(raw);
    final fade = Curves.easeOut.transform((raw * 2).clamp(0.0, 1.0));
    // Jelly hop: a travelling bump that lifts and stretches each letter.
    final hop = widget.wave && _intro.isCompleted
        ? math.max(0.0, math.sin(_wave.value * 2 * math.pi - i * .6))
        : 0.0;
    return Opacity(
      opacity: fade,
      child: Transform.translate(
        offset: Offset(0, (1 - raw) * 26 - hop * widget.size * .1),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values((.7 + .3 * pop) * (1 - hop * .04), (.7 + .3 * pop) * (1 + hop * .07), 1),
          child: StrokeText(ch, size: widget.size, color: widget.color, stroke: widget.stroke, strokeWidth: widget.size * .3),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.text.split(' ');
    return AnimatedBuilder(
      animation: Listenable.merge([_intro, _wave]),
      builder: (_, _) {
        int idx = 0;
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: widget.size * .35,
          runSpacing: 2,
          children: [
            for (final word in words)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final ch in word.split('')) _letter(idx++, ch)],
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────── Animations ───────────────────────────

/// Scale/slide/fade entrance with delay (springy overshoot).
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.from = Offset.zero,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset from;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;

  @override
  void initState() {
    super.initState();
    final total = widget.delay.inMilliseconds + widget.duration.inMilliseconds;
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: total))..forward();
    _a = CurvedAnimation(
      parent: _c,
      curve: Interval(widget.delay.inMilliseconds / total, 1.0, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (_, child) {
        final v = _a.value;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(widget.from.dx * (1 - v), widget.from.dy * (1 - v)),
            child: Transform.scale(scale: .6 + .4 * v, child: child),
          ),
        );
      },
    );
  }
}

/// Gentle up/down floating loop (icons, trophies...).
class ToonBob extends StatefulWidget {
  const ToonBob({
    super.key,
    required this.child,
    this.amplitude = 3.5,
    this.phase = 0,
    this.duration = const Duration(milliseconds: 1700),
  });

  final Widget child;
  final double amplitude;
  final double phase;
  final Duration duration;

  @override
  State<ToonBob> createState() => _ToonBobState();
}

class _ToonBobState extends State<ToonBob> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: widget.duration, value: widget.phase.clamp(0.0, 1.0))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -widget.amplitude * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
    );
  }
}

/// Count-up number with sticker outline.
class ToonCounter extends StatelessWidget {
  const ToonCounter({
    super.key,
    required this.value,
    this.size = 34,
    this.color = Colors.white,
    this.stroke = Toon.outline,
    this.prefix = '',
  });

  final int value;
  final double size;
  final Color color;
  final Color stroke;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => StrokeText('$prefix$v', size: size, color: color, stroke: stroke, strokeWidth: size * .3),
    );
  }
}

// ─────────────────────────── Background ───────────────────────────

class _Bub {
  const _Bub(this.x, this.r, this.phase, this.cycles);
  final double x, r, phase;
  final int cycles;
}

final List<_Bub> _bubbles = List.generate(16, (i) {
  final r = math.Random(i * 13 + 5);
  return _Bub(r.nextDouble(), 5 + r.nextDouble() * 15, r.nextDouble(), 1 + r.nextInt(3));
});

final List<_Bub> _twinkles = List.generate(11, (i) {
  final r = math.Random(i * 29 + 3);
  return _Bub(r.nextDouble(), 5 + r.nextDouble() * 6, r.nextDouble(), 1 + r.nextInt(3));
});

/// Candy world: violet gradient, light gingham, drifting colour blobs,
/// rising soap bubbles and twinkling sparkles.
class ToonBackground extends StatefulWidget {
  const ToonBackground({super.key, required this.child});
  final Widget child;

  @override
  State<ToonBackground> createState() => _ToonBackgroundState();
}

class _ToonBackgroundState extends State<ToonBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => CustomPaint(painter: _CandyPainter(_c.value)),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _CandyPainter extends CustomPainter {
  _CandyPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Toon.skyTop, Toon.skyMid, Toon.skyBottom],
          stops: [0, .5, 1],
        ).createShader(rect),
    );

    // Soft picnic gingham.
    const cell = 46.0;
    final g = Paint()..color = Colors.white.withValues(alpha: .04);
    for (double x = 0; x < s.width; x += cell * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, cell, s.height), g);
    }
    for (double y = 0; y < s.height; y += cell * 2) {
      canvas.drawRect(Rect.fromLTWH(0, y, s.width, cell), g);
    }

    // Drifting colour blobs.
    void blob(Offset c, double r, Color col) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [col.withValues(alpha: .34), col.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    final a = t * 2 * math.pi;
    blob(Offset(s.width * (.15 + .06 * math.sin(a)), s.height * (.14 + .03 * math.cos(a))), s.width * .75, Toon.nebulaMagenta);
    blob(Offset(s.width * (.9 + .05 * math.cos(a)), s.height * (.52 + .04 * math.sin(a))), s.width * .8, Toon.nebulaCyan);
    blob(Offset(s.width * (.3 + .05 * math.sin(a + 2)), s.height * (.95 + .02 * math.cos(a))), s.width * .7, Toon.pink);

    // Rising soap bubbles.
    for (final b in _bubbles) {
      final p = (t * b.cycles + b.phase) % 1.0;
      final y = s.height * (1.1 - 1.2 * p);
      final x = s.width * b.x + math.sin(p * 4 * math.pi) * 10;
      final c = Offset(x, y);
      canvas.drawCircle(c, b.r, Paint()..color = Colors.white.withValues(alpha: .08));
      canvas.drawCircle(
        c,
        b.r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = Colors.white.withValues(alpha: .32),
      );
      canvas.drawCircle(c.translate(-b.r * .35, -b.r * .35), b.r * .18, Paint()..color = Colors.white.withValues(alpha: .6));
    }

    // Twinkles.
    for (final k in _twinkles) {
      final sc = math.sin((t * k.cycles + k.phase) * 2 * math.pi) * .5 + .5;
      final c = Offset(s.width * k.x, s.height * ((k.phase * 7.3) % 1.0));
      toonSparkle(canvas, c, k.r * (.3 + .7 * sc), Colors.white.withValues(alpha: .25 + .6 * sc));
    }
  }

  @override
  bool shouldRepaint(_CandyPainter old) => old.t != t;
}

/// Slowly rotating halo of light rays.
class SunBurst extends StatefulWidget {
  const SunBurst({super.key, required this.size, this.color = const Color(0xFFFFE9A8), this.rays = 14});
  final double size;
  final Color color;
  final int rays;

  @override
  State<SunBurst> createState() => _SunBurstState();
}

class _SunBurstState extends State<SunBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _c,
      child: CustomPaint(size: Size.square(widget.size), painter: _RaysPainter(widget.color, widget.rays)),
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.color, this.rays);
  final Color color;
  final int rays;

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    final step = 2 * math.pi / rays;
    final paint = Paint()
      ..shader = RadialGradient(colors: [color.withValues(alpha: .5), color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: c, radius: r));
    for (int i = 0; i < rays; i++) {
      final a = i * step;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + r * math.cos(a - step * .22), c.dy + r * math.sin(a - step * .22))
        ..lineTo(c.dx + r * math.cos(a + step * .22), c.dy + r * math.sin(a + step * .22))
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color || old.rays != rays;
}

// ─────────────────────────── Components ───────────────────────────

/// 4-point sparkle used as a recurring brand motif.
void toonSparkle(Canvas canvas, Offset c, double big, Color color) {
  final small = big * .26;
  final star = Path()
    ..moveTo(c.dx, c.dy - big)
    ..lineTo(c.dx + small, c.dy - small)
    ..lineTo(c.dx + big, c.dy)
    ..lineTo(c.dx + small, c.dy + small)
    ..lineTo(c.dx, c.dy + big)
    ..lineTo(c.dx - small, c.dy + small)
    ..lineTo(c.dx - big, c.dy)
    ..lineTo(c.dx - small, c.dy - small)
    ..close();
  canvas.drawPath(star, Paint()..color = color);
}

class _PanelGloss extends CustomPainter {
  _PanelGloss(this.radius, this.rim);
  final double radius;
  final Color rim;

  @override
  void paint(Canvas canvas, Size s) {
    final rr = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);
    final top = Rect.fromLTWH(0, 0, s.width, s.height * .42);
    canvas.drawRect(
      top,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: .16), Colors.white.withValues(alpha: 0)],
        ).createShader(top),
    );
    canvas.restore();
    canvas.drawRRect(
      rr.deflate(3.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = rim,
    );
  }

  @override
  bool shouldRepaint(_PanelGloss old) => old.radius != radius || old.rim != rim;
}

/// Jelly card: grape gradient, thick outline, hard sticker lip underneath,
/// glossy top and a light inner rim. `dark: true` is the deeper variant for
/// the board and dock.
class ToonPanel extends StatelessWidget {
  const ToonPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
    this.dark = false,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool dark;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final rim = borderColor ?? Colors.white.withValues(alpha: .3);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF3A2399), Color(0xFF281672)]
              : const [Color(0xFF7A59F7), Color(0xFF4D31CC)],
        ),
        border: Border.all(color: Toon.outline, width: 3),
        boxShadow: [
          const BoxShadow(color: Toon.outline, offset: Offset(0, 6)),
          BoxShadow(color: Colors.black.withValues(alpha: .28), offset: const Offset(0, 12), blurRadius: 18),
        ],
      ),
      child: CustomPaint(
        painter: _PanelGloss(radius - 3, rim),
        child: Padding(padding: padding + const EdgeInsets.all(3), child: child),
      ),
    );
  }
}

/// Pink banner pill (BEST SCORE / PAUSED / ...) with little stars on the ends.
class ToonRibbon extends StatelessWidget {
  const ToonRibbon({super.key, required this.text, this.width = 260, this.size = 26});
  final String text;
  final double width;
  final double size;

  Widget _star(double s) => Icon(
    Icons.star_rounded,
    color: Toon.gold,
    size: s,
    shadows: const [Shadow(color: Toon.outline, offset: Offset(0, 2))],
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFF9BE4), Color(0xFFFF4FB5)],
              ),
              border: Border.all(color: Toon.outline, width: 3),
              boxShadow: [
                const BoxShadow(color: Color(0xFFB11C7C), offset: Offset(0, 6)),
                BoxShadow(color: Toon.nebulaMagenta.withValues(alpha: .45), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: FittedBox(child: StrokeText(text, size: size, stroke: const Color(0xFF8E1566), strokeWidth: 8)),
          ),
          Positioned(left: -8, top: -10, child: Transform.rotate(angle: -.3, child: _star(26))),
          Positioned(right: -6, top: -4, child: Transform.rotate(angle: .3, child: _star(20))),
        ],
      ),
    );
  }
}

/// Round jelly badge holding an icon, an asset image or any child.
class ToonMedallion extends StatelessWidget {
  const ToonMedallion({
    super.key,
    required this.color,
    this.icon,
    this.asset,
    this.child,
    this.size = 56,
  });

  final Color color;
  final IconData? icon;
  final String? asset;
  final Widget? child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hi = Color.lerp(color, Colors.white, .5)!;
    final edge = toonDarken(color, .24);

    Widget iconW() => Icon(
      icon ?? Icons.auto_awesome_rounded,
      color: Colors.white,
      size: size * .5,
      shadows: [Shadow(color: edge, offset: Offset(0, size * .04))],
    );

    final content = child ??
        (asset != null
            ? Image.asset(asset!,
            width: size * .62, height: size * .62, fit: BoxFit.contain, errorBuilder: (_, _, _) => iconW())
            : iconW());

    return SizedBox(
      width: size,
      height: size,
      child: Container(
        padding: EdgeInsets.all(size * .06),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [hi, color, edge]),
          border: Border.all(color: Toon.outline, width: math.max(2.0, size * .05)),
          boxShadow: [
            BoxShadow(color: edge, offset: Offset(0, size * .07)),
            BoxShadow(color: color.withValues(alpha: .45), blurRadius: size * .3, offset: Offset(0, size * .1)),
          ],
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-.3, -.4),
              radius: 1.0,
              colors: [Color.lerp(color, Colors.white, .12)!, toonDarken(color, .1)],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: size * .14,
                top: size * .1,
                child: Container(
                  width: size * .26,
                  height: size * .12,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(size),
                  ),
                ),
              ),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

/// Small glossy capsule tag ("FREE", "NEW", "x2"...).
class ToonPill extends StatelessWidget {
  const ToonPill(this.text, {super.key, this.color = Toon.green, this.size = 13});
  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final edge = toonDarken(color, .28);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * .95, vertical: size * .2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 2),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [toonLighten(color, .1), toonDarken(color, .06)],
        ),
        border: Border.all(color: Toon.outline, width: 2),
        boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 3))],
      ),
      child: StrokeText(text, size: size, stroke: edge, strokeWidth: size * .4),
    );
  }
}

/// Jelly pill button: thick outline, glossy bar, hard lip that squashes when
/// pressed, and a light sweep that glides across every few seconds.
class ToonButton extends StatefulWidget {
  const ToonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.colors = const [Color(0xFF7CF0A0), Toon.green],
    this.height = 58,
    this.fontSize = 20,
    this.pulse = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final List<Color> colors;
  final double height;
  final double fontSize;
  final bool pulse;

  @override
  State<ToonButton> createState() => _ToonButtonState();
}

class _ToonButtonState extends State<ToonButton> with TickerProviderStateMixin {
  late final AnimationController _p =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final AnimationController _shine =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..repeat();
  bool _down = false;

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _p.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(ToonButton old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_p.isAnimating) {
      _p.repeat(reverse: true);
    } else if (!widget.pulse && _p.isAnimating) {
      _p.stop();
      _p.value = 0;
    }
  }

  @override
  void dispose() {
    _p.dispose();
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge = toonDarken(widget.colors.last, .2);
    final r = widget.height / 2;
    final faceR = BorderRadius.circular(r - 3);
    return AnimatedBuilder(
      animation: _p,
      builder: (_, child) => Transform.scale(
        scale: 1 + .04 * Curves.easeInOut.transform(_p.value),
        child: child,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) {
          setState(() => _down = false);
          toonFeedback(context);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedScale(
          scale: _down ? .97 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(r),
              border: Border.all(color: Toon.outline, width: 3),
              boxShadow: [
                BoxShadow(color: widget.colors.last.withValues(alpha: .5), offset: const Offset(0, 8), blurRadius: 18),
              ],
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              margin: EdgeInsets.only(bottom: _down ? 2 : 6),
              decoration: BoxDecoration(
                borderRadius: faceR,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: widget.colors,
                ),
              ),
              child: ClipRRect(
                borderRadius: faceR,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gloss bar.
                    Positioned(
                      left: r * .7,
                      right: r * .7,
                      top: 4,
                      height: widget.height * .2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .4),
                          borderRadius: BorderRadius.circular(widget.height),
                        ),
                      ),
                    ),
                    // Light sweep.
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (_, c) => AnimatedBuilder(
                          animation: _shine,
                          builder: (_, _) {
                            final t = (_shine.value / .35).clamp(0.0, 1.0).toDouble();
                            final x = (-.3 + 1.5 * t) * c.maxWidth;
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Transform.translate(
                                offset: Offset(x, 0),
                                child: Transform(
                                  transform: Matrix4.skewX(-.5),
                                  child: Container(
                                    width: c.maxWidth * .14,
                                    height: c.maxHeight,
                                    color: Colors.white.withValues(alpha: t > 0 && t < 1 ? .28 : 0),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(widget.icon,
                                  color: Colors.white,
                                  size: widget.fontSize + 6,
                                  shadows: [Shadow(color: edge, offset: const Offset(0, 2))]),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: StrokeText(widget.label, size: widget.fontSize, stroke: edge, strokeWidth: widget.fontSize * .3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round jelly icon button with outline, gloss and a lip.
class ToonIconButton extends StatefulWidget {
  const ToonIconButton({super.key, required this.icon, required this.onTap, this.color = Toon.blue});
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  State<ToonIconButton> createState() => _ToonIconButtonState();
}

class _ToonIconButtonState extends State<ToonIconButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final hi = Color.lerp(widget.color, Colors.white, .45)!;
    final edge = toonDarken(widget.color, .24);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) {
        setState(() => _down = false);
        toonFeedback(context);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? .9 : 1,
        duration: const Duration(milliseconds: 110),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [hi, widget.color]),
            border: Border.all(color: Toon.outline, width: 2.5),
            boxShadow: [
              BoxShadow(color: edge, offset: const Offset(0, 4)),
              BoxShadow(color: widget.color.withValues(alpha: .45), blurRadius: 12, offset: const Offset(0, 6)),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 4,
                left: 9,
                child: Container(
                  width: 14,
                  height: 6,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .55), borderRadius: BorderRadius.circular(6)),
                ),
              ),
              Icon(widget.icon, color: Colors.white, size: 22, shadows: [Shadow(color: edge, offset: const Offset(0, 2))]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen header: back button + bouncy title + candy underline.
class ToonHeader extends StatelessWidget {
  const ToonHeader({super.key, required this.title, this.onBack, this.trailing});
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ToonIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: onBack ?? () => Navigator.pop(context),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedToonTitle(title, size: 28),
              const SizedBox(height: 6),
              Container(
                width: 72,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(colors: Toon.prism),
                  border: Border.all(color: Toon.outline, width: 1.5),
                ),
              ),
            ],
          ),
        ),
        trailing ?? const SizedBox(width: 46),
      ],
    );
  }
}

/// Jelly toggle: pill track with outline + lip and a round white thumb.
class ToonSwitch extends StatelessWidget {
  const ToonSwitch({super.key, required this.value, required this.onChanged, this.color = Toon.green});
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        toonFeedback(context);
        onChanged(!value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        width: 66,
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: value
                ? [toonLighten(color, .08), toonDarken(color, .05)]
                : const [Color(0xFF5A48C0), Color(0xFF3E2F9A)],
          ),
          border: Border.all(color: Toon.outline, width: 2.5),
          boxShadow: [
            BoxShadow(color: value ? toonDarken(color, .3) : const Color(0xFF241060), offset: const Offset(0, 3)),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color(0xFFD9CCFF)],
              ),
              border: Border.all(color: Toon.outline, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chunky pill progress bar with a gloss strip.
class ToonProgressBar extends StatelessWidget {
  const ToonProgressBar({super.key, required this.value, this.height = 16, this.colors = Toon.prism});
  final double value;
  final double height;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0).toDouble();
    return Container(
      height: height,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFF241060).withValues(alpha: .55),
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: Toon.outline, width: 2.5),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: v < .04 ? .04 : v,
        heightFactor: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height),
            gradient: LinearGradient(colors: colors),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: EdgeInsets.fromLTRB(height * .3, 1.5, height * .3, 0),
              height: math.max(2.0, height * .2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .45),
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small stat tile (icon, value, label) used in headers and cards.
class ToonStatChip extends StatelessWidget {
  const ToonStatChip({super.key, required this.icon, required this.value, required this.label, required this.color});
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Toon.outline.withValues(alpha: .38),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: toonDarken(color, .3), offset: const Offset(0, 3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          StrokeText(value, size: 14, stroke: Toon.outline, strokeWidth: 4),
          Text(label,
              style: TextStyle(
                  color: Toon.ink.withValues(alpha: .75), fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ],
      ),
    );
  }
}