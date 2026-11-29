import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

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
    this.size = 44,
    this.padding = 8,
    this.glowColor,
    this.fallbackIconLabel,
    this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final glow = glowColor ?? Toon.nebulaCyan;
    return TapScale(
      onTap: onTap,
      pressedScale: 0.88,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Toon.space1.withValues(alpha: 0.75),
          border: Border.all(color: glow.withValues(alpha: 0.55), width: 1.5),
          boxShadow: [BoxShadow(color: glow.withValues(alpha: 0.35), blurRadius: 14)],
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
    );
  }
}