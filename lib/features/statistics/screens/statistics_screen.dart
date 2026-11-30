import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final totalGames = storage.getTotalGames();
    final bestScore = storage.getBestScore();
    final blocksPlaced = storage.getBlocksPlaced();
    final linesCleared = storage.getLinesCleared();

    // Derived insights (guarded against division by zero).
    final avgLines = totalGames == 0 ? 0.0 : linesCleared / totalGames;
    final avgBlocks = totalGames == 0 ? 0.0 : blocksPlaced / totalGames;

    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              children: [
                const ToonHeader(title: 'STATISTICS'),
                const SizedBox(height: 22),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 12),
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          PopIn(
                            delay: const Duration(milliseconds: 150),
                            from: const Offset(0, 30),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 26),
                              child: ToonPanel(
                                padding: const EdgeInsets.fromLTRB(16, 38, 16, 18),
                                radius: 26,
                                child: Row(
                                  children: [
                                    ToonBob(
                                      child: ToonMedallion(
                                        color: Toon.gold,
                                        icon: Icons.emoji_events_rounded,
                                        asset: AppAssets.trophy,
                                        size: 76,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: ToonCounter(value: bestScore, size: 42, stroke: Toon.orange),
                                          ),
                                          const SizedBox(height: 2),
                                          Text('Keep pushing your record!',
                                              style: TextStyle(
                                                  color: Toon.ink.withValues(alpha: .75), fontSize: 12.5, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const PopIn(child: ToonRibbon(text: 'BEST SCORE', width: 220, size: 22)),
                        ],
                      ),
                      const SizedBox(height: 22),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.08,
                        children: [
                          _statCard(0, 'Best Score', bestScore, AppAssets.trophy, Icons.emoji_events_rounded, Toon.gold),
                          _statCard(1, 'Total Games', totalGames, AppAssets.btnPlay, Icons.sports_esports_rounded, Toon.blue),
                          _statCard(2, 'Blocks Placed', blocksPlaced, AppAssets.blocksCluster, Icons.apps_rounded, Toon.purple),
                          _statCard(3, 'Lines Cleared', linesCleared, AppAssets.star1, Icons.view_week_rounded, Toon.green),
                        ],
                      ),
                      const SizedBox(height: 18),
                      PopIn(
                        delay: const Duration(milliseconds: 900),
                        from: const Offset(0, 30),
                        child: ToonPanel(
                          dark: true,
                          radius: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          child: Row(
                            children: [
                              Expanded(child: _insight('LINES / GAME', avgLines.toStringAsFixed(1), Toon.green)),
                              Container(width: 1.5, height: 38, color: Toon.creamBorder.withValues(alpha: .3)),
                              Expanded(child: _insight('BLOCKS / GAME', avgBlocks.toStringAsFixed(1), Toon.purple)),
                            ],
                          ),
                        ),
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

  Widget _insight(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(color: Toon.ink.withValues(alpha: .6), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
        const SizedBox(height: 2),
        StrokeText(value, size: 24, stroke: color, strokeWidth: 5),
      ],
    );
  }

  Widget _statCard(int i, String title, int value, String asset, IconData fallback, Color color) {
    return PopIn(
      delay: Duration(milliseconds: 350 + i * 120),
      from: Offset(i.isEven ? -40 : 40, 30),
      child: ToonPanel(
        padding: const EdgeInsets.all(14),
        radius: 24,
        borderColor: color.withValues(alpha: .75),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ToonMedallion(color: color, icon: fallback, asset: asset, size: 54),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ToonCounter(value: value, size: 30, stroke: color),
            ),
            const SizedBox(height: 3),
            Text(title.toUpperCase(),
                style: TextStyle(color: Toon.ink.withValues(alpha: .7), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
          ],
        ),
      ),
    );
  }
}