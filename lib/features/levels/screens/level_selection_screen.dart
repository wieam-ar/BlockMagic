import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/screens/game_screen.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final unlockedLevel = storage.getUnlockedLevel();
    final completed = (unlockedLevel - 1).clamp(0, 15);

    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                const ToonHeader(title: 'LEVEL MAP'),
                const SizedBox(height: 14),
                PopIn(
                  from: const Offset(0, -30),
                  child: ToonPanel(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    radius: 22,
                    child: Row(
                      children: [
                        Image.asset(AppAssets.badgeStar, width: 44, height: 44, fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(Icons.stars_rounded, color: Toon.gold, size: 40)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('PROGRESS',
                                  style: TextStyle(color: Toon.ink, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                              Text('Level $unlockedLevel unlocked',
                                  style: const TextStyle(color: Toon.ink, fontSize: 18, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: completed / 15),
                                  duration: const Duration(milliseconds: 900),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, v, _) => LinearProgressIndicator(
                                    value: v,
                                    minHeight: 10,
                                    backgroundColor: Toon.ink.withValues(alpha: .2),
                                    valueColor: const AlwaysStoppedAnimation(Toon.orange),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        StrokeText('$completed/15', size: 16, stroke: Toon.orange, strokeWidth: 4),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 14,
                      childAspectRatio: .88,
                    ),
                    itemCount: 15,
                    itemBuilder: (context, index) {
                      final n = index + 1;
                      return PopIn(
                        delay: Duration(milliseconds: 150 + index * 45),
                        child: _LevelCard(
                          levelNum: n,
                          isUnlocked: n <= unlockedLevel,
                          isCompleted: n < unlockedLevel,
                          isCurrent: n == unlockedLevel,
                          onTap: () => Navigator.push(
                            context,
                            toonRoute(
                              ChangeNotifierProvider(
                                create: (_) => GameController(storageService: storage, gridSize: 6),
                                child: GameScreen(modeName: 'Level $n'),
                              ),
                            ),
                          ),
                        ),
                      );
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
}

class _LevelCard extends StatefulWidget {
  const _LevelCard({
    required this.levelNum,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isCurrent,
    required this.onTap,
  });

  final int levelNum;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard> with SingleTickerProviderStateMixin {
  late final AnimationController _glow =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void initState() {
    super.initState();
    if (widget.isCurrent) _glow.repeat(reverse: true);
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = widget.isCurrent
        ? const [Color(0xFFFFD94D), Toon.orange]
        : widget.isCompleted
        ? const [Color(0xFF6BE58C), Color(0xFF1FA85A)]
        : const [Color(0xFF6C8FE0), Color(0xFF3F5FB0)];
    final edge = toonDarken(colors.last, .18);
    final earned = widget.isCompleted ? 3 : (widget.isCurrent ? 1 : 0);

    return AnimatedBuilder(
      animation: _glow,
      builder: (_, child) => Transform.scale(scale: 1 + .04 * _glow.value, child: child),
      child: Container(
        decoration: BoxDecoration(
          color: edge,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: (widget.isCurrent ? Toon.gold : Toon.outline).withValues(alpha: widget.isCurrent ? .7 : .35),
              blurRadius: widget.isCurrent ? 18 : 8,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
                border: Border.all(color: Colors.white.withValues(alpha: .45), width: 2),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: widget.isUnlocked ? widget.onTap : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isUnlocked)
                      StrokeText('${widget.levelNum}', size: 34, stroke: edge, strokeWidth: 7)
                    else
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), shape: BoxShape.circle),
                        child: const Icon(Icons.lock_rounded, color: Colors.white, size: 26),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                            (i) => Icon(
                          Icons.star_rounded,
                          size: 20,
                          color: i < earned ? Colors.white : Colors.white.withValues(alpha: .3),
                          shadows: i < earned ? [Shadow(color: edge, blurRadius: 0, offset: const Offset(0, 2))] : null,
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
    );
  }
}