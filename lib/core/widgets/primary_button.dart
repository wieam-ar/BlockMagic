import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';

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
    final colors = gradientColors ??
        [AppColors.electricBlue, const Color(0xFF0D66D0)];
    return TapScale(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: outlined ? null : LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          color: outlined ? AppColors.cardDark.withValues(alpha: 0.55) : null,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: outlined ? Colors.white24 : Colors.white.withValues(alpha: 0.18),
            width: 1.2,
          ),
          boxShadow: outlined
              ? null
              : [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.45),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assetIcon != null) ...[
              Image.asset(assetIcon!, width: 22, height: 22, fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink()),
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
