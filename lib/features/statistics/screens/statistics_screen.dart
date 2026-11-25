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

    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                const ToonHeader(title: 'STATISTICS'),
                const SizedBox(height: 22),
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
                          padding: const EdgeInsets.fromLTRB(16, 34, 16, 16),
                          radius: 26,
                          child: Row(
                            children: [
                              Image.asset(AppAssets.trophy, width: 64, height: 64, fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(Icons.emoji_events_rounded, color: Toon.gold, size: 54)),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ToonCounter(value: bestScore, size: 40, stroke: Toon.orange),
                                    const SizedBox(height: 2),
                                    const Text('Keep pushing your record!',
                                        style: TextStyle(color: Toon.ink, fontSize: 12.5, fontWeight: FontWeight.w800)),
                                  ],
                                ),
                              ),
                              Image.asset(AppAssets.badgeStar, width: 54, height: 54, fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const SizedBox()),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const PopIn(child: ToonRibbon(text: 'BEST SCORE', width: 220, size: 22)),
                  ],
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: .98,
                    children: [
                      _statCard(0, 'Best Score', bestScore, AppAssets.trophy, Icons.emoji_events_rounded, Toon.gold),
                      _statCard(1, 'Total Games', totalGames, AppAssets.btnPlay, Icons.sports_esports_rounded, Toon.blue),
                      _statCard(2, 'Blocks Placed', blocksPlaced, AppAssets.blocksCluster, Icons.apps_rounded, Toon.purple),
                      _statCard(3, 'Lines Cleared', linesCleared, AppAssets.star1, Icons.view_week_rounded, Toon.green),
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

  Widget _statCard(int i, String title, int value, String asset, IconData fallback, Color color) {
    final edge = toonDarken(color, .2);
    return PopIn(
      delay: Duration(milliseconds: 350 + i * 120),
      from: Offset(i.isEven ? -40 : 40, 30),
      child: ToonPanel(
        padding: const EdgeInsets.all(14),
        radius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(color, Colors.white, .35)!, color],
                ),
                border: Border.all(color: edge, width: 3),
              ),
              child: Image.asset(asset, fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(fallback, color: Colors.white, size: 28)),
            ),
            const Spacer(),
            ToonCounter(value: value, size: 30, color: Colors.white, stroke: edge),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Toon.ink, fontSize: 13.5, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}