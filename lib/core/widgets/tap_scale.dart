import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';

/// Pressable wrapper: squishes on touch, plays a click sound and a haptic tick.
/// Pass `onTap: null` to render it disabled.
class TapScale extends StatefulWidget {
  const TapScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.94,
    this.sfx = Sfx.tap,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Sfx? sfx;
  final bool haptic;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _down = false;

  void _setDown(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  void _handleTap() {
    final sfx = widget.sfx;
    if (sfx != null) context.read<AudioService>().play(sfx);
    if (widget.haptic) HapticsUtils.lightImpact();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setDown(true) : null,
      onTapUp: enabled ? (_) => _setDown(false) : null,
      onTapCancel: enabled ? () => _setDown(false) : null,
      onTap: enabled ? _handleTap : null,
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
