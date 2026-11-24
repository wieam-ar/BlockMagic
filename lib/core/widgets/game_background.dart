import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/colors.dart';

class GameBackground extends StatelessWidget {
  final String imagePath;
  final Widget child;
  final double imageOpacity;
  final List<Color>? gradientColors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;

  const GameBackground({
    super.key,
    required this.imagePath,
    required this.child,
    this.imageOpacity = 0.35,
    this.gradientColors,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ??
        [
          AppColors.deepPurple.withValues(alpha: 0.92),
          AppColors.deepPurple.withValues(alpha: 0.75),
          const Color(0xFF0D0724).withValues(alpha: 0.95),
        ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.deepPurple,
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
          opacity: imageOpacity,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: colors,
          ),
        ),
        child: child,
      ),
    );
  }
}
