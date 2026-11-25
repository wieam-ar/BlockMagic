import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

class BlockCell extends StatelessWidget {
  final Color? color;
  final bool isEmpty;
  final bool isGhost;
  final double size;
  final double radius;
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
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
        ),
      );
    }

    final base = color ?? Toon.blue;
    final ghostOpacity = isGhost ? (glow ? 0.7 : 0.35) : 1.0;
    return Opacity(
      opacity: ghostOpacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: isGhost && !glow
              ? null
              : [
            BoxShadow(
              color: (glow ? Colors.white : base).withValues(alpha: glow ? 0.75 : 0.55),
              blurRadius: glow ? 10 : 6,
              offset: glow ? Offset.zero : const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (showSprite)
                ColorFiltered(
                  colorFilter: _tintFilter(base),
                  child: Image.asset(
                    AppAssets.blockSingleBlue,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => Container(color: base),
                  ),
                )
              else
                Container(color: base),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: isGhost ? 0.18 : 0.28),
                      Colors.white.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: isGhost ? 0.05 : 0.12),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              if (!isGhost)
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: toonDarken(base, .22).withValues(alpha: 0.85), width: 1.5),
                  ),
                ),
              if (!isGhost)
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.all(size * 0.12),
                    child: Container(
                      width: size * 0.28,
                      height: size * 0.18,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(size * 0.1),
                      ),
                    ),
                  ),
                ),
              if (glow)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.38),
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static ColorFilter _tintFilter(Color color) {
    final r = color.r;
    final g = color.g;
    final b = color.b;
    // Preserve source luminance, remap to target hue/color.
    const lr = 0.2126;
    const lg = 0.7152;
    const lb = 0.0722;
    return ColorFilter.matrix(<double>[
      lr * r, lg * r, lb * r, 0, 0,
      lr * g, lg * g, lb * g, 0, 0,
      lr * b, lg * b, lb * b, 0, 0,
      0, 0, 0, 1, 0,
    ]);
  }
}