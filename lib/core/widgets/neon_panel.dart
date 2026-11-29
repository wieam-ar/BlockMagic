import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Glowing glass card with a soft violet rim.
class NeonPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final Gradient? gradient;

  const NeonPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.color,
    this.borderColor,
    this.boxShadow,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final border = borderColor ?? Toon.creamBorder.withValues(alpha: .35);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? const Color(0xE60F0A45)) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1.4),
        boxShadow: boxShadow ??
            [
              BoxShadow(color: Toon.nebulaViolet.withValues(alpha: .25), blurRadius: 20, offset: const Offset(0, 6)),
              BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 10, offset: const Offset(0, 4)),
            ],
      ),
      child: child,
    );
  }
}