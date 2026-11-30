import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Candy jelly palette. Any colour handed to [BlockCell] is snapped to the
/// closest hue here, so every piece looks like part of the same sweet family.
/// (Names kept from the old "cosmic" palette so call sites keep compiling.)
class CosmicColors {
  static const nova = Color(0xFFFF5C8A); // strawberry
  static const solar = Color(0xFFFF9A2E); // tangerine
  static const aurora = Color(0xFF3FD97A); // mint
  static const ion = Color(0xFF2FC4FF); // sky
  static const comet = Color(0xFF6C7BFF); // blueberry
  static const amethyst = Color(0xFFB25CFF); // grape
  static const stardust = Color(0xFFFF5FC8); // bubblegum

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

  /// Kept for backwards compatibility (the jellies are fully vector).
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
      // Soft pressed-in dimple in the board.
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF2A1A80).withValues(alpha: .42),
          borderRadius: BorderRadius.circular(size * .26),
          border: Border.all(color: Colors.white.withValues(alpha: .1), width: 1),
          boxShadow: [
            BoxShadow(color: Colors.white.withValues(alpha: .07), offset: const Offset(0, 1.5)),
          ],
        ),
      );
    }

    final base = CosmicColors.snap(color ?? Toon.blue);
    final r = size * .26;
    final lip = size * .1;

    Widget body = SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _JellyPainter(base, r))),
          if (glow)
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              bottom: lip,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(r),
                  border: Border.all(color: Colors.white.withValues(alpha: .95), width: 1.6),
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
            color: (glow ? Colors.white : base).withValues(alpha: glow ? .8 : .35),
            blurRadius: glow ? 12 : 6,
            offset: glow ? Offset.zero : const Offset(0, 3),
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

/// Squishy jelly cube: darker 3D underside, soft gradient face, polka spots,
/// glossy highlight and a tiny shine dot.
class _JellyPainter extends CustomPainter {
  _JellyPainter(this.base, this.radius);
  final Color base;
  final double radius;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final lip = h * .1;
    final faceRect = Rect.fromLTWH(0, 0, w, h - lip);
    final whole = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(radius));
    final face = RRect.fromRectAndRadius(faceRect, Radius.circular(radius));

    // Underside (gives the block its chunky 3D thickness).
    canvas.drawRRect(whole, Paint()..color = toonDarken(base, .24));

    // Face.
    canvas.drawRRect(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(base, Colors.white, .26)!, base, toonDarken(base, .06)],
          stops: const [0, .45, 1],
        ).createShader(faceRect),
    );

    canvas.save();
    canvas.clipRRect(face);

    // Polka spots.
    final spot = Paint()..color = toonDarken(base, .16).withValues(alpha: .32);
    final fh = faceRect.height;
    canvas.drawCircle(Offset(w * .74, fh * .8), w * .3, spot);
    canvas.drawCircle(Offset(w * .2, fh * .78), w * .09, spot);
    canvas.drawCircle(Offset(w * .84, fh * .18), w * .07, spot);

    // Soft gloss highlight, top-left.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .13, h * .09, w * .48, h * .13),
        Radius.circular(h),
      ),
      Paint()..color = Colors.white.withValues(alpha: .5),
    );
    if (w >= 14) {
      canvas.drawCircle(Offset(w * .72, h * .15), w * .04, Paint()..color = Colors.white.withValues(alpha: .65));
    }
    canvas.restore();

    // Crisp edge so neighbouring blocks stay readable.
    canvas.drawRRect(
      face.deflate(.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = toonDarken(base, .3).withValues(alpha: .55),
    );
  }

  @override
  bool shouldRepaint(_JellyPainter old) => old.base != base || old.radius != radius;
}