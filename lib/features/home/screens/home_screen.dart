import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/screens/game_screen.dart';
import 'package:blockmagic/features/levels/screens/level_selection_screen.dart';
import 'package:blockmagic/features/settings/screens/settings_screen.dart';
import 'package:blockmagic/features/statistics/screens/statistics_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final bestScore = storage.getBestScore();
    final totalGames = storage.getTotalGames();
    final linesCleared = storage.getLinesCleared();

    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    ToonIconButton(
                      icon: Icons.bar_chart_rounded,
                      color: Toon.purple,
                      onTap: () => Navigator.push(context, toonRoute(const StatisticsScreen())),
                    ),
                    Expanded(
                      child: Center(
                        child: Image.asset(
                          AppAssets.logoFull,
                          height: 48,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const AnimatedToonTitle('BLOCK NOVA', size: 28),
                        ),
                      ),
                    ),
                    ToonIconButton(
                      icon: Icons.settings_rounded,
                      onTap: () => Navigator.push(context, toonRoute(const SettingsScreen())),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PopIn(
                  from: const Offset(0, -30),
                  child: ToonPanel(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    radius: 24,
                    child: Row(
                      children: [
                        ToonBob(
                          child: Image.asset(AppAssets.trophy, width: 48, height: 48, fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(Icons.emoji_events_rounded, color: Toon.gold, size: 42)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('BEST SCORE',
                                  style: TextStyle(color: Toon.ink, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                              ToonCounter(value: bestScore, size: 30, stroke: Toon.orange),
                            ],
                          ),
                        ),
                        _miniStat(Icons.sports_esports_rounded, '$totalGames', 'Games', Toon.blue),
                        const SizedBox(width: 8),
                        _miniStat(Icons.view_week_rounded, '$linesCleared', 'Lines', Toon.green),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const AnimatedToonTitle('CHOOSE A MODE', size: 24, delay: Duration(milliseconds: 250)),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 8),
                    children: [
                      _ModeCard(
                        index: 0,
                        title: 'Classic Mode',
                        subtitle: 'Endless puzzle. Beat your high score.',
                        asset: AppAssets.blocksCluster,
                        colors: const [Color(0xFF5CC8FF), Color(0xFF2E7BFF)],
                        onTap: () => _openGame(context, storage, 'Classic Mode'),
                      ),
                      _ModeCard(
                        index: 1,
                        title: 'Level Mode',
                        subtitle: 'Progress through challenging stages.',
                        asset: AppAssets.badgeStar,
                        colors: const [Color(0xFFFFD94D), Toon.orange],
                        onTap: () => Navigator.push(context, toonRoute(const LevelSelectionScreen())),
                      ),
                      _ModeCard(
                        index: 2,
                        title: 'Challenge Mode',
                        subtitle: 'Special missions and tight board pressure.',
                        asset: AppAssets.rocket,
                        colors: const [Color(0xFFFF7BB5), Color(0xFFB325FF)],
                        onTap: () => _openGame(context, storage, 'Challenge Mode'),
                      ),
                      _ModeCard(
                        index: 3,
                        title: 'Daily Challenge',
                        subtitle: 'Come back daily for fresh rewards.',
                        asset: AppAssets.chest,
                        colors: const [Color(0xFF6BE58C), Color(0xFF1FA85A)],
                        onTap: () => _openGame(context, storage, 'Daily Challenge'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniStat(IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .5), width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          Text(value, style: const TextStyle(color: Toon.ink, fontWeight: FontWeight.w900, fontSize: 13)),
          Text(label, style: TextStyle(color: Toon.ink.withValues(alpha: .65), fontSize: 9, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  void _openGame(BuildContext context, StorageService storage, String modeName) {
    Navigator.push(
      context,
      toonRoute(
        ChangeNotifierProvider(
          create: (_) => GameController(storageService: storage, gridSize: 6),
          child: GameScreen(modeName: modeName),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.colors,
    required this.onTap,
  });

  final int index;
  final String title;
  final String subtitle;
  final String asset;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final edge = toonDarken(colors.last, .18);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PopIn(
        delay: Duration(milliseconds: 250 + index * 120),
        from: Offset(index.isEven ? -70 : 70, 0),
        child: TapScale(
          onTap: onTap,
          pressedScale: 0.96,
          child: Container(
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [BoxShadow(color: Toon.outline.withValues(alpha: .4), offset: const Offset(0, 8), blurRadius: 10)],
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
                  border: Border.all(color: Colors.white.withValues(alpha: .45), width: 2),
                ),
                child: Row(
                  children: [
                    ToonBob(
                      phase: (index * .25) % 1,
                      child: Container(
                        width: 66,
                        height: 66,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: .9),
                          border: Border.all(color: edge, width: 3),
                        ),
                        child: Image.asset(asset, fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(Icons.play_arrow_rounded, color: edge, size: 34)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StrokeText(title, size: 21, stroke: edge, strokeWidth: 5, align: TextAlign.left),
                          const SizedBox(height: 4),
                          Text(subtitle,
                              style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.25, fontWeight: FontWeight.w700,
                                  shadows: [Shadow(color: Colors.black38, offset: Offset(0, 1))])),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: edge.withValues(alpha: .55)),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}