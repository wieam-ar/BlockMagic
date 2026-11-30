import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Round jelly button: coloured ring with outline + lip, glossy highlight,
/// and an asset image sitting in a deep-grape well.
class AssetIconButton extends StatelessWidget {
  final String assetPath;
  final VoidCallback onTap;
  final double size;
  final double padding;
  final Color? glowColor;
  final String? fallbackIconLabel;
  final IconData? fallbackIcon;

  const AssetIconButton({
    super.key,
    required this.assetPath,
    required this.onTap,
    this.size = 46,
    this.padding = 8,
    this.glowColor,
    this.fallbackIconLabel,
    this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final glow = glowColor ?? Toon.nebulaCyan;
    final edge = toonDarken(glow, .24);
    return TapScale(
      onTap: onTap,
      pressedScale: 0.88,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(3.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(glow, Colors.white, .45)!, glow],
          ),
          border: Border.all(color: Toon.outline, width: 2.5),
          boxShadow: [
            BoxShadow(color: edge, offset: const Offset(0, 4)),
            BoxShadow(color: glow.withValues(alpha: .45), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                padding: EdgeInsets.all(padding),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: Alignment(-.3, -.4),
                    radius: 1.1,
                    colors: [Color(0xFF5B3FD6), Color(0xFF34209A)],
                  ),
                ),
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    fallbackIcon ?? Icons.circle,
                    color: Colors.white,
                    size: size * 0.45,
                  ),
                ),
              ),
            ),
            Positioned(
              left: size * .16,
              top: size * .08,
              child: Container(
                width: size * .26,
                height: size * .1,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .4),
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}