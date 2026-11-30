import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/block_cell.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

/// Remembers which tutorials the player already saw.
/// (Uses shared_preferences directly so StorageService stays untouched.)
class TutorialStore {
  static const _prefix = 'tutorial_seen_';

  static Future<bool> isSeen(String id) async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getBool('$_prefix$id') ?? false;
    } catch (_) {
      return true; // never nag if storage fails
    }
  }

  static Future<void> markSeen(String id) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('$_prefix$id', true);
    } catch (_) {}
  }

  /// For a "Replay tutorial" button in Settings.
  static Future<void> reset(String id) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove('$_prefix$id');
    } catch (_) {}
  }
}

/// One step of the tour.
///  - [target]  : widget to spotlight (null = centred message, no spotlight)
///  - [demoTo]  : if set, an animated hand drags a gem from [target] to it
///  - body text supports `*highlight*` words coloured with [color]
class CoachStep {
  const CoachStep({
    required this.title,
    required this.body,
    this.target,
    this.demoTo,
    this.icon = Icons.auto_awesome_rounded,
    this.color = Toon.nebulaCyan,
    this.padding = 8,
  });

  final String title;
  final String body;
  final GlobalKey? target;
  final GlobalKey? demoTo;
  final IconData icon;
  final Color color;
  final double padding;
}

/// Full-screen spotlight tutorial: dark scrim with a glowing hole around the
/// element, a speech bubble with a tail, and a hand that taps or drags.
class CoachOverlay extends StatefulWidget {
  const CoachOverlay({super.key, required this.steps, required this.onDone});

  final List<CoachStep> steps;
  final VoidCallback onDone;

  @override
  State<CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<CoachOverlay> with TickerProviderStateMixin {
  int _i = 0;

  late final AnimationController _hand =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..repeat();
  late final AnimationController _pulse =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  late final AnimationController _intro =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 380))..forward();

  @override
  void dispose() {
    _hand.dispose();
    _pulse.dispose();
    _intro.dispose();
    super.dispose();
  }

  Rect? _rectOf(GlobalKey? k) {
    final ctx = k?.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    final me = context.findRenderObject() as RenderBox?;
    if (box == null || me == null || !box.hasSize || !me.hasSize) return null;
    return me.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
  }

  void _next() {
    if (_i >= widget.steps.length - 1) {
      _finish();
      return;
    }
    toonFeedback(context);
    HapticsUtils.mediumImpact();
    setState(() => _i++);
  }

  void _finish() {
    HapticsUtils.mediumImpact();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_i];
    return FadeTransition(
      opacity: CurvedAnimation(parent: _intro, curve: Curves.easeOut),
      child: LayoutBuilder(
        builder: (context, c) {
          final size = Size(c.maxWidth, c.maxHeight);
          final hole = _rectOf(step.target)?.inflate(step.padding);
          final demo = _rectOf(step.demoTo);
          final holeTarget = hole ?? Rect.fromCenter(center: size.center(Offset.zero), width: 0, height: 0);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _next,
            child: Stack(
              children: [
                Positioned.fill(
                  child: TweenAnimationBuilder<Rect?>(
                    tween: RectTween(begin: holeTarget, end: holeTarget),
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutCubic,
                    builder: (_, r, _) => AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => CustomPaint(
                        painter: _SpotPainter(r ?? holeTarget, step.color, _pulse.value),
                      ),
                    ),
                  ),
                ),
                if (hole != null) _handLayer(hole, demo, step.color),
                _bubble(step, hole, size),
              ],
            ),
          );
        },
      ),
    );
  }

  // ───────────────────────── hand ─────────────────────────

  Widget _handLayer(Rect hole, Rect? demo, Color color) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _hand,
          builder: (_, _) {
            final v = _hand.value;
            final kids = <Widget>[];
            Offset p;
            double op = 1;
            double sc = 1;
            if (demo != null) {
              // Drag demo: gem + hand travel from the piece to the board.
              final t = Curves.easeInOutCubic.transform((v / .72).clamp(0.0, 1.0).toDouble());
              p = Offset.lerp(hole.center, demo.center, t)!;
              op = v < .08 ? v / .08 : (v > .88 ? 1 - (v - .88) / .12 : 1.0);
              sc = v < .12 ? .86 : 1.0;
              kids.add(Positioned(
                left: p.dx - 18,
                top: p.dy - 18,
                child: Opacity(
                  opacity: op * .95,
                  child: Transform.scale(scale: 1 + .2 * t, child: BlockCell(color: CosmicColors.solar, size: 36)),
                ),
              ));
            } else {
              // Tap demo: hand presses while a ripple expands.
              p = hole.center;
              sc = 1 - .14 * math.max(0.0, math.sin(v * math.pi * 2));
              final r = 12 + 46 * v;
              kids.add(Positioned(
                left: p.dx - r,
                top: p.dy - r,
                child: Container(
                  width: r * 2,
                  height: r * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: (1 - v) * .85), width: 2.5),
                  ),
                ),
              ));
            }
            kids.add(Positioned(
              left: p.dx - 20,
              top: p.dy - 6,
              child: Opacity(
                opacity: op,
                child: Transform.scale(
                  scale: sc,
                  alignment: Alignment.topLeft,
                  child: const Icon(
                    Icons.touch_app_rounded,
                    size: 52,
                    color: Colors.white,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 4)),
                      Shadow(color: Toon.nebulaViolet, blurRadius: 18),
                    ],
                  ),
                ),
              ),
            ));
            return Stack(children: kids);
          },
        ),
      ),
    );
  }

  // ───────────────────────── bubble ─────────────────────────

  Widget _bubble(CoachStep step, Rect? hole, Size size) {
    const margin = 20.0;
    final last = _i == widget.steps.length - 1;

    bool below = true;
    if (hole != null) {
      final spaceBelow = size.height - hole.bottom;
      below = spaceBelow >= 250 || spaceBelow >= hole.top;
    }
    final tailX = hole == null
        ? 0.0
        : math.min(math.max(hole.center.dx - margin, 34.0), math.max(34.0, size.width - margin * 2 - 34));

    final card = _BubbleCard(
      key: ValueKey(_i),
      step: step,
      index: _i,
      count: widget.steps.length,
      last: last,
      tailX: tailX,
      tail: hole == null ? _Tail.none : (below ? _Tail.up : _Tail.down),
      onNext: _next,
      onSkip: _finish,
    );

    final animated = AnimatedSwitcher(
      duration: const Duration(milliseconds: 460),
      transitionBuilder: (child, anim) {
        final pop = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: SlideTransition(
            position: Tween<Offset>(begin: Offset(0, below ? -.1 : .1), end: Offset.zero).animate(pop),
            child: ScaleTransition(scale: Tween<double>(begin: .88, end: 1).animate(pop), child: child),
          ),
        );
      },
      child: card,
    );

    if (hole == null) {
      return Align(
        alignment: Alignment.center,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: margin), child: animated),
      );
    }
    return below
        ? Positioned(left: margin, right: margin, top: hole.bottom + 22, child: animated)
        : Positioned(left: margin, right: margin, bottom: size.height - hole.top + 22, child: animated);
  }
}

enum _Tail { none, up, down }

class _BubbleCard extends StatelessWidget {
  const _BubbleCard({
    super.key,
    required this.step,
    required this.index,
    required this.count,
    required this.last,
    required this.tailX,
    required this.tail,
    required this.onNext,
    required this.onSkip,
  });

  final CoachStep step;
  final int index;
  final int count;
  final bool last;
  final double tailX;
  final _Tail tail;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  Widget _rich() {
    final hi = Color.lerp(step.color, Colors.white, .3)!;
    final parts = step.body.split('*');
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++)
            TextSpan(
              text: parts[i],
              style: i.isOdd ? TextStyle(color: hi, fontWeight: FontWeight.w900) : null,
            ),
        ],
      ),
      style: TextStyle(color: Toon.ink.withValues(alpha: .88), fontSize: 14.5, height: 1.4, fontWeight: FontWeight.w700),
    );
  }

  Widget _tailW(bool up) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: EdgeInsets.only(left: tailX - 14),
      child: Transform.translate(
        offset: Offset(0, up ? 1.6 : -1.6),
        child: CustomPaint(size: const Size(28, 14), painter: _TailPainter(up: up, color: step.color)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tail == _Tail.up) _tailW(true),
        ToonPanel(
          radius: 26,
          borderColor: step.color.withValues(alpha: .9),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ToonBob(amplitude: 3, child: ToonMedallion(color: step.color, icon: step.icon, size: 54)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: StrokeText(step.title, size: 26, stroke: step.color, strokeWidth: 6, align: TextAlign.left),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _rich(),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 5),
                      width: i == index ? 20 : 8,
                      height: 8,
                      decoration: ShapeDecoration(
                        shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(3)),
                        color: i == index ? step.color : Colors.white.withValues(alpha: .25),
                        shadows: i == index ? [BoxShadow(color: step.color.withValues(alpha: .7), blurRadius: 8)] : null,
                      ),
                    ),
                  const Spacer(),
                  if (!last)
                    TextButton(
                      onPressed: onSkip,
                      style: TextButton.styleFrom(minimumSize: const Size(48, 40), padding: const EdgeInsets.symmetric(horizontal: 10)),
                      child: Text('SKIP',
                          style: TextStyle(color: Toon.ink.withValues(alpha: .6), fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
                    ),
                  SizedBox(
                    width: 124,
                    child: ToonButton(
                      label: last ? "LET'S GO!" : 'NEXT',
                      icon: last ? Icons.play_arrow_rounded : null,
                      colors: last
                          ? const [Color(0xFFFFD94D), Toon.orange]
                          : [Color.lerp(step.color, Colors.white, .25)!, toonDarken(step.color, .08)],
                      height: 46,
                      fontSize: 15,
                      onTap: onNext,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (tail == _Tail.down) _tailW(false),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  _TailPainter({required this.up, required this.color});
  final bool up;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final path = up
        ? (Path()
      ..moveTo(0, s.height)
      ..lineTo(s.width / 2, 0)
      ..lineTo(s.width, s.height)
      ..close())
        : (Path()
      ..moveTo(0, 0)
      ..lineTo(s.width / 2, s.height)
      ..lineTo(s.width, 0)
      ..close());
    canvas.drawPath(path, Paint()..color = const Color(0xFF241A86));
    final edge = up
        ? (Path()
      ..moveTo(0, s.height)
      ..lineTo(s.width / 2, 0)
      ..lineTo(s.width, s.height))
        : (Path()
      ..moveTo(0, 0)
      ..lineTo(s.width / 2, s.height)
      ..lineTo(s.width, 0));
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..color = color.withValues(alpha: .9),
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.up != up || old.color != color;
}

class _SpotPainter extends CustomPainter {
  _SpotPainter(this.hole, this.color, this.pulse);
  final Rect hole;
  final Color color;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final show = hole.width > 2 && hole.height > 2;
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    final rr = RRect.fromRectAndRadius(hole, const Radius.circular(24));
    if (show) path.addRRect(rr);
    canvas.drawPath(path, Paint()..color = Toon.space0.withValues(alpha: .86));
    if (!show) return;

    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = color.withValues(alpha: .2 + .22 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color.withValues(alpha: .7 + .3 * pulse),
    );
    for (final p in [hole.topLeft, hole.topRight, hole.bottomLeft, hole.bottomRight]) {
      toonSparkle(canvas, p, 6 + 2 * pulse, Colors.white.withValues(alpha: .9));
    }
  }

  @override
  bool shouldRepaint(_SpotPainter old) => old.hole != hole || old.pulse != pulse || old.color != color;
}