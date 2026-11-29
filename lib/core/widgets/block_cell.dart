import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Cosmic gem palette. Any colour handed to [BlockCell] is snapped to the
/// closest hue here, so every piece looks like part of the same crystal family.
class CosmicColors {
  static const nova = Color(0xFFFF4D6D);
  static const solar = Color(0xFFFFB347);
  static const aurora = Color(0xFF39F2A5);
  static const ion = Color(0xFF33D6FF);
  static const comet = Color(0xFF5B7CFF);
  static const amethyst = Color(0xFFB36BFF);
  static const stardust = Color(0xFFFF5FC8);

  static const all = [nova, solar, aurora, ion, comet, amethyst, stardust];

  static Color snap(Color c) {
    final hsl = HSLColor.fromColor(c);
    if (hsl.saturation < .15) return ion;
    Color best = all.first;
    double bestD = 999;
    for (final p in all) {
      final ph = HSLColor.fromColor(p).hue;
      var d = (hsl.hue - ph).abs();
      if (d > 180) d = 360 - d;
      if (d < bestD) {
        bestD = d;
        best = p;
      }
    }
    return best;
  }
}

class BlockCell extends StatelessWidget {
  final Color? color;
  final bool isEmpty;
  final bool isGhost;
  final double size;
  final double radius;

  /// Kept for backwards compatibility (the gems are fully vector).
  final bool showSprite;

  /// Bright highlight used to preview which lines will be cleared.
  final bool glow;

  const BlockCell({
    super.key,
    required this.color,
    this.isEmpty = false,
    this.isGhost = false,
    this.size = 24,
    this.radius = 6,
    this.showSprite = true,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isEmpty) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF1B1360).withValues(alpha: .55),
          borderRadius: BorderRadius.circular(radius + 2),
          border: Border.all(color: const Color(0xFF9D86FF).withValues(alpha: .16), width: 1),
        ),
        child: Container(
          width: size * .08,
          height: size * .08,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), shape: BoxShape.circle),
        ),
      );
    }

    final base = CosmicColors.snap(color ?? Toon.blue);
    final r = size * .28;

    Widget body = SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _GemPainter(base, r))),
          if (glow)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .42),
                  borderRadius: BorderRadius.circular(r),
                  border: Border.all(color: Colors.white.withValues(alpha: .95), width: 1.4),
                ),
              ),
            ),
        ],
      ),
    );

    final show = !(isGhost && !glow);
    body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        boxShadow: show
            ? [
          BoxShadow(
            color: (glow ? Colors.white : base).withValues(alpha: glow ? .8 : .55),
            blurRadius: glow ? 12 : 8,
            offset: glow ? Offset.zero : const Offset(0, 2),
          ),
        ]
            : null,
      ),
      child: body,
    );

    if (!isGhost) return body;
    return Opacity(opacity: glow ? .75 : .4, child: body);
  }
}

/// Faceted crystal: gradient body, inset facet, glint and a 4-point sparkle.
class _GemPainter extends CustomPainter {
  _GemPainter(this.base, this.radius);
  final Color base;
  final double radius;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final rect = Offset.zero & s;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);

    // Body
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(base, Colors.white, .4)!, base, toonDarken(base, .24)],
          stops: const [0, .5, 1],
        ).createShader(rect),
    );

    // Inset facet (gives the crystal depth)
    final inset = w * .2;
    final inner = RRect.fromRectAndRadius(rect.deflate(inset), Radius.circular(radius * .55));
    canvas.drawRRect(
      inner,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [toonDarken(base, .12).withValues(alpha: .9), Color.lerp(base, Colors.white, .28)!.withValues(alpha: .9)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: .25),
    );

    // Top-left glint facet
    final glint = Path()
      ..moveTo(w * .08, h * .3)
      ..lineTo(w * .3, h * .08)
      ..lineTo(w * .58, h * .08)
      ..lineTo(w * .16, h * .46)
      ..close();
    canvas.drawPath(glint, Paint()..color = Colors.white.withValues(alpha: .34));

    canvas.restore();

    // Rim
    canvas.drawRRect(
      rr.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: .5),
    );

    // Sparkle
    if (w >= 14) {
      final c = Offset(w * .72, h * .28);
      final big = w * .12, small = big * .28;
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
      canvas.drawPath(star, Paint()..color = Colors.white.withValues(alpha: .92));
    }
  }

  @override
  bool shouldRepaint(_GemPainter old) => old.base != base || old.radius != radius;
}