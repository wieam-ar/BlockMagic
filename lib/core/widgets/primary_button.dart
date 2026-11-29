import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

class PrimaryGameButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final String? assetIcon;
  final List<Color>? gradientColors;
  final Color textColor;
  final double height;
  final double borderRadius;
  final bool outlined;

  const PrimaryGameButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.assetIcon,
    this.gradientColors,
    this.textColor = Colors.white,
    this.height = 54,
    this.borderRadius = 18,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? const [Color(0xFF8A6BFF), Color(0xFF4A2FD8)];
    return TapScale(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: outlined ? null : LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          color: outlined ? Toon.space1.withValues(alpha: .6) : null,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: outlined ? Toon.creamBorder.withValues(alpha: .45) : Colors.white.withValues(alpha: .3),
            width: 1.4,
          ),
          boxShadow: outlined
              ? null
              : [BoxShadow(color: colors.last.withValues(alpha: .55), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assetIcon != null) ...[
              Image.asset(assetIcon!,
                  width: 22, height: 22, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
              const SizedBox(width: 8),
            ] else if (icon != null) ...[
              Icon(icon, color: textColor, size: 22),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}