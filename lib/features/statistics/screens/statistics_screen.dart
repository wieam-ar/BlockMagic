import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/asset_icon_button.dart';
import 'package:blockmagic/core/widgets/game_background.dart';
import 'package:blockmagic/core/widgets/neon_panel.dart';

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
      body: GameBackground(
        imagePath: AppAssets.bg,
        imageOpacity: 0.22,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    AssetIconButton(
                      assetPath: AppAssets.btnBack,
                      fallbackIcon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'STATISTICS',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.1),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
                const SizedBox(height: 14),
                NeonPanel(
                  padding: const EdgeInsets.all(16),
                  borderRadius: 24,
                  borderColor: AppColors.goldenYellow.withValues(alpha: 0.3),
                  child: Row(
                    children: [
                      Image.asset(AppAssets.trophy, width: 56, height: 56, fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(Icons.emoji_events_rounded, color: AppColors.goldenYellow, size: 48)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('BEST SCORE', style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                            Text('$bestScore', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, height: 1.1)),
                            Text('Keep pushing your record!', style: TextStyle(color: AppColors.neonCyan.withValues(alpha: 0.85), fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      Image.asset(AppAssets.badgeStar, width: 52, height: 52, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox()),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.95,
                    children: [
                      _statCard('Best Score', '$bestScore', AppAssets.trophy, AppColors.goldenYellow),
                      _statCard('Total Games', '$totalGames', AppAssets.btnPlay, AppColors.electricBlue),
                      _statCard('Blocks Placed', '$blocksPlaced', AppAssets.blocksCluster, AppColors.neonCyan),
                      _statCard('Lines Cleared', '$linesCleared', AppAssets.star1, AppColors.green),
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

  Widget _statCard(String title, String value, String asset, Color color) {
    return NeonPanel(
      padding: const EdgeInsets.all(16),
      borderRadius: 22,
      borderColor: color.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Image.asset(asset, width: 30, height: 30, fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(Icons.analytics_rounded, color: color, size: 28)),
          ),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: Colors.white.withValues(alpha: 0.68), fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
