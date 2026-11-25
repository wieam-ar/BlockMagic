import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Candy palette. Any colour handed to [BlockCell] is snapped to the closest
/// hue here, so every piece looks like part of the same sweet jelly family.
class CandyColors {
  static const tomato = Color(0xFFFF5A5F);
  static const mango = Color(0xFFFFB020);
  static const lime = Color(0xFF8BE23C);
  static const mint = Color(0xFF2EE6B8);
  static const sky = Color(0xFF3DA9FF);
  static const grape = Color(0xFFA66BFF);
  static const bubblegum = Color(0xFFFF63B0);

  static const all = [tomato, mango, lime, mint, sky, grape, bubblegum];

  static Color snap(Color c) {
    final hsl = HSLColor.fromColor(c);
    if (hsl.saturation < .15) return sky;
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

  /// Kept for backwards compatibility (the jelly look is fully vector now).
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
        decoration: BoxDecoration(
          color: const Color(0xFF16328C).withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(radius + 2),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
        ),
      );
    }

    final base = CandyColors.snap(color ?? Toon.blue);
    final dark = toonDarken(base, .2);
    final light = Color.lerp(base, Colors.white, .45)!;
    final r = size * .34;
    final lip = size * .09; // 3D thickness at the bottom

    Widget body = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // chunky bottom edge
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: dark, borderRadius: BorderRadius.circular(r)),
            ),
          ),
          // jelly body
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: lip,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(r),
                gradient: RadialGradient(
                  center: const Alignment(-.45, -.55),
                  radius: 1.15,
                  colors: [light, base, toonDarken(base, .08)],
                  stops: const [0, .55, 1],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: .55), width: size * .04 + .4),
              ),
            ),
          ),
          if (!isGhost) ...[
            // gloss
            Positioned(
              left: size * .15,
              top: size * .09,
              child: Container(
                width: size * .34,
                height: size * .15,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .6),
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
            Positioned(
              left: size * .54,
              top: size * .11,
              child: Container(
                width: size * .1,
                height: size * .1,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .55), shape: BoxShape.circle),
              ),
            ),
            // little face
            if (size >= 16)
              Positioned.fill(
                bottom: lip,
                child: CustomPaint(painter: _FacePainter(dark)),
              ),
          ],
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
            color: (glow ? Colors.white : base).withValues(alpha: glow ? .8 : .5),
            blurRadius: glow ? 12 : 7,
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

class _FacePainter extends CustomPainter {
  _FacePainter(this.tone);
  final Color tone;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final ink = Paint()..color = const Color(0xFF2B1B4A);
    final spark = Paint()..color = Colors.white;
    final blush = Paint()..color = const Color(0xFFFF8FB8).withValues(alpha: .45);

    // blush
    canvas.drawOval(Rect.fromCenter(center: Offset(w * .2, h * .64), width: w * .14, height: h * .08), blush);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * .8, h * .64), width: w * .14, height: h * .08), blush);

    // eyes
    for (final x in [.33, .67]) {
      final c = Offset(w * x, h * .5);
      canvas.drawOval(Rect.fromCenter(center: c, width: w * .15, height: h * .2), ink);
      canvas.drawCircle(c.translate(-w * .02, -h * .045), w * .03, spark);
    }

    // smile
    final smile = Path()
      ..moveTo(w * .41, h * .67)
      ..quadraticBezierTo(w * .5, h * .79, w * .59, h * .67);
    canvas.drawPath(
      smile,
      Paint()
        ..color = ink.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = (w * .05).clamp(1.0, 3.0),
    );
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.tone != tone;
}