import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';

enum GameEventType {
  combo,
  multiLine,
  newRecord,
  perfect,
  powerUp,
  amazingMove,
  levelComplete,
}

enum MascotMood {
  happy,
  excited,
  celebrate,
  surprised,
}

class GameEvent {
  final String id;
  final GameEventType type;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? asset;
  final Color color;
  final int priority; // 1-10 (higher takes priority)
  final bool showMascot; // only true for big moments
  final MascotMood mascotMood;
  final double intensity; // 1.0 to 3.0
  final int? scoreGained;

  GameEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.asset,
    required this.color,
    required this.priority,
    this.showMascot = false,
    this.mascotMood = MascotMood.happy,
    this.intensity = 1.0,
    this.scoreGained,
  });
}

/// Detects REAL gameplay events from the controller's results and exposes
/// the single event that should be on screen. Nothing is ever faked: every
/// event below is derived from `PlaceResult` / controller state.
class GameEventManager extends ChangeNotifier {
  GameEvent? _activeEvent;
  int _startBestScore = 0;
  bool _recordAnnounced = false;
  int _seq = 0;

  GameEvent? get activeEvent => _activeEvent;

  String _newId(String prefix) => '${prefix}_${++_seq}';

  void init(int startBestScore) {
    _startBestScore = startBestScore;
    _recordAnnounced = false;
    _activeEvent = null;
  }

  void reset() {
    _recordAnnounced = false;
    if (_activeEvent != null) {
      _activeEvent = null;
      notifyListeners(); // so the overlay stops immediately
    }
  }

  void triggerEvent(GameEvent event) {
    // A lower-priority event never interrupts a more important one.
    if (_activeEvent == null || event.priority >= _activeEvent!.priority) {
      _activeEvent = event;
      notifyListeners();
    }
  }

  void clearActiveEvent() {
    if (_activeEvent != null) {
      _activeEvent = null;
      notifyListeners();
    }
  }

  /// Evaluates a finished move and emits at most ONE event (the best one).
  void evaluateMove(GameController ctrl, PlaceResult res) {
    // 1. New record (priority 10) – score really beat the best at game start.
    if (!_recordAnnounced && _startBestScore > 0 && ctrl.score > _startBestScore) {
      _recordAnnounced = true;
      triggerEvent(GameEvent(
        id: _newId('record'),
        type: GameEventType.newRecord,
        title: 'NEW RECORD!',
        subtitle: 'Unstoppable! You set a new high score!',
        icon: Icons.emoji_events_rounded,
        asset: AppAssets.trophy,
        color: Toon.gold,
        priority: 10,
        showMascot: true,
        mascotMood: MascotMood.celebrate,
        intensity: 2.5,
        scoreGained: res.gained,
      ));
      return;
    }

    // 2. Perfect – this move cleared lines AND left the board completely empty.
    if (res.lines > 0 && ctrl.board.every((row) => row.every((v) => v == 0))) {
      triggerEvent(GameEvent(
        id: _newId('perfect'),
        type: GameEventType.perfect,
        title: 'PERFECT!',
        subtitle: 'Board completely cleared!',
        icon: Icons.auto_awesome_rounded,
        asset: AppAssets.badgeStar,
        color: Toon.nebulaCyan,
        priority: 9,
        showMascot: true,
        mascotMood: MascotMood.celebrate,
        intensity: 2.4,
        scoreGained: res.gained,
      ));
      return;
    }

    // 3. Mega combo (x6+).
    if (res.combo >= 6) {
      triggerEvent(GameEvent(
        id: _newId('mega'),
        type: GameEventType.combo,
        title: 'MEGA COMBO x${res.combo}!',
        subtitle: 'Pure Genius! Cosmic streak activated!',
        icon: Icons.local_fire_department_rounded,
        asset: AppAssets.blocksCluster,
        color: Toon.nebulaMagenta,
        priority: 9,
        showMascot: true,
        mascotMood: MascotMood.excited,
        intensity: 2.4,
        scoreGained: res.gained,
      ));
      return;
    }

    // 4. Amazing move (3+ lines in one move).
    if (res.lines >= 3) {
      triggerEvent(GameEvent(
        id: _newId('amazing'),
        type: GameEventType.amazingMove,
        title: 'AMAZING MOVE!',
        subtitle: '${res.lines} lines blasted at once!',
        icon: Icons.stars_rounded,
        asset: AppAssets.star1,
        color: Toon.gold,
        priority: 8,
        showMascot: true,
        mascotMood: MascotMood.surprised,
        intensity: 2.2,
        scoreGained: res.gained,
      ));
      return;
    }

    // 5. Double clear.
    if (res.lines == 2) {
      triggerEvent(GameEvent(
        id: _newId('double'),
        type: GameEventType.multiLine,
        title: 'DOUBLE CLEAR!',
        subtitle: 'Two full lines cleared in one move!',
        icon: Icons.bolt_rounded,
        asset: AppAssets.star2,
        color: Toon.nebulaCyan,
        priority: 7,
        intensity: 1.6,
        scoreGained: res.gained,
      ));
      return;
    }

    // 6. Super combo x4 / x5 (no mascot, stronger FX).
    if (res.combo >= 4) {
      triggerEvent(GameEvent(
        id: _newId('super'),
        type: GameEventType.combo,
        title: 'SUPER COMBO x${res.combo}!',
        subtitle: 'Keep the momentum going!',
        icon: Icons.local_fire_department_rounded,
        asset: AppAssets.blocksCluster,
        color: Toon.pink,
        priority: 6,
        intensity: 1.9,
        scoreGained: res.gained,
      ));
      return;
    }

    // 7. Combo x3 – bigger, purple particles.
    if (res.combo == 3) {
      triggerEvent(GameEvent(
        id: _newId('combo3'),
        type: GameEventType.combo,
        title: 'COMBO x3!',
        subtitle: 'You are on fire!',
        icon: Icons.local_fire_department_rounded,
        color: Toon.purple,
        priority: 5,
        intensity: 1.5,
        scoreGained: res.gained,
      ));
      return;
    }

    // 8. Combo x2 – small glowing pop.
    if (res.combo == 2) {
      triggerEvent(GameEvent(
        id: _newId('combo2'),
        type: GameEventType.combo,
        title: 'COMBO x2!',
        subtitle: 'Back-to-back line clears!',
        icon: Icons.local_fire_department_rounded,
        color: Toon.orange,
        priority: 4,
        intensity: 1.2,
        scoreGained: res.gained,
      ));
    }
  }

  /// Power-up activation (called by the screen only after the booster really worked).
  void triggerPowerUpEvent(String name, IconData icon, Color color, String asset) {
    triggerEvent(GameEvent(
      id: _newId('powerup'),
      type: GameEventType.powerUp,
      title: '$name!',
      subtitle: 'Power-up activated!',
      icon: icon,
      asset: asset,
      color: color,
      priority: 3,
      intensity: 1.5,
    ));
  }
}