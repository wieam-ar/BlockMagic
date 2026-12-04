import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_event_manager.dart';

/// Cosmic Shockwave & Energy Particles CustomPainter
class _CosmicEnergyPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double intensity;

  _CosmicEnergyPainter({
    required this.progress,
    required this.color,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1.0) return;

    final center = Offset(size.width / 2, size.height * 0.35);
    final maxRadius = size.width * 0.65 * intensity;
    final currentRadius = maxRadius * Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    // 1. Shockwave Ring 1
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12 * (1.0 - progress * 0.5)
      ..color = color.withValues(alpha: opacity * 0.65)
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 8);
    canvas.drawCircle(center, currentRadius, ringPaint);

    // 2. Shockwave Ring 2 (Outer glow)
    final ringPaint2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24 * (1.0 - progress * 0.7)
      ..color = Colors.white.withValues(alpha: opacity * 0.45);
    canvas.drawCircle(center, currentRadius * 0.85, ringPaint2);

    // 3. Stardust Star Burst Particles
    final starCount = (24 * intensity).toInt();
    final rng = math.Random(42);

    for (int i = 0; i < starCount; i++) {
      final angle = (i * 2 * math.pi / starCount) + (rng.nextDouble() * 0.2);
      final dist = currentRadius * (0.4 + rng.nextDouble() * 0.7);
      final pPos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist,
      );
      final starSize = (6.0 + rng.nextDouble() * 8.0) * (1.0 - progress * 0.5);

      final pColor = i.isEven ? color : Colors.white;
      toonSparkle(canvas, pPos, starSize, pColor.withValues(alpha: opacity));
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicEnergyPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class GameEffectsOverlay extends StatefulWidget {
  final GameEventManager eventManager;

  const GameEffectsOverlay({
    super.key,
    required this.eventManager,
  });

  @override
  State<GameEffectsOverlay> createState() => _GameEffectsOverlayState();
}

class _GameEffectsOverlayState extends State<GameEffectsOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final AnimationController _waveCtrl;
  late final AnimationController _mascotCtrl;

  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _mascotSlideAnim;

  GameEvent? _displayedEvent;
  Timer? _autoHideTimer;

  @override
  void initState() {
    super.initState();

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _mascotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: const Interval(0, 0.4, curve: Curves.easeOut)),
    );

    _mascotSlideAnim = Tween<Offset>(
      begin: const Offset(0, 1.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _mascotCtrl, curve: Curves.elasticOut));

    widget.eventManager.addListener(_onEventChanged);
  }

  @override
  void dispose() {
    widget.eventManager.removeListener(_onEventChanged);
    _autoHideTimer?.cancel();
    _animCtrl.dispose();
    _waveCtrl.dispose();
    _mascotCtrl.dispose();
    super.dispose();
  }

  void _onEventChanged() {
    final newEvent = widget.eventManager.activeEvent;
    if (newEvent == null) return;

    _autoHideTimer?.cancel();

    setState(() {
      _displayedEvent = newEvent;
    });

    _animCtrl.forward(from: 0);
    _waveCtrl.forward(from: 0);

    if (newEvent.showMascot) {
      _mascotCtrl.forward(from: 0);
    }

    _autoHideTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      _animCtrl.reverse();
      _mascotCtrl.reverse().then((_) {
        if (mounted) {
          widget.eventManager.clearActiveEvent();
        }
      });
    });
  }

  String _getMascotQuote(GameEvent event) {
    switch (event.type) {
      case GameEventType.newRecord:
        return "NEW RECORD! You're a Legend!";
      case GameEventType.amazingMove:
        return "Pawsome Move! Outstanding!";
      case GameEventType.combo:
        return "Bravo, you got a combo!";
      case GameEventType.multiLine:
        return "Double Line Blast! Great job!";
      case GameEventType.powerUp:
        return "BOOM! Power-up Unleashed!";
      default:
        return "Keep going, Star!";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_displayedEvent == null) return const SizedBox.shrink();
    final event = _displayedEvent!;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Cosmic Energy Shockwave & Particle Explosion
          AnimatedBuilder(
            animation: _waveCtrl,
            builder: (_, __) => CustomPaint(
              painter: _CosmicEnergyPainter(
                progress: _waveCtrl.value,
                color: event.color,
                intensity: event.intensity,
              ),
            ),
          ),

          // 2. Center Achievement Banner & Badge
          Positioned(
            top: MediaQuery.sizeOf(context).height * 0.22,
            left: 20,
            right: 20,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        // Radial SunBurst backdrop for major achievements
                        if (event.intensity >= 1.8)
                          SunBurst(
                            size: 320,
                            color: event.color.withValues(alpha: 0.8),
                            rays: 16,
                          ),

                        // Toon Achievement Panel
                        ToonPanel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          radius: 28,
                          borderColor: event.color,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ToonBob(
                                    amplitude: 6,
                                    child: ToonMedallion(
                                      color: event.color,
                                      icon: event.icon,
                                      asset: event.asset,
                                      size: 58,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: StrokeText(
                                            event.title,
                                            size: 24,
                                            color: Colors.white,
                                            stroke: toonDarken(event.color, 0.4),
                                            strokeWidth: 6,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          event.subtitle,
                                          style: const TextStyle(
                                            color: Toon.ink,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              if (event.scoreGained != null &&
                                  event.scoreGained! > 0) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Toon.gold.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Toon.gold,
                                      width: 2,
                                    ),
                                  ),
                                  child: StrokeText(
                                    '+${event.scoreGained} PTS',
                                    size: 16,
                                    color: Colors.white,
                                    stroke: Toon.orange,
                                    strokeWidth: 4,
                                  ),
                                ),
                              ],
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

          // 3. Dynamic Mascot Reaction Badge (Bottom Corner Slide-In)
          if (event.showMascot)
            Positioned(
              left: 12,
              bottom: 160 + MediaQuery.paddingOf(context).bottom,
              child: SlideTransition(
                position: _mascotSlideAnim,
                child: ToonBob(
                  amplitude: 5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 3D Cartoon Cat Mascot Illustration
                      Container(
                        width: 120,
                        height: 135,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: event.color.withValues(alpha: 0.5),
                              blurRadius: 18,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          AppAssets.caty,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Image.asset(
                            AppAssets.bgAlt1,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Image.asset(
                              AppAssets.logoSymbol,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Mascot Speech Bubble Quote
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          constraints: const BoxConstraints(maxWidth: 230),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                              bottomRight: Radius.circular(20),
                              bottomLeft: Radius.circular(4),
                            ),
                            border: Border.all(color: Toon.outline, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: toonDarken(event.color, 0.3),
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            _getMascotQuote(event),
                            style: TextStyle(
                              color: toonDarken(event.color, 0.5),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
