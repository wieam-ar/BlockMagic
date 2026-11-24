import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/widgets/neon_panel.dart';
import 'package:blockmagic/core/widgets/primary_button.dart';
import 'package:blockmagic/core/widgets/staggered_entrance.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key, required this.onRetry});

  /// Called when the player taps Retry (the game screen resets its own state).
  final VoidCallback onRetry;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> with TickerProviderStateMixin {
  late final AnimationController _enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
  late final AnimationController _loop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  late final Animation<double> _panelCurve = CurvedAnimation(parent: _enter, curve: Curves.elasticOut);
  late final Animation<double> _fade =
      CurvedAnimation(parent: _enter, curve: const Interval(0, 0.4, curve: Curves.easeOut));
  late final Animation<double> _pulse = CurvedAnimation(parent: _loop, curve: Curves.easeInOut);

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameController = context.watch<GameController>();
    final score = gameController.score;
    final best = gameController.bestScore;
    final isNewBest = score >= best && score > 0;
    final coins = (score ~/ 120) + 5;
    final diamonds = (score ~/ 600) + 1;

    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: const Color(0xFF070312).withValues(alpha: 0.82),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.7, end: 1.0).animate(_panelCurve),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      NeonPanel(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                        borderRadius: 30,
                        borderColor: AppColors.pink.withValues(alpha: 0.45),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.cardDark.withValues(alpha: 0.96),
                            AppColors.surfaceDark.withValues(alpha: 0.96),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ScaleTransition(
                              scale: Tween<double>(begin: 1.0, end: 1.1).animate(_pulse),
                              child: Image.asset(
                                isNewBest ? AppAssets.trophy : AppAssets.panelRatingStars,
                                height: 86,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(
                                  isNewBest ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                                  color: AppColors.goldenYellow,
                                  size: 72,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              isNewBest ? 'NEW BEST!' : 'GAME OVER',
                              style: TextStyle(
                                color: isNewBest ? AppColors.goldenYellow : Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(
                                    color: (isNewBest ? AppColors.goldenYellow : AppColors.pink).withValues(alpha: 0.7),
                                    blurRadius: 18,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                color: Colors.white.withValues(alpha: 0.04),
                                border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.2)),
                              ),
                              child: Column(
                                children: [
                                  Text('FINAL SCORE',
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.62), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                                  const SizedBox(height: 6),
                                  TweenAnimationBuilder<int>(
                                    tween: IntTween(begin: 0, end: score),
                                    duration: const Duration(milliseconds: 1200),
                                    curve: Curves.easeOutCubic,
                                    builder: (_, value, _) => Text('$value',
                                        style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900, height: 1)),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(child: StaggeredEntrance(index: 2, child: _stat('BEST', '$best', AppAssets.trophy, AppColors.goldenYellow))),
                                      const SizedBox(width: 10),
                                      Expanded(child: StaggeredEntrance(index: 3, child: _stat('COMBO', 'x${gameController.combo}', AppAssets.star2, AppColors.pink))),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            NeonPanel(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              borderRadius: 18,
                              borderColor: AppColors.goldenYellow.withValues(alpha: 0.25),
                              color: Colors.white.withValues(alpha: 0.03),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  StaggeredEntrance(index: 4, child: _reward(AppAssets.coins, '+$coins')),
                                  StaggeredEntrance(index: 5, child: _reward(AppAssets.diamond, '+$diamonds')),
                                  StaggeredEntrance(index: 6, child: _reward(AppAssets.chest, 'Bonus')),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            StaggeredEntrance(
                              index: 7,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: PrimaryGameButton(
                                      label: 'Retry',
                                      icon: Icons.refresh_rounded,
                                      onTap: widget.onRetry,
                                      gradientColors: const [AppColors.electricBlue, Color(0xFF0D66D0)],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: PrimaryGameButton(
                                      label: 'Home',
                                      icon: Icons.home_rounded,
                                      outlined: true,
                                      onTap: () => Navigator.pop(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: -18,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.pink, AppColors.brightOrange]),
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.4), blurRadius: 16)],
                            ),
                            child: const Text('RESULTS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, String asset, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Image.asset(asset, width: 24, height: 24, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox()),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10, fontWeight: FontWeight.w700)),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _reward(String asset, String label) {
    return Column(
      children: [
        Image.asset(asset, width: 34, height: 34, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox(width: 34, height: 34)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
