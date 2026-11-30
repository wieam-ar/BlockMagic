import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Kept for older call sites: now simply the PRISM NOVA glass panel.
/// (`color`, `gradient` and `boxShadow` are accepted but ignored; the glass
/// look is defined once in [ToonPanel].)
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
    return ToonPanel(
      padding: padding.resolve(Directionality.of(context)),
      radius: borderRadius,
      borderColor: borderColor,
      child: child,
    );
  }
}