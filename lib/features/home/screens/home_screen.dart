import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/asset_icon_button.dart';
import 'package:blockmagic/core/widgets/game_background.dart';
import 'package:blockmagic/core/widgets/neon_panel.dart';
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
      body: GameBackground(
        imagePath: AppAssets.bg,
        imageOpacity: 0.28,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    AssetIconButton(
                      assetPath: AppAssets.barStar,
                      fallbackIcon: Icons.bar_chart_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StatisticsScreen()),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Image.asset(
                          AppAssets.logoFull,
                          height: 44,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Text(
                            'BLOCK NOVA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    AssetIconButton(
                      assetPath: AppAssets.btnSettings,
                      fallbackIcon: Icons.settings_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                NeonPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  borderRadius: 22,
                  borderColor: AppColors.goldenYellow.withValues(alpha: 0.35),
                  child: Row(
                    children: [
                      Image.asset(AppAssets.trophy, width: 42, height: 42,
                          errorBuilder: (_, _, _) => const Icon(Icons.emoji_events_rounded, color: AppColors.goldenYellow, size: 36)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('BEST SCORE',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                )),
                            Text('$bestScore',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                )),
                          ],
                        ),
                      ),
                      _miniStat(AppAssets.star1, '$totalGames', 'Games'),
                      const SizedBox(width: 10),
                      _miniStat(AppAssets.blocksCluster, '$linesCleared', 'Lines'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _buildModeCard(
                        context,
                        title: 'Classic Mode',
                        subtitle: 'Endless puzzle. Beat your high score.',
                        asset: AppAssets.blocksCluster,
                        accent: AppColors.electricBlue,
                        accent2: AppColors.neonCyan,
                        onTap: () => _openGame(context, storage, 'Classic Mode'),
                      ),
                      const SizedBox(height: 14),
                      _buildModeCard(
                        context,
                        title: 'Level Mode',
                        subtitle: 'Progress through challenging stages.',
                        asset: AppAssets.badgeStar,
                        accent: AppColors.brightOrange,
                        accent2: AppColors.goldenYellow,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LevelSelectionScreen()),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildModeCard(
                        context,
                        title: 'Challenge Mode',
                        subtitle: 'Special missions and tight board pressure.',
                        asset: AppAssets.rocket,
                        accent: AppColors.pink,
                        accent2: const Color(0xFFB325FF),
                        onTap: () => _openGame(context, storage, 'Challenge Mode'),
                      ),
                      const SizedBox(height: 14),
                      _buildModeCard(
                        context,
                        title: 'Daily Challenge',
                        subtitle: 'Come back daily for fresh rewards.',
                        asset: AppAssets.chest,
                        accent: AppColors.green,
                        accent2: AppColors.neonCyan,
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

  Widget _miniStat(String asset, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Image.asset(asset, width: 20, height: 20, fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox(width: 20, height: 20)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
          Text(label,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 9, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _openGame(BuildContext context, StorageService storage, String modeName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => GameController(storageService: storage, gridSize: 8),
          child: GameScreen(modeName: modeName),
        ),
      ),
    );
  }

  Widget _buildModeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String asset,
    required Color accent,
    required Color accent2,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: 0.28),
                AppColors.cardDark.withValues(alpha: 0.95),
                accent2.withValues(alpha: 0.12),
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.2),
            boxShadow: [
              BoxShadow(color: accent.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 8)),
              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accent.withValues(alpha: 0.95), accent2.withValues(alpha: 0.85)],
                  ),
                  boxShadow: [
                    BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 5)),
                  ],
                ),
                child: Image.asset(asset, fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 34)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.74), fontSize: 12.5, height: 1.3, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
