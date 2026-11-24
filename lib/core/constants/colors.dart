import 'package:flutter/material.dart';

class AppColors {
  // Brand Color Palette
  static const Color deepPurple = Color(0xFF160B35);
  static const Color surfaceDark = Color(0xFF1F1247);
  static const Color cardDark = Color(0xFF2A1A5E);
  static const Color electricBlue = Color(0xFF168BFF);
  static const Color neonCyan = Color(0xFF36E7FF);
  static const Color brightOrange = Color(0xFFFF791C);
  static const Color goldenYellow = Color(0xFFFFD43B);
  static const Color pink = Color(0xFFFF39C8);
  static const Color green = Color(0xFF53E832);

  // Block Colors list for random shape generation
  static const List<Color> blockColors = [
    electricBlue,
    neonCyan,
    brightOrange,
    goldenYellow,
    pink,
    green,
    Color(0xFF9C27B0), // Purple
    Color(0xFF00BCD4), // Cyan
  ];

  static const Color gridBackground = Color(0xFF22144F);
  static const Color gridCellEmpty = Color(0xFF1A0E3D);
  static const Color gridCellBorder = Color(0xFF321F6E);
}
