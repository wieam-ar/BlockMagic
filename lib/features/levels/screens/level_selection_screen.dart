import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/screens/game_screen.dart';

/// The level grid is now a winding constellation: stages are stars joined by
/// light trails that ignite as you progress.
class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  static const int _levels = 15;

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final unlockedLevel = storage.getUnlockedLevel();
    final completed = (unlockedLevel - 1).clamp(0, _levels);

    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                        ToonMedallion(color: Toon.gold, icon: Icons.stars_rounded, asset: AppAssets.badgeStar, size: 50),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PROGRESS',
                                  style: TextStyle(
                                      color: Toon.creamBorder.withValues(alpha: .95),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2.2)),
                              Text('Level $unlockedLevel unlocked',
                                  style: const TextStyle(color: Toon.ink, fontSize: 17, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 7),
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: completed / _levels),
                                duration: const Duration(milliseconds: 900),
                                curve: Curves.easeOutCubic,
                                builder: (_, v, _) => ToonProgressBar(value: v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        StrokeText('$completed/$_levels', size: 16, stroke: Toon.orange, strokeWidth: 4),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      const rowH = 124.0;
                      const nodeS = 68.0;
                      const top = 14.0;
                      final w = c.maxWidth;
                      final xs = [w * .17, w * .5, w * .83];
                      final rows = (_levels / 3).ceil();
                      final pts = <Offset>[
                        for (var i = 0; i < _levels; i++)
                          Offset(
                            xs[(i ~/ 3).isEven ? i % 3 : 2 - i % 3],
                            top + (i ~/ 3) * rowH + nodeS / 2,
                          ),
                      ];
                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          height: top + rows * rowH,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(child: CustomPaint(painter: _TrailPainter(pts, unlockedLevel))),
                              for (var i = 0; i < _levels; i++)
                                Positioned(
                                  left: pts[i].dx - nodeS / 2,
                                  top: pts[i].dy - nodeS / 2,
                                  width: nodeS,
                                  child: PopIn(
                                    delay: Duration(milliseconds: 150 + i * 55),
                                    child: _LevelNode(
                                      size: nodeS,
                                      levelNum: i + 1,
                                      isUnlocked: i + 1 <= unlockedLevel,
                                      isCompleted: i + 1 < unlockedLevel,
                                      isCurrent: i + 1 == unlockedLevel,
                                      onTap: () => Navigator.push(
                                        context,
                                        toonRoute(
                                          ChangeNotifierProvider(
                                            create: (_) => GameController(storageService: storage, gridSize: 6),
                                            child: GameScreen(modeName: 'Level ${i + 1}'),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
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

class _TrailPainter extends CustomPainter {
  _TrailPainter(this.pts, this.unlocked);
  final List<Offset> pts;
  final int unlocked;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i], b = pts[i + 1];
      final lit = i + 2 <= unlocked; // trail between level i+1 and i+2
      if (lit) {
        // Chunky candy path: dark outline, bright core, white shine.
        canvas.drawLine(
          a, b,
          Paint()
            ..strokeWidth = 14
            ..strokeCap = StrokeCap.round
            ..color = Toon.outline,
        );
        canvas.drawLine(
          a, b,
          Paint()
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round
            ..shader = ui.Gradient.linear(a, b, [Toon.gold, Toon.orange]),
        );
        canvas.drawLine(
          a.translate(0, -2), b.translate(0, -2),
          Paint()
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: .55),
        );
        toonSparkle(canvas, Offset.lerp(a, b, .5)!, 6, Colors.white);
      } else {
        // Dotted path of little round pebbles.
        final dot = Paint()..color = Colors.white.withValues(alpha: .32);
        final path = Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy);
        for (final m in path.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 14) {
            final t = m.getTangentForOffset(d);
            if (t != null) canvas.drawCircle(t.position, 3.2, dot);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.unlocked != unlocked || old.pts != pts;
}

class _LevelNode extends StatefulWidget {
  const _LevelNode({
    required this.size,
    required this.levelNum,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isCurrent,
    required this.onTap,
  });

  final double size;
  final int levelNum;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  State<_LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<_LevelNode> with SingleTickerProviderStateMixin {
  late final AnimationController _glow =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    if (widget.isCurrent) _glow.repeat();
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isCurrent
        ? Toon.gold
        : widget.isCompleted
        ? Toon.green
        : const Color(0xFF5560A8);
    final earned = widget.isCompleted ? 3 : (widget.isCurrent ? 1 : 0);

    return TapScale(
      onTap: widget.isUnlocked ? widget.onTap : null,
      pressedScale: .92,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (widget.isCurrent)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _glow,
                      builder: (_, _) => Transform.scale(
                        scale: 1 + .35 * _glow.value,
                        child: DecoratedBox(
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Toon.gold.withValues(alpha: 1 - _glow.value), width: 3)),
                        ),
                      ),
                    ),
                  ),
                ToonMedallion(
                  color: color,
                  size: widget.size,
                  child: widget.isUnlocked
                      ? StrokeText('${widget.levelNum}', size: 26, stroke: color, strokeWidth: 6)
                      : Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: .55), size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
                  (i) => Icon(
                Icons.star_rounded,
                size: 17,
                color: i < earned ? Toon.gold : Colors.white.withValues(alpha: .3),
                shadows: const [Shadow(color: Toon.outline, offset: Offset(0, 2))],
              ),
            ),
          ),
        ],
      ),
    );
  }
}