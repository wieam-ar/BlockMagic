import 'package:flutter/material.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Thin wrapper around the procedural cosmic [ToonBackground].
///
/// The image / gradient parameters are kept only so older call sites keep
/// compiling; the galaxy is drawn in code and needs no asset.
class GameBackground extends StatelessWidget {
  final Widget child;
  final String? imagePath;
  final double imageOpacity;
  final List<Color>? gradientColors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;

  const GameBackground({
    super.key,
    required this.child,
    this.imagePath,
    this.imageOpacity = 0.35,
    this.gradientColors,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
  });

  @override
  Widget build(BuildContext context) => ToonBackground(child: child);
}