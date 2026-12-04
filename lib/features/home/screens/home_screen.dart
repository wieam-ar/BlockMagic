import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/widgets/block_cell.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/screens/game_screen.dart';
import 'package:blockmagic/features/levels/screens/level_selection_screen.dart';
import 'package:blockmagic/features/settings/screens/settings_screen.dart';
import 'package:blockmagic/features/statistics/screens/statistics_screen.dart';

/// 12450 -> "12,450"
String _fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Optional: a transparent PNG of the mascot (cut from the design).
  // If missing, the logo symbol is used instead.
  static const _mascotAsset = AppAssets.caty;

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final bestScore = storage.getBestScore();
    final totalGames = storage.getTotalGames();
    final linesCleared = storage.getLinesCleared();

    return Scaffold(
      body: ToonBackground(
        child: Stack(
          children: [
            const Positioned.fill(child: IgnorePointer(child: _HomeDecor())),
            Positioned(
              left: -12,
              bottom: -8,
              child: IgnorePointer(child: ToonBob(amplitude: 5, child: _mascot())),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Column(
                  children: [
                    _header(context),
                    const SizedBox(height: 10),
                    _StatsPanel(best: bestScore, games: totalGames, lines: linesCleared),
                    const SizedBox(height: 16),
                    const _ChooseTitle(),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 140),
                        children: [
                          _ModeCard(
                            index: 0,
                            title: 'Classic Mode',
                            subtitle: 'Endless puzzle.\nBeat your high score.',
                            asset: AppAssets.blocksCluster,
                            icon: Icons.grid_view_rounded,
                            colors: const [Color(0xFF4FC3FF), Color(0xFF1F5BFF)],
                            onTap: () => _openGame(context, storage, 'Classic Mode'),
                          ),
                          _ModeCard(
                            index: 1,
                            title: 'Level Mode',
                            subtitle: 'Progress through\nchallenging stages.',
                            asset: AppAssets.badgeStar,
                            icon: Icons.stars_rounded,
                            colors: const [Color(0xFFFFC63D), Color(0xFFFF8A00)],
                            onTap: () => Navigator.push(context, toonRoute(const LevelSelectionScreen())),
                          ),
                          _ModeCard(
                            index: 2,
                            title: 'Challenge Mode',
                            subtitle: 'Special missions and\ntight board pressure.',
                            asset: AppAssets.rocket,
                            icon: Icons.rocket_launch_rounded,
                            colors: const [Color(0xFFB45CFF), Color(0xFF6A1FE0)],
                            onTap: () => _openGame(context, storage, 'Challenge Mode'),
                          ),
                          _ModeCard(
                            index: 3,
                            title: 'Daily Challenge',
                            subtitle: 'Come back daily for\nfresh rewards.',
                            asset: AppAssets.chest,
                            icon: Icons.calendar_month_rounded,
                            colors: const [Color(0xFF5BE04F), Color(0xFF179B3C)],
                            onTap: () => _openGame(context, storage, 'Daily Challenge'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mascot() => Image.asset(
    _mascotAsset,
    width: 170,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => Image.asset(
      AppAssets.logoSymbol,
      width: 120,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  );

  Widget _header(BuildContext context) {
    return Row(
      children: [
        ToonIconButton(
          icon: Icons.bar_chart_rounded,
          color: Toon.purple,
          onTap: () => Navigator.push(context, toonRoute(const StatisticsScreen())),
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

// ───────────────────────────── Stats panel ─────────────────────────────

class _StatsPanel extends StatelessWidget {
  const _StatsPanel({required this.best, required this.games, required this.lines});
  final int best;
  final int games;
  final int lines;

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
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BEST SCORE',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.6),
                  ),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: best),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: StrokeText(_fmt(v), size: 34, color: Toon.gold, stroke: Toon.outline, strokeWidth: 6),
                    ),
                  ),
                ],
              ),
            ),
            _divider(),
            Expanded(
              flex: 2,
              child: _StatColumn(icon: Icons.sports_esports_rounded, color: const Color(0xFFB9C7FF), label: 'GAMES', value: _fmt(games)),
            ),
            _divider(),
            Expanded(
              flex: 3,
              child: _StatColumn(icon: Icons.view_week_rounded, color: const Color(0xFF6BFF5A), label: 'LINES', value: _fmt(lines)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
    width: 2,
    height: 56,
    margin: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(2)),
  );
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.icon, required this.color, required this.label, required this.value});
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .8)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }
}

// ───────────────────────────── "Choose a mode" ─────────────────────────────

class _ChooseTitle extends StatelessWidget {
  const _ChooseTitle();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            _Sparks(),
            SizedBox(width: 12),
            AnimatedToonTitle('CHOOSE A MODE', size: 24, delay: Duration(milliseconds: 250), stroke: Toon.nebulaCyan),
            SizedBox(width: 12),
            _Sparks(flip: true),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          width: 170,
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: const LinearGradient(colors: [Color(0x00FFD43B), Color(0xFFFFD43B), Color(0x00FFD43B)]),
          ),
        ),
      ],
    );
  }
}

class _Sparks extends StatelessWidget {
  const _Sparks({this.flip = false});
  final bool flip;

  Widget _dash(double angle) => Transform.rotate(
    angle: angle,
    child: Container(
      width: 16,
      height: 5,
      decoration: BoxDecoration(color: const Color(0xFFFFD43B), borderRadius: BorderRadius.circular(5)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Transform.flip(
      flipX: flip,
      child: SizedBox(
        width: 26,
        height: 30,
        child: Stack(
          children: [
            Positioned(left: 4, top: 0, child: _dash(.9)),
            Positioned(left: 0, top: 12, child: _dash(.1)),
            Positioned(left: 4, top: 24, child: _dash(-.7)),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Mode card ─────────────────────────────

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
    final edge = toonDarken(c2, .3);
    const outerR = 46.0;
    final faceR = BorderRadius.circular(outerR - 3);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PopIn(
        delay: Duration(milliseconds: 250 + index * 120),
        from: Offset(index.isEven ? -70 : 70, 0),
        child: TapScale(
          onTap: onTap,
          pressedScale: .97,
          child: Container(
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(outerR),
              border: Border.all(color: Toon.outline, width: 3),
              boxShadow: [
                BoxShadow(color: c1.withValues(alpha: .55), blurRadius: 24, spreadRadius: 1),
                const BoxShadow(color: Colors.black38, offset: Offset(0, 6), blurRadius: 10),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                borderRadius: faceR,
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c1, c2]),
              ),
              child: ClipRRect(
                borderRadius: faceR,
                child: Stack(
                  children: [
                    // top gloss
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 46,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.white.withValues(alpha: .38), Colors.white.withValues(alpha: .02)],
                          ),
                        ),
                      ),
                    ),
                    // soft bubble
                    Positioned(
                      right: -30,
                      bottom: -44,
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)),
                      ),
                    ),
                    // inner light border
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: faceR,
                          border: Border.all(color: Colors.white.withValues(alpha: .35), width: 2),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 76,
                            height: 76,
                            child: ToonBob(
                              phase: (index * .25) % 1,
                              child: Image.asset(
                                asset,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(icon, color: Colors.white, size: 52),
                              ),
                            ),
                          ),
                          Container(
                            width: 2,
                            height: 58,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .35),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: StrokeText(
                                    title.toUpperCase(),
                                    size: 21,
                                    color: Colors.white,
                                    stroke: edge,
                                    strokeWidth: 6,
                                    align: TextAlign.left,
                                    letterSpacing: .8,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                    shadows: [Shadow(color: Colors.black38, offset: Offset(0, 1.5))],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [toonLighten(c2, .05), toonDarken(c2, .18)],
                              ),
                              border: Border.all(color: Colors.white.withValues(alpha: .92), width: 3),
                              boxShadow: [
                                BoxShadow(color: edge, offset: const Offset(0, 3)),
                                BoxShadow(color: Colors.white.withValues(alpha: .22), blurRadius: 8),
                              ],
                            ),
                            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 34),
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

// ───────────────────────────── Decor (planets, stars, floating blocks) ─────────────────────────────

class _HomeDecor extends StatefulWidget {
  const _HomeDecor();

  @override
  State<_HomeDecor> createState() => _HomeDecorState();
}

class _HomeDecorState extends State<_HomeDecor> with SingleTickerProviderStateMixin {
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

  // (x, y fractions, shape, colour index, tilt, phase, cell size)
  static const _tri = [Offset(0, 0), Offset(0, 1), Offset(1, 1)];
  static const _tee = [Offset(0, 0), Offset(1, 0), Offset(2, 0), Offset(1, 1)];
  static const _sq = [Offset(0, 0), Offset(1, 0), Offset(0, 1), Offset(1, 1)];

  static const _pieces = <_PieceSpec>[
    _PieceSpec(.02, .33, _tri, 0, -.35, 0.0, 26),
    _PieceSpec(.86, .31, _tri, 1, .45, 1.6, 26),
    _PieceSpec(.03, .45, _tri, 2, .30, 3.1, 22),
    _PieceSpec(.89, .46, _sq, 3, -.25, 4.5, 18),
    _PieceSpec(.02, .74, _tri, 0, .35, 2.2, 24),
    _PieceSpec(.60, .86, _tri, 1, -.40, 5.0, 28),
    _PieceSpec(.52, .92, _sq, 2, .30, 0.8, 18),
    _PieceSpec(.86, .80, _sq, 3, -.30, 3.8, 28),
  ];

  static const _stars = <(double, double, double, double)>[
    (.10, .04, 18, 0.0),
    (.74, .08, 22, 1.4),
    (.94, .21, 16, 2.6),
    (.04, .22, 14, 3.3),
    (.06, .56, 16, 0.7),
    (.92, .60, 18, 2.0),
    (.05, .59, 24, 4.1),
    (.93, .64, 24, 5.2),
    (.76, .76, 16, 1.0),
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
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _CloudsPainter())),
                // planets
                Positioned(left: -70, top: h * .09, child: const _Planet(size: 200, ring: false)),
                Positioned(right: -8, top: h * .10, child: const _Planet(size: 92, ring: true)),
                // twinkling sparkles
                for (final s in _stars)
                  Positioned(
                    left: w * s.$1,
                    top: h * s.$2,
                    child: Opacity(
                      opacity: .45 + .55 * (math.sin(t * 2 + s.$4) + 1) / 2,
                      child: Transform.scale(
                        scale: .8 + .3 * (math.sin(t * 2 + s.$4) + 1) / 2,
                        child: SizedBox(
                          width: s.$3,
                          height: s.$3,
                          child: CustomPaint(painter: _SparklePainter(const Color(0xFFFFD43B))),
                        ),
                      ),
                    ),
                  ),
                // floating blocks
                for (final p in _pieces)
                  Positioned(
                    left: w * p.x,
                    top: h * p.y + math.sin(t * 2 + p.phase) * 7,
                    child: Transform.rotate(
                      angle: p.tilt + math.sin(t + p.phase) * .07,
                      child: _PieceWidget(cells: p.cells, color: colors[p.color % colors.length], cell: p.cell),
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

class _PieceSpec {
  final double x, y;
  final List<Offset> cells;
  final int color;
  final double tilt, phase, cell;
  const _PieceSpec(this.x, this.y, this.cells, this.color, this.tilt, this.phase, this.cell);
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
    return Opacity(
      opacity: .95,
      child: SizedBox(
        width: maxX * cell,
        height: maxY * cell,
        child: Stack(
          children: [
            for (final c in cells)
              Positioned(left: c.dx * cell, top: c.dy * cell, child: BlockCell(color: color, size: cell)),
          ],
        ),
      ),
    );
  }
}

class _Planet extends StatelessWidget {
  const _Planet({required this.size, required this.ring});
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _PlanetPainter(ring)));
}

class _PlanetPainter extends CustomPainter {
  _PlanetPainter(this.ring);
  final bool ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * (ring ? .36 : .5);
    final body = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.4, -.4),
        colors: [Color(0xFF9B6BFF), Color(0xFF4B2BB5), Color(0xFF1D0F5E)],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, body);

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
    final back = Paint()..color = const Color(0xFF010154);
    final front = Paint()..color = const Color(0xFF1600D0);
    final base = size.height;
    void puff(Paint p, double cx, double cy, double r) => canvas.drawCircle(Offset(size.width * cx, base - cy), r, p);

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