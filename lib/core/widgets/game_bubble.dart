import 'package:flutter/material.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

class BubbleData {
  const BubbleData({
    required this.title,
    required this.subtitle,
    this.icon = Icons.auto_awesome_rounded,
    this.asset,
    this.color = Toon.gold,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? asset;
  final Color color;
}

/// Event message (combo, record, big clear...) shown as a white cartoon
/// speech bubble that springs up from the bottom, thumps twice, waits and
/// drops away by itself.
///
/// Give it a fresh `key` for every message so the animation restarts.
class GameBubble extends StatefulWidget {
  const GameBubble({
    super.key,
    required this.data,
    required this.onDone,
    this.hold = const Duration(milliseconds: 2200),
  });

  final BubbleData data;
  final VoidCallback onDone;
  final Duration hold;

  @override
  State<GameBubble> createState() => _GameBubbleState();
}

class _GameBubbleState extends State<GameBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void initState() {
    super.initState();
    _c.forward();

    // Double "thump" vibration as the bubble lands.
    HapticsUtils.heavyImpact();
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) HapticsUtils.mediumImpact();
    });

    Future.delayed(widget.hold + const Duration(milliseconds: 650), () async {
      if (!mounted) return;
      await _c.animateBack(0, duration: const Duration(milliseconds: 320), curve: Curves.easeInCubic);
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final edge = toonDarken(d.color, .3);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final v = _c.value;
        final pop = Curves.easeOutBack.transform(v.clamp(0.0, 1.0).toDouble());
        // Jelly squash: wide + short on the way up, settles to 1.
        final squash = (1 - pop).abs() * .08;
        return Opacity(
          opacity: (v * 2.2).clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, (1 - pop) * 240),
            child: Transform.rotate(
              angle: (1 - pop) * -.06,
              child: Transform(
                alignment: Alignment.bottomLeft,
                transform: Matrix4.diagonal3Values((.88 + .12 * pop) * (1 + squash), (.88 + .12 * pop) * (1 - squash), 1),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 18, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color(0xFFF1EAFF)],
              ),
              border: Border.all(color: edge, width: 3),
              boxShadow: [
                BoxShadow(color: edge, offset: const Offset(0, 5)),
                BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 18, offset: const Offset(0, 12)),
              ],
            ),
            child: Row(
              children: [
                // Medallion with a few twinkles around it.
                SizedBox(
                  width: 72,
                  height: 72,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _Twinkles(toonLighten(d.color, .05))),
                      ),
                      ToonBob(
                        amplitude: 4,
                        child: ToonMedallion(color: d.color, icon: d.icon, asset: d.asset, size: 62),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: StrokeText(
                          d.title,
                          size: 28,
                          color: d.color,
                          stroke: edge,
                          strokeWidth: 8,
                          align: TextAlign.left,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        d.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF6B6F9C),
                          fontSize: 13.5,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Speech-bubble tail pointing at the pieces below.
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 52),
              child: Transform.translate(
                offset: const Offset(0, -3),
                child: CustomPaint(size: const Size(30, 16), painter: _BubbleTail(edge)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Twinkles extends CustomPainter {
  _Twinkles(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    toonSparkle(canvas, Offset(s.width * .02, s.height * .12), 7, color);
    toonSparkle(canvas, Offset(s.width * .98, s.height * .3), 5, color);
    toonSparkle(canvas, Offset(s.width * .9, s.height * .02), 4, color.withValues(alpha: .7));
  }

  @override
  bool shouldRepaint(_Twinkles old) => old.color != color;
}

class _BubbleTail extends CustomPainter {
  _BubbleTail(this.edge);
  final Color edge;

  @override
  void paint(Canvas canvas, Size s) {
    final tri = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width * .42, s.height)
      ..lineTo(s.width, 0)
      ..close();
    // White fill also hides the bubble's bottom border where the tail joins.
    canvas.drawPath(tri, Paint()..color = const Color(0xFFF1EAFF));
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(s.width * .42, s.height)
        ..lineTo(s.width, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_BubbleTail old) => old.edge != edge;
}