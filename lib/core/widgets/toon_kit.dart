import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';

/// Cosmic fantasy palette.
///
/// The legacy names (skyTop, cream, ink, ...) are kept on purpose so every
/// existing screen keeps compiling. Their values now map to the cosmic theme:
///  - `ink`   -> primary text colour on panels (light starlight)
///  - `cream` / `creamDeep` -> panel gradient (deep violet)
///  - `creamBorder` -> panel accent border
class Toon {
  // Deep space
  static const space0 = Color(0xFF04031A);
  static const space1 = Color(0xFF0B0838);
  static const space2 = Color(0xFF1A0F5C);

  // Nebula accents
  static const nebulaViolet = Color(0xFF7B3CFF);
  static const nebulaMagenta = Color(0xFFD23CFF);
  static const nebulaCyan = Color(0xFF2FD8FF);

  // Legacy-named tokens
  static const skyTop = space2;
  static const skyMid = space1;
  static const skyBottom = space0;
  static const outline = Color(0xFF0A0630);
  static const cream = Color(0xFF3A2A9A);
  static const creamDeep = Color(0xFF1E1470);
  static const creamBorder = Color(0xFF9D86FF);
  static const ink = Color(0xFFEDE7FF);
  static const red = Color(0xFFFF4D7A);
  static const redDark = Color(0xFF8E1650);
  static const gold = Color(0xFFFFD166);
  static const orange = Color(0xFFFF9248);
  static const green = Color(0xFF3DF2B0);
  static const blue = Color(0xFF4DB8FF);
  static const purple = Color(0xFFA66BFF);
  static const pink = Color(0xFFFF5FC8);
}

Color toonDarken(Color c, [double amt = .2]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness - amt).clamp(0.0, 1.0)).toColor();
}

/// Click sound + light haptic for every button.
void toonFeedback(BuildContext context) {
  try {
    context.read<AudioService>().play(Sfx.tap);
  } catch (_) {}
  HapticsUtils.lightImpact();
}

/// "Warp" page transition: the new page zooms in out of the dark while the
/// page underneath drifts away.
Route<T> toonRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 340),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final under = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return ScaleTransition(
        scale: Tween<double>(begin: 1, end: 1.08).animate(under),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: const Interval(0, .6, curve: Curves.easeOut)),
          child: ScaleTransition(
            scale: Tween<double>(begin: .9, end: 1).animate(enter),
            child: child,
          ),
        ),
      );
    },
  );
}

// ───────────────────────────── Text ─────────────────────────────

/// Outlined text with a soft magical glow.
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
      });

  final String text;
  final double size;
  final Color color;
  final Color stroke;
  final double strokeWidth;
  final TextAlign align;
  final double letterSpacing;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: letterSpacing,
      height: 1.05,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          style: base.copyWith(
            shadows: const [Shadow(color: Colors.black54, offset: Offset(0, 3), blurRadius: 3)],
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = stroke,
          ),
        ),
        Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          style: base.copyWith(
            color: color,
            shadows: [Shadow(color: color.withValues(alpha: .55), blurRadius: size * .4)],
          ),
        ),
      ],
    );
  }
}

/// Title whose letters drop in one by one (elastic) then gently wave.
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
    final pop = Curves.elasticOut.transform(raw);
    final fade = Curves.easeOut.transform((raw * 2).clamp(0.0, 1.0));
    final w = widget.wave && _intro.isCompleted ? math.sin(_wave.value * 2 * math.pi - i * .6) * 3 : 0.0;
    return Opacity(
      opacity: fade,
      child: Transform.translate(
        offset: Offset(0, (1 - raw) * -36 + w),
        child: Transform.rotate(
          angle: (1 - raw) * (i.isEven ? .5 : -.5),
          child: Transform.scale(
            scale: .2 + .8 * pop,
            child: StrokeText(ch, size: widget.size, color: widget.color, stroke: widget.stroke, strokeWidth: widget.size * .22),
          ),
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

/// Scale/slide/fade entrance with delay.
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

/// Count-up number with outline.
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
      builder: (_, v, _) => StrokeText('$prefix$v', size: size, color: color, stroke: stroke, strokeWidth: size * .2),
    );
  }
}

// ─────────────────────────── Background ───────────────────────────

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.r,
    required this.phase,
    required this.cycles,
    required this.tint,
  });
  final double x;
  final double y;
  final double r;
  final double phase;
  final int cycles;
  final Color tint;
}

/// Living galaxy: twinkling stars, drifting nebula clouds, aurora ribbons,
/// planets and the occasional shooting star.
class ToonBackground extends StatefulWidget {
  const ToonBackground({super.key, required this.child});
  final Widget child;

  @override
  State<ToonBackground> createState() => _ToonBackgroundState();
}

class _ToonBackgroundState extends State<ToonBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  late final List<_Star> _stars = _makeStars();

  static List<_Star> _makeStars() {
    final rnd = math.Random(42);
    const tints = [Colors.white, Color(0xFFBFE9FF), Color(0xFFE2C9FF), Color(0xFFFFE9B0)];
    return List.generate(110, (_) {
      final big = rnd.nextDouble() > .93;
      return _Star(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        r: big ? 1.3 + rnd.nextDouble() * .9 : .4 + rnd.nextDouble() * .8,
        phase: rnd.nextDouble() * math.pi * 2,
        cycles: 8 + rnd.nextInt(18),
        tint: tints[rnd.nextInt(tints.length)],
      );
    });
  }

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
        RepaintBoundary(child: CustomPaint(painter: _CosmosPainter(_c, _stars))),
        widget.child,
      ],
    );
  }
}

class _CosmosPainter extends CustomPainter {
  _CosmosPainter(this.t, this.stars) : super(repaint: t);
  final Animation<double> t;
  final List<_Star> stars;

  static const double _tau = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    final p = t.value;

    // Deep space gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Toon.space2, Toon.space1, Toon.space0],
          stops: [0, .5, 1],
        ).createShader(rect),
    );

    // Nebula clouds
    _nebula(canvas, Offset(w * .12 + math.sin(p * _tau) * 18, h * .2), w * .8, Toon.nebulaViolet.withValues(alpha: .38));
    _nebula(canvas, Offset(w * .95 + math.cos(p * _tau) * 14, h * .55), w * .75, Toon.nebulaMagenta.withValues(alpha: .26));
    _nebula(canvas, Offset(w * .35, h * .95 + math.sin(p * _tau) * 12), w * .85, Toon.nebulaCyan.withValues(alpha: .22));

    // Aurora ribbons
    _aurora(canvas, size, p, h * .16, 16, const Color(0xFF3DF2B0), 0);
    _aurora(canvas, size, p, h * .62, 20, const Color(0xFF9D5CFF), 2.2);

    _stars(canvas, size, p);
    _shootingStar(canvas, size, p);
    _planets(canvas, size, p);

    // Vignette
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.1,
          colors: [Colors.transparent, Toon.space0.withValues(alpha: .6)],
        ).createShader(rect),
    );
  }

  void _nebula(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _aurora(Canvas canvas, Size size, double p, double baseY, double amp, Color color, double phase) {
    const steps = 24;
    final w = size.width;
    final thickness = size.height * .14;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final x = w * i / steps;
      final y = baseY + math.sin(i / steps * _tau * 1.3 + p * _tau + phase) * amp;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    for (int i = steps; i >= 0; i--) {
      final x = w * i / steps;
      final y = baseY + thickness + math.sin(i / steps * _tau * .9 + p * _tau + phase) * amp;
      path.lineTo(x, y);
    }
    path.close();
    final bounds = Rect.fromLTWH(0, baseY - amp, w, thickness + amp * 2);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0), color.withValues(alpha: .26), color.withValues(alpha: 0)],
        ).createShader(bounds),
    );
  }

  void _stars(Canvas canvas, Size size, double p) {
    final paint = Paint();
    for (final s in stars) {
      final tw = .5 + .5 * math.sin(p * _tau * s.cycles + s.phase);
      final c = Offset(s.x * size.width, s.y * size.height);
      paint
        ..style = PaintingStyle.fill
        ..color = s.tint.withValues(alpha: .25 + .75 * tw);
      canvas.drawCircle(c, s.r, paint);
      if (s.r > 1.3) {
        final len = s.r * 4 * tw;
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8;
        canvas.drawLine(c.translate(-len, 0), c.translate(len, 0), paint);
        canvas.drawLine(c.translate(0, -len), c.translate(0, len), paint);
      }
    }
  }

  void _shootingStar(Canvas canvas, Size size, double p) {
    const cycles = 5;
    final q = p * cycles;
    final idx = q.floor();
    final s = q - idx;
    if (s > .14) return;
    final k = s / .14;
    final rnd = math.Random(idx * 7919 + 13);
    final start = Offset(size.width * (.25 + rnd.nextDouble() * .7), size.height * (.03 + rnd.nextDouble() * .3));
    const dir = Offset(-.88, .48);
    final head = start + dir * (k * size.width * .5);
    final tail = head - dir * 80;
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 1 - k)],
        ).createShader(Rect.fromPoints(tail, head)),
    );
  }

  void _planets(Canvas canvas, Size size, double p) {
    final w = size.width, h = size.height;

    // Ringed gas giant (top right, partly off-screen)
    final gc = Offset(w * .92 + math.sin(p * _tau) * 6, h * .11);
    final gr = w * .17;
    _nebula(canvas, gc, gr * 2.3, Toon.nebulaViolet.withValues(alpha: .35));
    _ring(canvas, gc, gr, front: false);
    _sphere(
      canvas,
      gc,
      gr,
      const [Color(0xFFE7B8FF), Color(0xFF8A4DFF), Color(0xFF2B1470)],
    );
    _ring(canvas, gc, gr, front: true);

    // Small ice planet (bottom left)
    final ic = Offset(w * .07, h * .8 + math.cos(p * _tau) * 5);
    final ir = w * .09;
    _nebula(canvas, ic, ir * 2.2, Toon.nebulaCyan.withValues(alpha: .3));
    _sphere(canvas, ic, ir, const [Color(0xFFBDF7FF), Color(0xFF2FB8FF), Color(0xFF0B2E78)]);

    // Tiny moon
    final mc = Offset(w * .8, h * .92);
    _sphere(canvas, mc, w * .035, const [Color(0xFFF1E9FF), Color(0xFF9A8FCB), Color(0xFF3A2F70)]);
  }

  void _sphere(Canvas canvas, Offset c, double r, List<Color> colors) {
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.45),
          radius: 1.0,
          colors: colors,
          stops: const [0, .55, 1],
        ).createShader(rect),
    );
    // Night-side shading
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(.55, .55),
          radius: 1.1,
          colors: [Colors.transparent, Toon.space0.withValues(alpha: .55)],
          stops: const [.45, 1],
        ).createShader(rect),
    );
  }

  void _ring(Canvas canvas, Offset c, double r, {required bool front}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-.4);
    final oval = Rect.fromCenter(center: Offset.zero, width: r * 3.2, height: r * .9);
    canvas.drawArc(
      oval,
      front ? 0 : math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .16
        ..color = const Color(0xFFFFD9A0).withValues(alpha: front ? .7 : .45),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CosmosPainter old) => old.stars != stars;
}

/// Slowly rotating halo of light rays.
class SunBurst extends StatefulWidget {
  const SunBurst({super.key, required this.size, this.color = const Color(0xFF9D86FF), this.rays = 14});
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
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(painter: _RaysPainter(_c, widget.color, widget.rays)),
    );
  }
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.a, this.color, this.rays) : super(repaint: a);
  final Animation<double> a;
  final Color color;
  final int rays;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.save();
    canvas.rotate(a.value * 2 * math.pi);
    final paint = Paint()
      ..shader = RadialGradient(colors: [color.withValues(alpha: .55), color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    final step = 2 * math.pi / rays;
    for (int i = 0; i < rays; i++) {
      final s = i * step;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(r * math.cos(s), r * math.sin(s))
        ..lineTo(r * math.cos(s + step / 2), r * math.sin(s + step / 2))
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.restore();
    // Soft core glow
    canvas.drawCircle(
      Offset.zero,
      r * .55,
      Paint()
        ..shader = RadialGradient(colors: [color.withValues(alpha: .35), color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: Offset.zero, radius: r * .55)),
    );
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}

// ─────────────────────────── Components ───────────────────────────

/// Glass panel with a glowing gradient rim.
/// `dark: true` gives the deeper variant used for the board and dock.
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
    final rim = borderColor != null
        ? [borderColor!, borderColor!]
        : dark
        ? const [Color(0xFF5B4BD6), Toon.nebulaCyan]
        : const [Color(0xFFB08CFF), Color(0xFF4FE0FF)];
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: rim),
        boxShadow: [
          BoxShadow(color: rim.last.withValues(alpha: .3), blurRadius: 22),
          BoxShadow(color: Colors.black.withValues(alpha: .35), offset: const Offset(0, 8), blurRadius: 14),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 2.5),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xEB0A0732), Color(0xF5140C55)]
                : const [Color(0xF03A2A9A), Color(0xF21E1470)],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Magical banner (BEST SCORE / PAUSED / ...).
class ToonRibbon extends StatelessWidget {
  const ToonRibbon({super.key, required this.text, this.width = 260, this.size = 26});
  final String text;
  final double width;
  final double size;

  static const _edge = Color(0xFF3A0F8F);

  Widget _tail() => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF4A1AA8),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: _edge, width: 2),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: -16, top: 14, bottom: -8, width: 54, child: _tail()),
          Positioned(right: -16, top: 14, bottom: -8, width: 54, child: _tail()),
          Positioned.fill(
            left: 14,
            right: 14,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFF6BD6), Color(0xFF8A2BFF)],
                ),
                border: Border.all(color: _edge, width: 3),
                boxShadow: [
                  BoxShadow(color: Toon.nebulaMagenta.withValues(alpha: .55), blurRadius: 18),
                  BoxShadow(color: Colors.black.withValues(alpha: .3), offset: const Offset(0, 5), blurRadius: 6),
                ],
              ),
              child: FittedBox(
                child: StrokeText(text, size: size, stroke: _edge, strokeWidth: 5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chunky glowing button.
class ToonButton extends StatefulWidget {
  const ToonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.colors = const [Color(0xFF6BE58C), Toon.green],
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

class _ToonButtonState extends State<ToonButton> with SingleTickerProviderStateMixin {
  late final AnimationController _p =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool _down = false;

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _p.repeat(reverse: true);
  }

  @override
  void dispose() {
    _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge = toonDarken(widget.colors.last, .18);
    return AnimatedBuilder(
      animation: _p,
      builder: (_, child) => Transform.scale(
        scale: 1 + .03 * Curves.easeInOut.transform(_p.value),
        child: child,
      ),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) {
          setState(() => _down = false);
          toonFeedback(context);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedScale(
          scale: _down ? .96 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: widget.colors.last.withValues(alpha: .55), offset: const Offset(0, 6), blurRadius: 18),
              ],
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              margin: EdgeInsets.only(bottom: _down ? 2 : 6),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: widget.colors,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: .45), width: 1.5),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon,
                          color: Colors.white,
                          size: widget.fontSize + 6,
                          shadows: const [Shadow(color: Colors.black38, offset: Offset(0, 2))]),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: StrokeText(widget.label, size: widget.fontSize, stroke: edge, strokeWidth: 5),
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

/// Round glowing icon button.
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
    final edge = toonDarken(widget.color, .2);
    return GestureDetector(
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
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: edge,
            boxShadow: [BoxShadow(color: widget.color.withValues(alpha: .5), offset: const Offset(0, 4), blurRadius: 14)],
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(widget.color, Colors.white, .3)!, widget.color],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: .6), width: 2),
            ),
            child: Icon(widget.icon,
                color: Colors.white, size: 22, shadows: const [Shadow(color: Colors.black38, offset: Offset(0, 2))]),
          ),
        ),
      ),
    );
  }
}

/// Screen header: back button + animated title.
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
        Expanded(child: Center(child: AnimatedToonTitle(title, size: 28))),
        trailing ?? const SizedBox(width: 46),
      ],
    );
  }
}