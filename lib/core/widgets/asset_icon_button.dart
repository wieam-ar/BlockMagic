import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';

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
    final glow = glowColor ?? AppColors.neonCyan;
    return TapScale(
      onTap: onTap,
      pressedScale: 0.88,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardDark.withValues(alpha: 0.65),
          border: Border.all(color: glow.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(color: glow.withValues(alpha: 0.18), blurRadius: 12),
          ],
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
