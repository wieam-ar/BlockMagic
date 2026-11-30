import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Jelly pill button. Filled = glossy candy gradient with a hard lip,
/// `outlined` = frosted glass ghost.
class PrimaryGameButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final String? assetIcon;
  final List<Color>? gradientColors;
  final Color textColor;
  final double height;

  /// Defaults to a full pill (height / 2).
  final double? borderRadius;
  final bool outlined;

  const PrimaryGameButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.assetIcon,
    this.gradientColors,
    this.textColor = Colors.white,
    this.height = 56,
    this.borderRadius,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? const [Color(0xFFB596FF), Color(0xFF6A47F0)];
    final edge = toonDarken(colors.last, .2);
    final r = borderRadius ?? height / 2;
    final faceR = BorderRadius.circular((r - 3).clamp(0.0, height).toDouble());

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (assetIcon != null) ...[
            Image.asset(assetIcon!,
                width: 24, height: 24, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
            const SizedBox(width: 8),
          ] else if (icon != null) ...[
            Icon(icon, color: textColor, size: 24, shadows: [Shadow(color: edge, offset: const Offset(0, 2))]),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: StrokeText(
                label.toUpperCase(),
                size: 17,
                color: textColor,
                stroke: outlined ? Toon.outline : edge,
                strokeWidth: 5.5,
                letterSpacing: 1,
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );

    if (outlined) {
      return TapScale(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(r),
            border: Border.all(color: Colors.white.withValues(alpha: .75), width: 2.5),
          ),
          child: content,
        ),
      );
    }

    return TapScale(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: edge,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: Toon.outline, width: 3),
          boxShadow: [BoxShadow(color: colors.last.withValues(alpha: .5), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            borderRadius: faceR,
            gradient: LinearGradient(colors: colors, begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
          child: ClipRRect(
            borderRadius: faceR,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: r * .7,
                  right: r * .7,
                  top: 4,
                  height: height * .2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .4),
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                ),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}