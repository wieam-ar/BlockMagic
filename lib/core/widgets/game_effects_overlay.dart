import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_event_manager.dart';

/// Renders the active [GameEvent] above the gameplay.
///
/// - Never blocks touches (everything is wrapped in [IgnorePointer]).
/// - One event at a time: priority is decided by [GameEventManager].
/// - Intensity scales everything: text size, particles, rings, edge glow.
/// - Mascot appears only when `event.showMascot` is true (big moments only).
/// - Particles + rings + glow live in ONE CustomPainter driven by ONE
///   controller, so there are no widget rebuilds while animating.
class GameEffectsOverlay extends StatefulWidget {
  const GameEffectsOverlay({super.key, required this.eventManager});

  final GameEventManager eventManager;

  @override
  State<GameEffectsOverlay> createState() => _GameEffectsOverlayState();
}

class _GameEffectsOverlayState extends State<GameEffectsOverlay> with SingleTickerProviderStateMixin {
  // Tune the layout here (Alignment.y: -1 top … 1 bottom).
  static const double _titleY = -0.10;

  late final AnimationController _c = AnimationController(vsync: this)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.eventManager.clearActiveEvent();
    });

  GameEvent? _event;
  List<_Fx> _fx = const [];
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    widget.eventManager.addListener(_onManager);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onManager());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(AppAssets.caty), context, onError: (_, _) {});
    }
  }

  @override
  void didUpdateWidget(covariant GameEffectsOverlay old) {
    super.didUpdateWidget(old);
    if (old.eventManager != widget.eventManager) {
      old.eventManager.removeListener(_onManager);
      widget.eventManager.addListener(_onManager);
    }
  }

  @override
  void dispose() {
    widget.eventManager.removeListener(_onManager);
    _c.dispose();
    super.dispose();
  }

  void _onManager() {
    if (!mounted) return;
    // Never call setState while the framework is building/laying out.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onManager());
      return;
    }
    final e = widget.eventManager.activeEvent;
    if (e == null) {
      if (_event != null) {
        _c.stop();
        setState(() => _event = null);
      }
      return;
    }
    if (_event?.id == e.id) return;
    _play(e);
  }

  void _play(GameEvent e) {
    setState(() {
      _event = e;
      _fx = _buildFx(e);
    });
    // Higher intensity lives a little longer, but never drags on.
    _c.duration = Duration(milliseconds: (1100 + e.intensity * 450).round());
    _c.forward(from: 0);

    if (e.intensity >= 2.2) HapticsUtils.heavyImpact();
    if (e.type == GameEventType.newRecord) {
      try {
        context.read<AudioService>().play(Sfx.win);
      } catch (_) {}
    }
  }

  // ───────────────────────── particles ─────────────────────────

  List<_Fx> _buildFx(GameEvent e) {
    final rng = math.Random(e.id.hashCode);
    final k = e.intensity;
    final palette = <Color>[
      e.color,
      toonLighten(e.color, .22),
      Colors.white,
      if (e.type == GameEventType.newRecord) ...[Toon.gold, Toon.orange, Toon.pink] else ...Toon.prism,
    ];
    final burst = (10 + 10 * k).round().clamp(10, 40);
    final list = <_Fx>[];
    for (var i = 0; i < burst; i++) {
      list.add(_Fx(
        kind: i.isEven ? 1 : 0,
        angle: rng.nextDouble() * math.pi * 2,
        speed: (70 + rng.nextDouble() * 110) * (.8 + k * .22),
        size: 3 + rng.nextDouble() * 4 + k,
        delay: .04 + rng.nextDouble() * .08,
        life: .5 + rng.nextDouble() * .25,
        spin: rng.nextDouble() * math.pi * 2,
        x: 0,
        color: palette[rng.nextInt(palette.length)],
      ));
    }
    // Golden confetti rain only for the biggest achievement.
    if (e.type == GameEventType.newRecord || e.type == GameEventType.perfect) {
      for (var i = 0; i < 26; i++) {
        list.add(_Fx(
          kind: 2,
          angle: 0,
          speed: .75 + rng.nextDouble() * .5,
          size: 5 + rng.nextDouble() * 4,
          delay: .05 + rng.nextDouble() * .3,
          life: .5 + rng.nextDouble() * .2,
          spin: (rng.nextDouble() - .5) * 14,
          x: rng.nextDouble(),
          color: palette[rng.nextInt(palette.length)],
        ));
      }
    }
    return list;
  }

  // ───────────────────────── build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final e = _event;
    if (e == null) return const SizedBox.shrink();
    final w = MediaQuery.sizeOf(context).width;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _FxPainter(t: _c, event: e, fx: _fx, originY: .5 + _titleY / 2),
              size: Size.infinite,
            ),
          ),
          if (e.showMascot) _banner(e, w),
          _title(e),
        ],
      ),
    );
  }

  /// 0→1 over the entrance, and 0→1 over the exit.
  double get _enter => (_c.value / .18).clamp(0.0, 1.0).toDouble();
  double get _exit => ((_c.value - .8) / .2).clamp(0.0, 1.0).toDouble();

  Widget _title(GameEvent e) {
    final k = e.intensity;
    final edge = toonDarken(e.color, .3);
    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!e.showMascot && k >= 1.5)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ToonMedallion(color: e.color, icon: e.icon, asset: e.asset, size: 46 + k * 6),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: StrokeText(e.title, size: 24 + k * 7, color: e.color, stroke: edge, strokeWidth: 9),
          ),
          if (k >= 1.8 && !e.showMascot)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Toon.outline.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: e.color.withValues(alpha: .8), width: 1.8),
                ),
                child: Text(
                  e.subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Toon.ink, fontSize: 12.5, fontWeight: FontWeight.w800, height: 1.2),
                ),
              ),
            ),
        ],
      ),
    );

    return Align(
      alignment: Alignment(0, _titleY),
      child: AnimatedBuilder(
        animation: _c,
        child: child,
        builder: (_, child) {
          final t = _c.value;
          final pop = .4 + .6 * Curves.elasticOut.transform(_enter);
          final hold = (_enter >= 1 && _exit == 0) ? 1.0 : 0.0;
          final pulse = 1 + .02 * k * math.sin(t * math.pi * 10) * hold;
          final x = _exit;
          return Opacity(
            opacity: (Curves.easeOut.transform((t / .12).clamp(0.0, 1.0).toDouble()) * (1 - Curves.easeIn.transform(x))).clamp(0.0, 1.0).toDouble(),
            child: Transform.translate(
              offset: Offset(0, -34 * x),
              child: Transform.scale(scale: pop * pulse * (1 + .15 * x), child: child),
            ),
          );
        },
      ),
    );
  }

  /// Cat + pink jelly banner that rises from the bottom, bounces, then drops away.
  Widget _banner(GameEvent e, double screenW) {
    final bw = math.min(screenW - 28, 420.0);
    final cat = math.min(bw * .40, 150.0);
    const pink = Color(0xFFFF5CB8);
    final edge = toonDarken(pink, .28);
    final badge = switch (e.mascotMood) {
      MascotMood.celebrate => Icons.celebration_rounded,
      MascotMood.excited => Icons.bolt_rounded,
      MascotMood.surprised => Icons.priority_high_rounded,
      MascotMood.happy => Icons.favorite_rounded,
    };
    final bottomPad = MediaQuery.paddingOf(context).bottom + 130;

    // Static parts (built once per event).
    final bannerBody = Positioned(
      left: cat * .55,
      right: 0,
      bottom: 0,
      height: cat * .8,
      child: Container(
        padding: EdgeInsets.fromLTRB(cat * .62, 8, 16, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF9BDA), pink],
          ),
          border: Border.all(color: Toon.outline, width: 3),
          boxShadow: [
            BoxShadow(color: edge, offset: const Offset(0, 5)),
            BoxShadow(color: pink.withValues(alpha: .45), blurRadius: 22, offset: const Offset(0, 8)),
          ],
        ),
        child: Stack(
          children: [
            // gloss strip
            Positioned(
              top: 0,
              left: 8,
              right: 40,
              child: Container(
                height: 7,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .45), borderRadius: BorderRadius.circular(8)),
              ),
            ),
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: bw - cat * .62 - 60),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StrokeText(e.subtitle,
                          size: 19, color: Colors.white, stroke: const Color(0xFF8A2A64), strokeWidth: 6, align: TextAlign.left, maxLines: 2),
                      if ((e.scoreGained ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: StrokeText('+${e.scoreGained}', size: 20, color: Toon.gold, stroke: const Color(0xFF8A2A64), strokeWidth: 6),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final badgeW = Positioned(
      right: 10,
      top: cat * .02,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: e.color,
          border: Border.all(color: Toon.outline, width: 2.5),
          boxShadow: [BoxShadow(color: toonDarken(e.color, .3), offset: const Offset(0, 3))],
        ),
        child: Icon(badge, color: Colors.white, size: 20),
      ),
    );

    final catImg = Image.asset(
      AppAssets.caty,
      width: cat * 1.12,
      height: cat * 1.0,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => Icon(Icons.pets_rounded, color: Toon.ink, size: cat * .6),
    );

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPad),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final rise = 1 - Curves.easeOutBack.transform(_enter); // 1 → 0
            final x = _exit;
            final t = _c.value;
            final active = (_enter >= 1 && x == 0) ? 1.0 : 0.0;

            double dy = 0, rot = -.06, scale = 1;
            switch (e.mascotMood) {
              case MascotMood.celebrate:
                dy = -math.sin(t * math.pi * 6).abs() * 26 * active;
                rot += math.sin(t * math.pi * 12) * .07 * active;
              case MascotMood.excited:
                rot += math.sin(t * math.pi * 18) * .09 * active;
                scale = 1 + .05 * math.sin(t * math.pi * 12) * active;
              case MascotMood.surprised:
                scale = 1 + .12 * active;
                rot += math.sin(t * math.pi * 28) * .03 * (t < .4 ? 1 : 0);
              case MascotMood.happy:
                dy = math.sin(t * math.pi * 6) * 5 * active;
            }

            return Opacity(
              opacity: (1 - Curves.easeIn.transform(x)).clamp(0.0, 1.0).toDouble(),
              child: Transform.translate(
                offset: Offset(0, rise * 280 + x * 220),
                child: SizedBox(
                  width: bw,
                  height: cat * .8 + cat * .28,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      bannerBody,
                      badgeW,
                      // The cat leans out of the banner, bouncing per mood.
                      Positioned(
                        left: -4,
                        bottom: -6,
                        child: Transform.translate(
                          offset: Offset(0, dy),
                          child: Transform.rotate(
                            angle: rot,
                            alignment: Alignment.bottomCenter,
                            child: Transform.scale(scale: scale, alignment: Alignment.bottomCenter, child: catImg),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ───────────────────────── painter ─────────────────────────

class _Fx {
  const _Fx({
    required this.kind,
    required this.angle,
    required this.speed,
    required this.size,
    required this.delay,
    required this.life,
    required this.spin,
    required this.x,
    required this.color,
  });

  /// 0 = glowing dot, 1 = sparkle, 2 = confetti.
  final int kind;
  final double angle;
  final double speed;
  final double size;
  final double delay;
  final double life;
  final double spin;
  final double x;
  final Color color;
}

class _FxPainter extends CustomPainter {
  _FxPainter({required this.t, required this.event, required this.fx, required this.originY}) : super(repaint: t);

  final Animation<double> t;
  final GameEvent event;
  final List<_Fx> fx;
  final double originY;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0 || v >= 1) return;
    final k = event.intensity;
    final origin = Offset(size.width / 2, size.height * originY);
    final rect = Offset.zero & size;

    // Soft screen-edge glow (feedback for medium/big moments).
    if (k >= 1.6) {
      final a = (.30 * (k / 3) * math.sin(v * math.pi)).clamp(0.0, 1.0).toDouble();
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: 1.0,
            colors: [event.color.withValues(alpha: 0), event.color.withValues(alpha: a)],
            stops: const [.55, 1],
          ).createShader(rect),
      );
    }

    // Colourful energy waves for the strongest events.
    if (k >= 2.0) {
      const ringColors = [Toon.nebulaCyan, Toon.nebulaMagenta, Toon.gold];
      for (var i = 0; i < 3; i++) {
        final lt = ((v - .03 - i * .08) / .45).clamp(0.0, 1.0).toDouble();
        if (lt <= 0 || lt >= 1) continue;
        final ease = Curves.easeOutCubic.transform(lt);
        canvas.drawCircle(
          origin,
          24 + ease * size.width * .75,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 12 * (1 - lt) + 1.5
            ..color = (i == 0 ? event.color : ringColors[i % ringColors.length]).withValues(alpha: (1 - lt) * .7),
        );
      }
    }

    final paint = Paint();
    for (final p in fx) {
      final lt = ((v - p.delay) / p.life).clamp(0.0, 1.0).toDouble();
      if (lt <= 0 || lt >= 1) continue;
      final alpha = (1 - lt * lt).clamp(0.0, 1.0).toDouble();

      if (p.kind == 2) {
        // Confetti falling from the top.
        final pos = Offset(p.x * size.width, -20 + lt * (size.height * p.speed + 40));
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(p.spin * lt);
        paint.color = p.color.withValues(alpha: lt > .8 ? (1 - lt) * 5 : 1);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size * 1.6, height: p.size), const Radius.circular(2)),
          paint,
        );
        canvas.restore();
        continue;
      }

      final ease = Curves.easeOutCubic.transform(lt);
      final pos = origin +
          Offset(
            math.cos(p.angle) * p.speed * ease,
            math.sin(p.angle) * p.speed * ease + 50 * lt * lt,
          );
      final r = p.size * (1 - lt * .6);
      paint.color = p.color.withValues(alpha: alpha * .3);
      canvas.drawCircle(pos, r * 2.2, paint);
      if (p.kind == 1) {
        toonSparkle(canvas, pos, r * 2.2, p.color.withValues(alpha: alpha));
      } else {
        paint.color = p.color.withValues(alpha: alpha);
        canvas.drawCircle(pos, r, paint);
        paint.color = Colors.white.withValues(alpha: alpha);
        canvas.drawCircle(pos, r * .5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FxPainter old) => old.event.id != event.id || old.fx != fx;
}