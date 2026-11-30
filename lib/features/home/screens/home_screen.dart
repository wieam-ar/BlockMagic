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
                          child: ToonMedallion(
                            color: Toon.gold,
                            icon: Icons.emoji_events_rounded,
                            asset: AppAssets.trophy,
                            size: 58,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('BEST SCORE',
                                  style: TextStyle(
                                      color: Toon.creamBorder.withValues(alpha: .95),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2.4)),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: ToonCounter(value: bestScore, size: 32, stroke: Toon.orange),
                              ),
                            ],
                          ),
                        ),
                        _miniStat(Icons.sports_esports_rounded, '$totalGames', 'GAMES', Toon.blue),
                        const SizedBox(width: 8),
                        _miniStat(Icons.view_week_rounded, '$linesCleared', 'LINES', Toon.green),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const AnimatedToonTitle('CHOOSE A MODE', size: 22, delay: Duration(milliseconds: 250), stroke: Toon.nebulaCyan),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 8),
                    children: [
                      _ModeCard(
                        index: 0,
                        title: 'Classic Mode',
                        subtitle: 'Endless puzzle. Beat your high score.',
                        asset: AppAssets.blocksCluster,
                        icon: Icons.grid_view_rounded,
                        colors: const [Color(0xFF5CD6FF), Color(0xFF2E7BFF)],
                        onTap: () => _openGame(context, storage, 'Classic Mode'),
                      ),
                      _ModeCard(
                        index: 1,
                        title: 'Level Mode',
                        subtitle: 'Progress through challenging stages.',
                        asset: AppAssets.badgeStar,
                        icon: Icons.stars_rounded,
                        colors: const [Color(0xFFFFD94D), Toon.orange],
                        onTap: () => Navigator.push(context, toonRoute(const LevelSelectionScreen())),
                      ),
                      _ModeCard(
                        index: 2,
                        title: 'Challenge Mode',
                        subtitle: 'Special missions and tight board pressure.',
                        asset: AppAssets.rocket,
                        icon: Icons.rocket_launch_rounded,
                        colors: const [Color(0xFFFF7BD0), Color(0xFFB325FF)],
                        onTap: () => _openGame(context, storage, 'Challenge Mode'),
                      ),
                      _ModeCard(
                        index: 3,
                        title: 'Daily Challenge',
                        subtitle: 'Come back daily for fresh rewards.',
                        asset: AppAssets.chest,
                        icon: Icons.calendar_month_rounded,
                        colors: const [Color(0xFF6BF5C0), Color(0xFF1FA85A)],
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

  Widget _miniStat(IconData icon, String value, String label, Color color) =>
      ToonStatChip(icon: icon, value: value, label: label, color: color);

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

/// Jelly mode card: candy gradient, thick outline, hard lip, polka bubbles,
/// gloss bar and a round white play button.
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final int index;
  final String title;
  final String subtitle;
  final String asset;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c1 = colors.first;
    final c2 = colors.last;
    final edge = toonDarken(c2, .25);
    final faceR = BorderRadius.circular(26);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: PopIn(
        delay: Duration(milliseconds: 250 + index * 120),
        from: Offset(index.isEven ? -70 : 70, 0),
        child: TapScale(
          onTap: onTap,
          pressedScale: 0.965,
          child: Container(
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Toon.outline, width: 3),
              boxShadow: [BoxShadow(color: c2.withValues(alpha: .45), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 7),
              decoration: BoxDecoration(
                borderRadius: faceR,
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c1, c2]),
              ),
              child: ClipRRect(
                borderRadius: faceR,
                child: Stack(
                  children: [
                    // Polka bubbles.
                    Positioned(
                      right: -26,
                      bottom: -38,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .14)),
                      ),
                    ),
                    Positioned(
                      right: 70,
                      top: -14,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)),
                      ),
                    ),
                    // Gloss bar.
                    Positioned(
                      left: 26,
                      right: 110,
                      top: 5,
                      height: 9,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .38),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          ToonBob(
                            phase: (index * .25) % 1,
                            child: ToonMedallion(color: toonDarken(c2, .1), icon: icon, asset: asset, size: 68),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: StrokeText(title.toUpperCase(),
                                      size: 20, color: Colors.white, stroke: edge, strokeWidth: 6, align: TextAlign.left, letterSpacing: 1),
                                ),
                                const SizedBox(height: 4),
                                Text(subtitle,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        height: 1.25,
                                        fontWeight: FontWeight.w800,
                                        shadows: [Shadow(color: Colors.black26, offset: Offset(0, 1.5))])),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: Toon.outline, width: 2.5),
                              boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 3))],
                            ),
                            child: Icon(Icons.play_arrow_rounded, color: c2, size: 30),
                          ),
                        ],
                      ),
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