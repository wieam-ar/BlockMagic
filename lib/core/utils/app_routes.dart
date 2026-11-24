import 'package:flutter/material.dart';

/// Shared page transitions so every screen change feels the same.
class AppRoutes {
  AppRoutes._();

  /// Soft fade + slide from the right + tiny scale. Good for menus.
  static Route<T> fadeSlide<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: curved.drive(
              Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero),
            ),
            child: ScaleTransition(
              scale: curved.drive(Tween<double>(begin: 0.97, end: 1.0)),
              child: child,
            ),
          ),
        );
      },
    );
  }

  /// Zoom-in from the centre. Used when entering the game board.
  static Route<T> scaleUp<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 480),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = animation.drive(CurveTween(curve: Curves.easeOutBack));
        final fade = animation.drive(CurveTween(curve: Curves.easeOut));
        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: curved.drive(Tween<double>(begin: 0.88, end: 1.0)),
            child: child,
          ),
        );
      },
    );
  }
}
