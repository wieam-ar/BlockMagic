import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';

/// Palette (Puzzle-Masters style: bright blue sky, cream panels, red ribbon)
class Toon {
  static const skyTop = Color(0xFF47B8FF);
  static const skyMid = Color(0xFF2B7BEA);
  static const skyBottom = Color(0xFF1A44B8);
  static const outline = Color(0xFF14297A);
  static const cream = Color(0xFFFFF4DC);
  static const creamDeep = Color(0xFFFFE2A8);
  static const creamBorder = Color(0xFFF2A33A);
  static const ink = Color(0xFF5A3A12);
  static const red = Color(0xFFE63B3B);
  static const redDark = Color(0xFF9E1B24);
  static const gold = Color(0xFFFFC928);
  static const orange = Color(0xFFFF8A1F);
  static const green = Color(0xFF3FD170);
  static const blue = Color(0xFF2E94FF);
  static const purple = Color(0xFF9B4DFF);
  static const pink = Color(0xFFFF4F9A);
}

Color toonDarken(Color c, [double amt = .2]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness - amt).clamp(0.0, 1.0)).toColor();
}

/// Click sound + light haptic for every Toon button.
void toonFeedback(BuildContext context) {
  try {
    context.read<AudioService>().play(Sfx.tap);
  } catch (_) {}
  HapticsUtils.lightImpact();
}

/// Page transition: incoming page pops in (fade + scale + slide),
/// the page underneath shrinks slightly and dims for depth.
Route<T> toonRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 340),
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
          opacity: CurvedAnimation(parent: animation, curve: const Interval(0, .55, curve: Curves.easeOut)),
          child: ScaleTransition(
            scale: Tween<double>(begin: .9, end: 1).animate(enter),
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .07), end: Offset.zero).animate(enter),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

/// Text with thick cartoon outline.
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
            shadows: const [Shadow(color: Colors.black38, offset: Offset(0, 4))],
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = stroke,
          ),
        ),
        Text(text, textAlign: align, maxLines: maxLines, style: base.copyWith(color: color)),
      ],
    );
  }
}

/// Title whose letters pop in one by one (elastic) then gently wave.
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
    final w = widget.wave && _intro.isCompleted
        ? math.sin(_wave.value * 2 * math.pi - i * .6) * 3
        : 0.0;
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

/// Animated tiled blue background with soft drift.
class ToonBackground extends StatefulWidget {
  const ToonBackground({super.key, required this.child});
  final Widget child;

  @override
  State<ToonBackground> createState() => _ToonBackgroundState();
}

class _ToonBackgroundState extends State<ToonBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();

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
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Toon.skyTop, Toon.skyMid, Toon.skyBottom],
            ),
          ),
        ),
        RepaintBoundary(child: CustomPaint(painter: _TilePainter(_c))),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.1,
              colors: [Colors.transparent, Toon.outline.withValues(alpha: .45)],
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.a) : super(repaint: a);
  final Animation<double> a;

  @override
  void paint(Canvas canvas, Size size) {
    const t = 46.0;
    final offset = a.value * t * 2;
    final light = Paint()..color = Colors.white.withValues(alpha: .08);
    final dark = Paint()..color = Toon.outline.withValues(alpha: .10);
    final rows = (size.height / t).ceil() + 3;
    final cols = (size.width / t).ceil() + 3;
    for (int r = -2; r < rows; r++) {
      for (int c = -2; c < cols; c++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(c * t + offset, r * t + offset, t - 4, t - 4),
          const Radius.circular(8),
        );
        canvas.drawRRect(rect, (r + c).isEven ? light : dark);
      }
    }
  }

  @override
  bool shouldRepaint(_TilePainter old) => true;
}

/// Rotating light rays (like the LEVEL UP screen).
class SunBurst extends StatefulWidget {
  const SunBurst({super.key, required this.size, this.color = Toon.gold, this.rays = 14});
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
    canvas.rotate(a.value * 2 * math.pi);
    final paint = Paint()
      ..shader = RadialGradient(colors: [color.withValues(alpha: .65), color.withValues(alpha: 0)])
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
  }

  @override
  bool shouldRepaint(_RaysPainter old) => true;
}

/// Cream (or dark-blue) panel with thick border.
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
    final outer = borderColor ?? (dark ? Toon.outline : Toon.creamBorder);
    return Container(
      padding: const EdgeInsets.all(4.5),
      decoration: BoxDecoration(
        color: outer,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .3), offset: const Offset(0, 8), blurRadius: 14)],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 4),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xFF3A78F0), Color(0xFF2149B8)]
                : const [Toon.cream, Toon.creamDeep],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Red ribbon banner (LEVEL UP / YOU WIN style).
class ToonRibbon extends StatelessWidget {
  const ToonRibbon({super.key, required this.text, this.width = 260, this.size = 26});
  final String text;
  final double width;
  final double size;

  Widget _tail() => Container(
    decoration: BoxDecoration(
      color: Toon.redDark,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Toon.redDark.withValues(alpha: .6), width: 2),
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
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFF5A4D), Toon.red],
                ),
                border: Border.all(color: Toon.redDark, width: 3),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .3), offset: const Offset(0, 5), blurRadius: 6)],
              ),
              child: FittedBox(
                child: StrokeText(text, size: size, stroke: Toon.redDark, strokeWidth: 5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chunky 3D button.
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
              boxShadow: [BoxShadow(color: Toon.outline.withValues(alpha: .35), offset: const Offset(0, 8), blurRadius: 10)],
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
                border: Border.all(color: Colors.white.withValues(alpha: .4), width: 1.5),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: widget.fontSize + 6,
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

/// Round chunky icon button.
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
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .3), offset: const Offset(0, 5), blurRadius: 6)],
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
            child: Icon(widget.icon, color: Colors.white, size: 22,
                shadows: const [Shadow(color: Colors.black38, offset: Offset(0, 2))]),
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