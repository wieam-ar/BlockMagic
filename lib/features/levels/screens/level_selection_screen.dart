import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/block_cell.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/screens/game_screen.dart';
import 'package:blockmagic/features/settings/screens/settings_screen.dart';

/// Level map: a glowing winding trail with star-shaped level nodes,
/// built entirely from widgets / painters (no baked image).
class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> with SingleTickerProviderStateMixin {
  static const int _levels = 15;

  // Optional mascot art (transparent PNG cut from the design).
  static const _mascotPoint = AppAssets.caty;
  static const _mascot = AppAssets.caty;

  // Node centres taken from the design (941 x 1672 artboard).
  static const _design = <Offset>[
    Offset(212, 495), Offset(467, 490), Offset(724, 525), // 1 2 3
    Offset(738, 695), Offset(470, 715), Offset(210, 705), // 4 5 6
    Offset(225, 865), Offset(486, 885), Offset(741, 905), // 7 8 9
    Offset(747, 1075), Offset(493, 1070), Offset(234, 1060), // 10 11 12
    Offset(243, 1235), Offset(491, 1250), Offset(749, 1270), // 13 14 15
  ];

  late final AnimationController _fx;

  @override
  void initState() {
    super.initState();
    _fx = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final unlocked = storage.getUnlockedLevel().clamp(1, _levels).toInt();
    final screenW = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: ToonBackground(
        child: Stack(
          children: [
            const Positioned.fill(child: IgnorePointer(child: _LevelDecor())),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _header(context),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _ProgressPanel(unlocked: unlocked, total: _levels),
                  ),
                  Expanded(child: _map(context, storage, unlocked)),
                ],
              ),
            ),
            // mascot + speech bubble
            Positioned(left: -10, bottom: -6, child: IgnorePointer(child: ToonBob(amplitude: 5, child: _mascotImage()))),
            Positioned(
              right: 12,
              bottom: 26,
              width: math.min(screenW * .58, 270),
              child: const PopIn(delay: Duration(milliseconds: 900), from: Offset(40, 0), child: _SpeechBubble()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mascotImage() => Image.asset(
    _mascotPoint,
    width: 165,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => Image.asset(
      _mascot,
      width: 165,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Image.asset(
        AppAssets.logoSymbol,
        width: 120,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    ),
  );

  Widget _header(BuildContext context) {
    return Row(
      children: [
        ToonIconButton(
          icon: Icons.arrow_back_rounded,
          color: Toon.purple,
          onTap: () => Navigator.maybePop(context),
        ),
        Expanded(
          child: Center(
            child: PopIn(
              from: const Offset(0, -20),
              child: Image.asset(
                AppAssets.logoFull,
                height: 84,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const AnimatedToonTitle('BLOCK NOVA', size: 32),
              ),
            ),
          ),
        ),
        ToonIconButton(
          icon: Icons.settings_rounded,
          color: Toon.purple,
          onTap: () => Navigator.push(context, toonRoute(const SettingsScreen())),
        ),
      ],
    );
  }

  Widget _map(BuildContext context, StorageService storage, int unlocked) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final nodeS = (w * .165).clamp(56.0, 84.0);
        final padTop = nodeS * .95; // room for the location pin
        const padBottom = 150.0; // room for mascot / bubble
        final avail = c.maxHeight - padTop - padBottom - nodeS;
        final span = math.max(avail, nodeS * 1.7 * 4);
        final totalH = padTop + nodeS + span + padBottom;

        final pts = <Offset>[
          for (final d in _design)
            Offset(
              w * d.dx / 941,
              padTop + nodeS * .5 + span * ((d.dy - 490) / (1270 - 490)),
            ),
        ];

        return SingleChildScrollView(
          child: SizedBox(
            height: totalH,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TrailPainter(pts: pts, unlocked: unlocked, bulge: w * .17, anim: _fx),
                  ),
                ),
                for (var i = 0; i < _levels; i++)
                  Positioned(
                    left: pts[i].dx - nodeS / 2,
                    top: pts[i].dy - nodeS / 2,
                    width: nodeS,
                    height: nodeS,
                    child: PopIn(
                      delay: Duration(milliseconds: 150 + i * 55),
                      child: _LevelNode(
                        size: nodeS,
                        levelNum: i + 1,
                        isUnlocked: i + 1 <= unlocked,
                        isCompleted: i + 1 < unlocked,
                        isCurrent: i + 1 == unlocked,
                        onTap: () async {
                          var next = i + 1;
                          while (mounted) {
                            final result = await Navigator.push(
                              context,
                              toonRoute(
                                ChangeNotifierProvider(
                                  create: (_) => GameController(storageService: storage, gridSize: 6),
                                  child: GameScreen(
                                    modeName: 'Level $next',
                                    levelNumber: next,
                                  ),
                                ),
                              ),
                            );
                            if (!mounted) return;
                            setState(() {});
                            if (result == 'next' && next < _levels) {
                              next = next + 1;
                              continue;
                            }
                            break;
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ───────────────────────────── Progress panel ─────────────────────────────

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.unlocked, required this.total});
  final int unlocked;
  final int total;

  @override
  Widget build(BuildContext context) {
    return PopIn(
      from: const Offset(0, -30),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4B2BB5), Color(0xFF26126E)],
          ),
          border: Border.all(color: const Color(0xFFA77BFF), width: 2.5),
          boxShadow: const [
            BoxShadow(color: Color(0x889B6BFF), blurRadius: 22),
            BoxShadow(color: Colors.black38, offset: Offset(0, 6), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            ToonBob(
              child: Image.asset(
                AppAssets.trophy,
                width: 66,
                height: 66,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(Icons.emoji_events_rounded, color: Toon.gold, size: 56),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PROGRESS',
                    style: TextStyle(color: Color(0xFFD7C9FF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: .6),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Level $unlocked unlocked',
                      style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 7),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: unlocked / total),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => _Bar(value: v),
                  ),
                ],
              ),
            ),
            Container(
              width: 2,
              height: 56,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(
              width: 88,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: '$unlocked',
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFB300),
                        shadows: [Shadow(color: Toon.outline, offset: Offset(0, 3))],
                      ),
                    ),
                    TextSpan(
                      text: '/$total',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFD27A),
                        shadows: [Shadow(color: Toon.outline, offset: Offset(0, 2))],
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      decoration: BoxDecoration(
        color: const Color(0xFF1A0E55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF5B3BD0), width: 1.5),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE066), Color(0xFFFFA800)],
              ),
              boxShadow: const [BoxShadow(color: Color(0x88FFD43B), blurRadius: 8)],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Speech bubble ─────────────────────────────

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B34C9), Color(0xFF38189A)],
        ),
        border: Border.all(color: const Color(0xFF9B6BFF), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x667B4DFF), blurRadius: 16),
          BoxShadow(color: Colors.black38, offset: Offset(0, 4), blurRadius: 8),
        ],
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'Complete all levels and become a block master!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.25, fontWeight: FontWeight.w800),
            ),
          ),
          SizedBox(width: 6),
          Icon(Icons.star_rounded, color: Color(0xFFFFD43B), size: 26, shadows: [Shadow(color: Toon.outline, offset: Offset(0, 2))]),
        ],
      ),
    );
  }
}

// ───────────────────────────── Trail ─────────────────────────────

class _TrailPainter extends CustomPainter {
  _TrailPainter({required this.pts, required this.unlocked, required this.bulge, required this.anim})
      : super(repaint: anim);

  final List<Offset> pts;
  final int unlocked;
  final double bulge;
  final Animation<double> anim;

  Path _build(int from, int to) {
    final p = Path()..moveTo(pts[from].dx, pts[from].dy);
    for (var i = from; i < to; i++) {
      final a = pts[i], b = pts[i + 1];
      if (i ~/ 3 == (i + 1) ~/ 3) {
        final mx = (a.dx + b.dx) / 2;
        p.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy); // gentle S between neighbours
      } else {
        final d = ((i ~/ 3).isEven ? 1 : -1) * bulge; // swing around the edge to the next row
        p.cubicTo(a.dx + d, a.dy, b.dx + d, b.dy, b.dx, b.dy);
      }
    }
    return p;
  }

  void _stroke(Canvas canvas, Path path, Size size, {required bool dim, required double pulse}) {
    final k = dim ? .6 : 1.0;
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9)
        ..color = const Color(0xFFFF9A1F).withValues(alpha: (dim ? .22 : .30 + .18 * pulse)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [const Color(0xFFFFE566).withValues(alpha: k), const Color(0xFFFFA21F).withValues(alpha: k)],
        ),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: dim ? .25 : .6),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = .5 + .5 * math.sin(anim.value * math.pi * 2);
    _stroke(canvas, _build(0, pts.length - 1), size, dim: true, pulse: pulse);

    final litCount = unlocked.clamp(1, pts.length);
    if (litCount > 1) {
      final lit = _build(0, litCount - 1);
      _stroke(canvas, lit, size, dim: false, pulse: pulse);
      // travelling sparkle along the lit part
      for (final m in lit.computeMetrics()) {
        final t = m.getTangentForOffset(m.length * anim.value);
        if (t != null) toonSparkle(canvas, t.position, 7, Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.unlocked != unlocked || old.pts != pts || old.bulge != bulge;
}

// ───────────────────────────── Level node ─────────────────────────────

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
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.isCurrent) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _miniStar(double sz, bool on) => Icon(
    Icons.star_rounded,
    size: sz,
    color: on ? const Color(0xFFFFD43B) : const Color(0xFF8A8FE0).withValues(alpha: .55),
    shadows: const [Shadow(color: Color(0xFF241060), offset: Offset(0, 2))],
  );

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final s = widget.size;
    final locked = !widget.isUnlocked;
    final earned = storage.getLevelStars(widget.levelNum);

    final top = locked ? const Color(0xFF6A6FD8) : (widget.isCurrent ? const Color(0xFFFFE066) : const Color(0xFFFFD84D));
    final bottom = locked ? const Color(0xFF3B3F9E) : const Color(0xFFFFA800);

    return TapScale(
      onTap: widget.isUnlocked ? widget.onTap : null,
      pressedScale: .92,
      child: SizedBox(
        width: s,
        height: s,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // radiant burst for the current level
            if (widget.isCurrent)
              Positioned(
                left: -s * .5,
                top: -s * .5,
                width: s * 2,
                height: s * 2,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) => Opacity(
                      opacity: .55 + .45 * _pulse.value,
                      child: Transform.scale(
                        scale: .92 + .12 * _pulse.value,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [Color(0xAAFFD43B), Color(0x00FFD43B)]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // the star body
            Positioned.fill(
              child: CustomPaint(painter: _StarPainter(top: top, bottom: bottom, glow: widget.isCurrent)),
            ),
            // number (+ lock)
            if (!locked)
              Align(
                alignment: const Alignment(0, -.12),
                child: Text(
                  '${widget.levelNum}',
                  style: TextStyle(fontSize: s * .40, fontWeight: FontWeight.w900, color: const Color(0xFF3A1670), height: 1),
                ),
              )
            else ...[
              Align(
                alignment: const Alignment(0, -.30),
                child: Text(
                  '${widget.levelNum}',
                  style: TextStyle(fontSize: s * .27, fontWeight: FontWeight.w900, color: Colors.white.withValues(alpha: .92), height: 1),
                ),
              ),
              Align(
                alignment: const Alignment(0, .52),
                child: Icon(
                  Icons.lock_rounded,
                  size: s * .36,
                  color: const Color(0xFFEDE8FF),
                  shadows: const [Shadow(color: Color(0xFF241060), offset: Offset(0, 2))],
                ),
              ),
            ],
            // mini stars along the bottom
            Align(
              alignment: const Alignment(0, 1.02),
              child: Transform.translate(
                offset: Offset(0, s * .06),
                child: locked
                    ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [_miniStar(s * .24, false), SizedBox(width: s * .30), _miniStar(s * .24, false)],
                )
                    : Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _miniStar(s * .24, earned >= 1),
                    Padding(padding: EdgeInsets.only(top: s * .06), child: _miniStar(s * .30, earned >= 2)),
                    _miniStar(s * .24, earned >= 3),
                  ],
                ),
              ),
            ),
            // location pin
            if (widget.isCurrent)
              Positioned(
                top: -s * .62,
                left: 0,
                right: 0,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, _) => Transform.translate(
                    offset: Offset(0, -5 * _pulse.value),
                    child: Icon(
                      Icons.location_on_rounded,
                      size: s * .56,
                      color: const Color(0xFFFFA000),
                      shadows: const [Shadow(color: Color(0xFF241060), offset: Offset(0, 2), blurRadius: 2)],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chunky rounded star: dark outline, gradient body, soft gloss.
class _StarPainter extends CustomPainter {
  _StarPainter({required this.top, required this.bottom, required this.glow});
  final Color top;
  final Color bottom;
  final bool glow;

  Path _star(Offset c, double outer, double inner) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final r = i.isEven ? outer : inner;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final roundW = s * .16;
    const outlineW = 4.0;
    final outer = s * .5 - roundW / 2 - outlineW - 1;
    final c = Offset(s / 2, s / 2 + outer * .10);
    final path = _star(c, outer, outer * .60);

    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = roundW + 16
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..color = const Color(0xFFFFC21F).withValues(alpha: .75),
      );
    }

    final outline = Paint()..color = const Color(0xFF241060);
    canvas.drawPath(path, outline);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = roundW + outlineW * 2
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF241060),
    );

    final shader = ui.Gradient.linear(Offset(0, c.dy - outer), Offset(0, c.dy + outer), [top, bottom]);
    canvas.drawPath(path, Paint()..shader = shader);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = roundW
        ..strokeJoin = StrokeJoin.round
        ..shader = shader,
    );

    // gloss
    final gloss = _star(c.translate(0, -outer * .12), outer * .62, outer * .38);
    canvas.drawPath(
      gloss,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = roundW * .55
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: .20),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.top != top || old.bottom != bottom || old.glow != glow;
}

// ───────────────────────────── Decor ─────────────────────────────

class _LevelDecor extends StatefulWidget {
  const _LevelDecor();

  @override
  State<_LevelDecor> createState() => _LevelDecorState();
}

class _LevelDecorState extends State<_LevelDecor> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static const _tri = [Offset(0, 0), Offset(0, 1), Offset(1, 1)];
  static const _sq = [Offset(0, 0), Offset(1, 0), Offset(0, 1), Offset(1, 1)];

  // x, y, cells, colour index, tilt, phase, cell size, opacity
  static const _pieces = <(double, double, List<Offset>, int, double, double, double, double)>[
    (.90, .255, _tri, 1, .45, 1.6, 24, .95),
    (.04, .725, _tri, 0, .35, 2.2, 24, .95),
    (.89, .805, _tri, 0, -.40, 4.0, 26, .95),
    (.03, .625, _sq, 4, -.2, 0.5, 14, .45),
    (.93, .655, _sq, 4, .3, 3.0, 16, .45),
    (.67, .845, _sq, 4, -.3, 5.0, 16, .45),
  ];

  // x, y, size, phase
  static const _sparks = <(double, double, double, double)>[
    (.70, .075, 22, 0.0),
    (.955, .145, 18, 1.4),
    (.065, .255, 22, 2.6),
    (.36, .26, 14, 3.3),
    (.055, .50, 16, .7),
    (.37, .60, 20, 4.1),
    (.055, .68, 14, 1.9),
    (.20, .88, 12, 5.0),
  ];

  // small golden stars
  static const _stars = <(double, double, double, double)>[
    (.93, .475, 24, 0.9),
    (.095, .595, 26, 2.4),
    (.885, .715, 24, 4.2),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = CosmicColors.all;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        return AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = _c.value * math.pi * 2;
            double tw(double ph) => (math.sin(t * 2 + ph) + 1) / 2;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _CloudsPainter())),
                Positioned(left: -80, top: h * .085, child: const _Planet(size: 220, ring: false)),
                Positioned(right: -6, top: h * .085, child: const _Planet(size: 104, ring: true)),
                for (final s in _sparks)
                  Positioned(
                    left: w * s.$1,
                    top: h * s.$2,
                    child: Opacity(
                      opacity: .45 + .55 * tw(s.$4),
                      child: Transform.scale(
                        scale: .8 + .3 * tw(s.$4),
                        child: SizedBox(
                          width: s.$3,
                          height: s.$3,
                          child: CustomPaint(painter: _SparklePainter(const Color(0xFFFFD43B))),
                        ),
                      ),
                    ),
                  ),
                for (final s in _stars)
                  Positioned(
                    left: w * s.$1,
                    top: h * s.$2,
                    child: Opacity(
                      opacity: .6 + .4 * tw(s.$4),
                      child: Icon(
                        Icons.star_rounded,
                        size: s.$3,
                        color: const Color(0xFFFFD43B),
                        shadows: const [Shadow(color: Color(0xFFFFA800), blurRadius: 8)],
                      ),
                    ),
                  ),
                for (final p in _pieces)
                  Positioned(
                    left: w * p.$1,
                    top: h * p.$2 + math.sin(t * 2 + p.$6) * 7,
                    child: Transform.rotate(
                      angle: p.$5 + math.sin(t + p.$6) * .07,
                      child: Opacity(
                        opacity: p.$8,
                        child: _PieceWidget(cells: p.$3, color: colors[p.$4 % colors.length], cell: p.$7),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PieceWidget extends StatelessWidget {
  const _PieceWidget({required this.cells, required this.color, required this.cell});
  final List<Offset> cells;
  final Color color;
  final double cell;

  @override
  Widget build(BuildContext context) {
    final maxX = cells.map((c) => c.dx).reduce(math.max) + 1;
    final maxY = cells.map((c) => c.dy).reduce(math.max) + 1;
    return SizedBox(
      width: maxX * cell,
      height: maxY * cell,
      child: Stack(
        children: [
          for (final c in cells) Positioned(left: c.dx * cell, top: c.dy * cell, child: BlockCell(color: color, size: cell)),
        ],
      ),
    );
  }
}

class _Planet extends StatelessWidget {
  const _Planet({required this.size, required this.ring});
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _PlanetPainter(ring)));
}

class _PlanetPainter extends CustomPainter {
  _PlanetPainter(this.ring);
  final bool ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * (ring ? .36 : .5);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.4, -.4),
          colors: [Color(0xFF9B6BFF), Color(0xFF4B2BB5), Color(0xFF1D0F5E)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final crater = Paint()..color = Colors.white.withValues(alpha: .07);
    canvas.drawCircle(c + Offset(-r * .3, -r * .1), r * .22, crater);
    canvas.drawCircle(c + Offset(r * .3, r * .3), r * .15, crater);
    canvas.drawCircle(c + Offset(r * .1, -r * .45), r * .1, crater);
    if (ring) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-.35);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: size.width * .98, height: size.width * .3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFD7C4FF).withValues(alpha: .6),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, cx = w / 2, cy = h / 2;
    final p = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx, cy, w, cy)
      ..quadraticBezierTo(cx, cy, cx, h)
      ..quadraticBezierTo(cx, cy, 0, cy)
      ..quadraticBezierTo(cx, cy, cx, 0)
      ..close();
    canvas.drawPath(p, Paint()..color = color.withValues(alpha: .35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CloudsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final back = Paint()..color = const Color(0x447B4DFF);
    final front = Paint()..color = const Color(0x779B6BFF);
    final base = size.height;
    void puff(Paint p, double cx, double cy, double r) => canvas.drawCircle(Offset(size.width * cx, base - cy), r, p);

    puff(back, .03, 420, 70);
    puff(back, .97, 520, 80);
    puff(back, .05, 170, 80);
    puff(back, .95, 200, 90);
    puff(front, .00, 40, 90);
    puff(front, .30, 10, 80);
    puff(front, .62, 0, 90);
    puff(front, 1.0, 45, 95);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}