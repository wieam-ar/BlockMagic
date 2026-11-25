import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> with TickerProviderStateMixin {
  late final AnimationController _enter =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final AnimationController _loop =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  late final Animation<double> _panel = CurvedAnimation(parent: _enter, curve: Curves.elasticOut);
  late final Animation<double> _fade =
  CurvedAnimation(parent: _enter, curve: const Interval(0, 0.35, curve: Curves.easeOut));
  late final Animation<double> _pulse = CurvedAnimation(parent: _loop, curve: Curves.easeInOut);

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final score = game.score;
    final best = game.bestScore;
    final isNewBest = score >= best && score > 0;
    final coins = (score ~/ 120) + 15;
    final diamonds = (score ~/ 600) + 2;

    return FadeTransition(
      opacity: _fade,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Toon.outline.withValues(alpha: .84)),
          Center(
            child: IgnorePointer(
              child: OverflowBox(
                maxWidth: 680,
                maxHeight: 680,
                child: SunBurst(size: 680, color: isNewBest ? Toon.gold : Toon.skyTop),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: .7, end: 1.0).animate(_panel),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ToonPanel(
                          radius: 34,
                          padding: const EdgeInsets.fromLTRB(20, 46, 20, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ScaleTransition(
                                scale: Tween<double>(begin: 1.0, end: 1.08).animate(_pulse),
                                child: Image.asset(
                                  isNewBest ? AppAssets.trophy : AppAssets.panelRatingStars,
                                  height: 92,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) =>
                                  const Icon(Icons.emoji_events_rounded, color: Toon.gold, size: 78),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'FINAL SCORE',
                                style: TextStyle(
                                  color: Toon.ink,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.6,
                                ),
                              ),
                              ToonCounter(value: score, size: 50, stroke: Toon.orange),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: PopIn(
                                      delay: const Duration(milliseconds: 450),
                                      from: const Offset(-40, 0),
                                      child: _stat('BEST', '$best', AppAssets.trophy, Toon.orange),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: PopIn(
                                      delay: const Duration(milliseconds: 560),
                                      from: const Offset(40, 0),
                                      child: _stat('COMBO', 'x${game.combo}', AppAssets.star2, Toon.pink),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              PopIn(
                                delay: const Duration(milliseconds: 700),
                                from: const Offset(0, 30),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Toon.creamDeep.withValues(alpha: .55),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Toon.creamBorder.withValues(alpha: .6), width: 2),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _reward(AppAssets.coins, '+$coins', 0),
                                      _reward(AppAssets.diamond, '+$diamonds', .33),
                                      _reward(AppAssets.chest, 'Bonus', .66),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              PopIn(
                                delay: const Duration(milliseconds: 880),
                                from: const Offset(0, 40),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: ToonButton(
                                        label: 'PLAY AGAIN',
                                        icon: Icons.refresh_rounded,
                                        fontSize: 18,
                                        pulse: true,
                                        onTap: widget.onRetry,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ToonButton(
                                        label: 'HOME',
                                        icon: Icons.home_rounded,
                                        fontSize: 18,
                                        colors: const [Color(0xFF5CC8FF), Toon.blue],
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
                          top: -36,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: PopIn(
                              delay: const Duration(milliseconds: 200),
                              from: const Offset(0, -30),
                              child: ToonRibbon(
                                text: isNewBest ? 'NEW RECORD!' : 'GAME OVER',
                                width: 250,
                                size: 26,
                              ),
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
        ],
      ),
    );
  }

  Widget _stat(String label, String value, String asset, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .5), width: 2),
      ),
      child: Column(
        children: [
          Image.asset(asset, width: 28, height: 28, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox(width: 28, height: 28)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: Toon.ink.withValues(alpha: .7), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .8)),
          Text(value, style: const TextStyle(color: Toon.ink, fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _reward(String asset, String label, double phase) {
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ToonBob(
              amplitude: 3,
              phase: phase,
              child: Image.asset(asset, width: 30, height: 30, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox(width: 30, height: 30)),
            ),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Toon.ink, fontSize: 14, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}