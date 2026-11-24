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

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final unlockedLevel = storage.getUnlockedLevel();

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
                        'LEVEL MAP',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
                const SizedBox(height: 12),
                NeonPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  borderRadius: 20,
                  borderColor: AppColors.goldenYellow.withValues(alpha: 0.3),
                  child: Row(
                    children: [
                      Image.asset(AppAssets.badgeStar, width: 42, height: 42, fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(Icons.stars_rounded, color: AppColors.goldenYellow, size: 36)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PROGRESS', style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                            Text('Level $unlockedLevel unlocked',
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      _progressStars(unlockedLevel),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: 15,
                    itemBuilder: (context, index) {
                      final levelNum = index + 1;
                      final isUnlocked = levelNum <= unlockedLevel;
                      final isCompleted = levelNum < unlockedLevel;
                      final isCurrent = levelNum == unlockedLevel;
                      return _levelCard(context, storage, levelNum, isUnlocked, isCompleted, isCurrent);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _progressStars(int unlockedLevel) {
    final completed = (unlockedLevel - 1).clamp(0, 15);
    return Column(
      children: [
        Image.asset(AppAssets.trophy, width: 28, height: 28, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox()),
        const SizedBox(height: 2),
        Text('$completed/15', style: const TextStyle(color: AppColors.goldenYellow, fontWeight: FontWeight.w800, fontSize: 12)),
      ],
    );
  }

  Widget _levelCard(BuildContext context, StorageService storage, int levelNum, bool isUnlocked, bool isCompleted, bool isCurrent) {
    final borderColor = isCurrent
        ? AppColors.neonCyan
        : isCompleted
            ? AppColors.goldenYellow.withValues(alpha: 0.65)
            : Colors.white.withValues(alpha: 0.12);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: isUnlocked
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => GameController(storageService: storage, gridSize: 8),
                      child: GameScreen(modeName: 'Level $levelNum'),
                    ),
                  ),
                );
              }
            : null,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isUnlocked
                  ? [AppColors.cardDark.withValues(alpha: 0.95), AppColors.surfaceDark.withValues(alpha: 0.9), AppColors.electricBlue.withValues(alpha: 0.12)]
                  : [AppColors.surfaceDark.withValues(alpha: 0.72), const Color(0xFF120A2B).withValues(alpha: 0.9)],
            ),
            border: Border.all(color: borderColor, width: isCurrent ? 1.8 : 1.2),
            boxShadow: isUnlocked
                ? [BoxShadow(color: (isCurrent ? AppColors.neonCyan : AppColors.goldenYellow).withValues(alpha: 0.16), blurRadius: 14, offset: const Offset(0, 6))]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isUnlocked)
                Image.asset(
                  isCompleted ? AppAssets.badgeStar : AppAssets.star1,
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(Icons.star_rounded, color: AppColors.goldenYellow, size: 30),
                )
              else
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), shape: BoxShape.circle),
                  child: Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: 0.4), size: 24),
                ),
              const SizedBox(height: 8),
              Text('$levelNum',
                  style: TextStyle(color: isUnlocked ? Colors.white : Colors.white38, fontSize: 26, fontWeight: FontWeight.w900, height: 1)),
              const SizedBox(height: 2),
              Text('LEVEL', style: TextStyle(color: isUnlocked ? Colors.white60 : Colors.white24, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final earned = isCompleted ? 3 : (isCurrent ? 1 : 0);
                  final filled = i < earned;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Image.asset(
                      filled ? AppAssets.star1 : AppAssets.star3,
                      width: 14,
                      height: 14,
                      fit: BoxFit.contain,
                      color: filled ? null : Colors.white24,
                      colorBlendMode: filled ? null : BlendMode.srcIn,
                      errorBuilder: (_, _, _) => Icon(Icons.star_rounded, size: 14, color: filled ? AppColors.goldenYellow : Colors.white24),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
