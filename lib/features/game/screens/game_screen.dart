import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/block_cell.dart';
import 'package:blockmagic/core/widgets/coach_marks.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/logic/game_event_manager.dart';
import 'package:blockmagic/features/game/models/block_shape.dart';
import 'package:blockmagic/features/game/screens/game_over_screen.dart';
import 'package:blockmagic/features/game/widgets/game_effects_overlay.dart';

enum _BoosterMode { none, hammer, bomb }

class _Particle {
  _Particle({
    required this.row,
    required this.col,
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
  });
  final int row;
  final int col;
  final double angle;
  final double speed;
  final double size;
  final Color color;
}

/// Stardust burst drawn over the board when cells are cleared.
class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.progress,
    required this.particles,
    required this.cell,
    required this.gap,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<_Particle> particles;
  final double cell;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1 || particles.isEmpty) return;
    final pitch = cell + gap;
    final ease = Curves.easeOutCubic.transform(t);
    final paint = Paint();
    for (final p in particles) {
      final cx = p.col * pitch + cell / 2;
      final cy = p.row * pitch + cell / 2;
      final dx = math.cos(p.angle) * p.speed * ease;
      final dy = math.sin(p.angle) * p.speed * ease + 46 * t * t;
      final pos = Offset(cx + dx, cy + dy);
      final alpha = (1 - t).clamp(0.0, 1.0);
      final r = p.size * (1 - t * 0.7);
      paint.color = p.color.withValues(alpha: alpha * .35);
      canvas.drawCircle(pos, r * 2.2, paint);
      paint.color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(pos, r * .6, paint);
      paint.color = p.color.withValues(alpha: alpha);
      canvas.drawCircle(pos, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) =>
      old.particles != particles || old.cell != cell || old.gap != gap;
}

class GameScreen extends StatefulWidget {
  final String modeName;
  final int? levelNumber;
  const GameScreen({super.key, required this.modeName, this.levelNumber});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const double _gap = 3; // spacing between board cells
  static const double _lift = 84; // how far the dragged piece floats above the finger

  _BoosterMode _boosterMode = _BoosterMode.none;

  // Level mode
  Timer? _levelTimer;
  int _timeLeft = 0;
  int _levelStars = 0;
  bool _levelCompleted = false;
  bool _levelFailed = false;
  bool get _isLevelMode => widget.levelNumber != null;

  int get _levelTarget1 => 120 + ((widget.levelNumber ?? 1) - 1) * 40;
  int get _levelTarget2 => (_levelTarget1 * 2.1).round();
  int get _levelTarget3 => (_levelTarget1 * 3.5).round();
  int get _levelDuration => 120;

  // First-run tutorial + event bubbles
  static const String _tutorialId = 'game_v1';
  final GlobalKey _boardKey = GlobalKey();
  final GlobalKey _dockKey = GlobalKey();
  final GlobalKey _boosterKey = GlobalKey();
  bool _showCoach = false;
  int _startBest = 0;

  // Drag preview
  int? _hoverRow;
  int? _hoverCol;
  int? _hoverShapeIndex;
  Set<int> _previewRows = {};
  Set<int> _previewCols = {};

  final GlobalKey _gridKey = GlobalKey();
  double _cellSize = 36;

  // Animations
  late final AnimationController _popCtrl;
  late final AnimationController _clearCtrl;
  late final AnimationController _shakeCtrl;
  late final AnimationController _floatCtrl;
  late final AnimationController _pulseCtrl;

  Set<int> _popKeys = {};
  Map<int, int> _clearing = {};
  List<_Particle> _particles = [];
  final math.Random _rng = math.Random();

  String _floatText = '';
  Color _floatColor = Colors.white;
  bool _floatBig = false;

  bool _gameOverShown = false;
  bool _gameOverPending = false;

  late final GameEventManager _eventManager = GameEventManager();

  AudioService get _audio => context.read<AudioService>();

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _clearCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _floatCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _startBest = context.read<GameController>().bestScore;
    _eventManager.init(_startBest);
    _initLevelMode();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStartTutorial());
  }

  // ───────────────────────── tutorial & bubbles ─────────────────────────

  Future<void> _maybeStartTutorial() async {
    if (await TutorialStore.isSeen(_tutorialId)) return;
    // Wait for the entrance animations so the spotlight measures final rects.
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() => _showCoach = true);
    HapticsUtils.mediumImpact();
  }

  void _finishCoach() {
    TutorialStore.markSeen(_tutorialId);
    if (mounted) setState(() => _showCoach = false);
  }

  List<CoachStep> _coachSteps() => [
    CoachStep(
      title: 'WELCOME, STAR!',
      body: 'Take a *10-second tour* of your cockpit before you launch.',
      icon: Icons.rocket_launch_rounded,
      color: Toon.nebulaViolet,
    ),
    CoachStep(
      title: 'THE BOARD',
      body: 'Fill a complete *row* or *column* to clear it and earn points.',
      target: _boardKey,
      icon: Icons.grid_view_rounded,
      color: Toon.nebulaCyan,
    ),
    CoachStep(
      title: 'YOUR PIECES',
      body: '*Drag* a piece from here and drop it on the board.',
      target: _dockKey,
      demoTo: _boardKey,
      icon: Icons.open_with_rounded,
      color: Toon.green,
    ),
    CoachStep(
      title: 'BOOSTERS',
      body: '*Undo*, *Shuffle*, *Hammer* and *Bomb* rescue you from tight spots.',
      target: _boosterKey,
      icon: Icons.bolt_rounded,
      color: Toon.nebulaMagenta,
    ),
    CoachStep(
      title: 'COMBOS',
      body: 'Clear lines on *back-to-back* moves to build a combo multiplier.',
      icon: Icons.local_fire_department_rounded,
      color: Toon.orange,
    ),
  ];

  @override
  void dispose() {
    _levelTimer?.cancel();
    _popCtrl.dispose();
    _clearCtrl.dispose();
    _shakeCtrl.dispose();
    _floatCtrl.dispose();
    _pulseCtrl.dispose();
    _eventManager.dispose();
    super.dispose();
  }

  // ───────────────────────── helpers ─────────────────────────

  void _setBoosterMode(_BoosterMode mode) {
    setState(() => _boosterMode = mode);
    if (mode == _BoosterMode.none) {
      _pulseCtrl.stop();
    } else if (!_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  void _clearHover() {
    if (_hoverRow != null ||
        _hoverCol != null ||
        _hoverShapeIndex != null ||
        _previewRows.isNotEmpty ||
        _previewCols.isNotEmpty) {
      setState(() {
        _hoverRow = null;
        _hoverCol = null;
        _hoverShapeIndex = null;
        _previewRows = {};
        _previewCols = {};
      });
    }
  }

  /// Converts a global position to a (row, col) on the board, or null if outside.
  (int, int)? _cellAt(Offset global, int gridSize) {
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final local = box.globalToLocal(global);
    final pitch = (box.size.width + _gap) / gridSize;
    final col = (local.dx / pitch).floor();
    final row = (local.dy / pitch).floor();
    if (row < 0 || col < 0 || row >= gridSize || col >= gridSize) return null;
    return (row, col);
  }

  Offset get _anchorCenter => Offset((_cellSize + _gap) / 2, (_cellSize + _gap) / 2);

  bool _isGhostCell(GameController controller, int r, int c) {
    final shapeIndex = _hoverShapeIndex;
    if (shapeIndex == null || _hoverRow == null || _hoverCol == null) return false;
    if (shapeIndex < 0 || shapeIndex >= controller.availableShapes.length) return false;
    final shape = controller.availableShapes[shapeIndex];
    if (shape == null) return false;
    if (!controller.canPlaceShape(shape, _hoverRow!, _hoverCol!)) return false;
    final lr = r - _hoverRow!;
    final lc = c - _hoverCol!;
    if (lr < 0 || lc < 0 || lr >= shape.rowCount || lc >= shape.colCount) return false;
    return shape.matrix[lr][lc] == 1;
  }

  Color _ghostColor(GameController controller) {
    final idx = _hoverShapeIndex;
    if (idx == null) return Toon.blue;
    return controller.availableShapes[idx]?.color ?? Toon.blue;
  }

  void _updateHover(GameController ctrl, int idx, (int, int)? cell) {
    final r = cell?.$1;
    final c = cell?.$2;
    if (r == _hoverRow && c == _hoverCol && idx == _hoverShapeIndex) return;
    var rows = <int>{};
    var cols = <int>{};
    final shape = ctrl.availableShapes[idx];
    if (shape != null && r != null && c != null) {
      final p = ctrl.previewClear(shape, r, c);
      rows = p.rows;
      cols = p.cols;
    }
    setState(() {
      _hoverRow = r;
      _hoverCol = c;
      _hoverShapeIndex = idx;
      _previewRows = rows;
      _previewCols = cols;
    });
  }

  // ───────────────────────── effects ─────────────────────────

  void _startClearFx(List<CellRef> cells, int gridSize) {
    _clearing = {for (final cr in cells) cr.row * gridSize + cr.col: cr.color};
    _particles = [
      for (final cr in cells)
        for (var i = 0; i < 5; i++)
          _Particle(
            row: cr.row,
            col: cr.col,
            angle: _rng.nextDouble() * math.pi * 2,
            speed: 30 + _rng.nextDouble() * 60,
            size: 2.5 + _rng.nextDouble() * 3,
            color: Color.lerp(Color(cr.color), Colors.white, 0.3 + _rng.nextDouble() * 0.3)!,
          ),
    ];
    _clearCtrl.forward(from: 0);
  }

  void _shake() => _shakeCtrl.forward(from: 0);

  void _showFloat(String text, Color color, {bool big = false}) {
    setState(() {
      _floatText = text;
      _floatColor = color;
      _floatBig = big;
    });
    _floatCtrl.forward(from: 0);
  }

  void _initLevelMode() {
    if (!_isLevelMode) return;
    _timeLeft = _levelDuration;
    _levelStars = 0;
    _levelCompleted = false;
    _levelFailed = false;
    _startLevelTimer();
  }

  void _startLevelTimer() {
    _levelTimer?.cancel();
    if (!_isLevelMode || _levelCompleted || _levelFailed) return;
    _levelTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_levelCompleted || _levelFailed || _gameOverShown) {
        t.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        setState(() => _timeLeft = 0);
        t.cancel();
        _onLevelTimerEnd();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _pauseLevelTimer() {
    _levelTimer?.cancel();
    _levelTimer = null;
  }

  void _resumeLevelTimer() {
    if (!_isLevelMode || _levelCompleted || _levelFailed || _timeLeft <= 0) return;
    if (_levelTimer != null) return; // already running (e.g. restarted from pause dialog)
    _startLevelTimer();
  }

  int _starsForScore(int score) {
    if (score >= _levelTarget3) return 3;
    if (score >= _levelTarget2) return 2;
    if (score >= _levelTarget1) return 1;
    return 0;
  }

  void _syncLevelProgress(GameController ctrl) {
    if (!_isLevelMode || _levelCompleted || _levelFailed) return;
    final stars = _starsForScore(ctrl.score);
    if (stars != _levelStars) {
      setState(() => _levelStars = stars);
    }
    if (_levelStars >= 3) {
      _completeLevel();
    }
  }

  Future<void> _completeLevel() async {
    if (!_isLevelMode || _levelCompleted) return;
    _levelCompleted = true; // guard re-entry
    _levelTimer?.cancel();
    final storage = context.read<StorageService>();
    final level = widget.levelNumber!;
    final stars = _levelStars.clamp(1, 3);
    await storage.setLevelStars(level, stars);
    await storage.setUnlockedLevel(level + 1);
    if (!mounted) return;
    setState(() {
      _levelFailed = false;
      _gameOverShown = false;
    });
    _audio.play(Sfx.win);
    HapticsUtils.mediumImpact();
  }

  void _onLevelTimerEnd() {
    if (!_isLevelMode || _levelCompleted) return;
    final ctrl = context.read<GameController>();
    final stars = _starsForScore(ctrl.score);
    _levelStars = stars;
    if (stars >= 1) {
      _completeLevel();
    } else {
      setState(() {
        _levelFailed = true;
        _levelCompleted = false;
      });
      _audio.play(Sfx.gameOver);
      HapticsUtils.heavyImpact();
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _afterAction(GameController ctrl) {
    if (_isLevelMode) {
      _syncLevelProgress(ctrl);
      if (_levelCompleted || _levelFailed) return;
      if (ctrl.gameOver) {
        // Board locked: evaluate like timer end.
        _levelTimer?.cancel();
        final stars = _starsForScore(ctrl.score);
        _levelStars = stars;
        if (stars >= 1) {
          _completeLevel();
        } else {
          setState(() => _levelFailed = true);
          _audio.play(Sfx.gameOver);
          HapticsUtils.heavyImpact();
        }
        return;
      }
      return;
    }
    if (!ctrl.gameOver || _gameOverPending || _gameOverShown) return;
    _gameOverPending = true;
    final isBest = ctrl.score >= ctrl.bestScore && ctrl.score > 0;
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) _audio.play(isBest ? Sfx.win : Sfx.gameOver);
    });
    Future.delayed(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      if (ctrl.gameOver) {
        setState(() => _gameOverShown = true);
      } else {
        _gameOverPending = false;
      }
    });
  }

  void _playMoveFx(GameController ctrl, PlaceResult res) {
    final n = ctrl.gridSize;
    _popKeys = res.placedCells.map((e) => e.row * n + e.col).toSet();
    _popCtrl.forward(from: 0);
    _audio.play(Sfx.place);
    HapticsUtils.lightImpact();

    if (res.clearedCells.isNotEmpty) {
      _startClearFx(res.clearedCells, n);
      final rate = (1.0 + 0.07 * (res.combo - 1)).clamp(1.0, 1.5);
      Future.delayed(const Duration(milliseconds: 90), () {
        if (mounted) _audio.play(Sfx.clear, rate: rate);
      });
      if (res.combo > 1) {
        Future.delayed(const Duration(milliseconds: 240), () {
          if (mounted) _audio.play(Sfx.combo, rate: rate);
        });
      }
      if (res.lines >= 2) _shake();
      HapticsUtils.mediumImpact();
      _showFloat(
        res.combo > 1 ? '+${res.gained}\nCOMBO x${res.combo}' : '+${res.gained}',
        res.combo > 1 ? Toon.pink : Toon.gold,
        big: res.lines >= 2 || res.combo > 1,
      );
    } else if (res.gained > 0) {
      _showFloat('+${res.gained}', Colors.white);
    }
    _eventManager.evaluateMove(ctrl, res);
    _afterAction(ctrl);
  }

  void _place(GameController ctrl, int idx, int r, int c) {
    final shape = ctrl.availableShapes[idx];
    if (shape == null || !ctrl.canPlaceShape(shape, r, c)) {
      _audio.play(Sfx.invalid);
      HapticsUtils.heavyImpact();
      return;
    }
    final res = ctrl.placeShape(idx, r, c);
    if (res.placed) _playMoveFx(ctrl, res);
  }

  void _restart() {
    final ctrl = context.read<GameController>();
    setState(() {
      _gameOverShown = false;
      _gameOverPending = false;
      _levelCompleted = false;
      _levelFailed = false;
      _levelStars = 0;
      _popKeys = {};
      _clearing = {};
      _floatText = '';
    });
    _eventManager.reset();
    _setBoosterMode(_BoosterMode.none);
    ctrl.initGame();
    _initLevelMode();
    _audio.play(Sfx.pick);
  }

  // ───────────────────────── build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final gameController = context.watch<GameController>();
    final storage = context.read<StorageService>();
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: ToonBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                child: Column(
                  children: [
                    PopIn(from: const Offset(0, -30), child: _buildHud(context, gameController)),
                    const SizedBox(height: 8),
                    _buildComboAndMode(gameController),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: size.width > 500 ? 500 : size.width),
                          child: PopIn(
                            delay: const Duration(milliseconds: 150),
                            child: _buildBoard(gameController, storage),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    PopIn(
                      delay: const Duration(milliseconds: 300),
                      from: const Offset(0, 40),
                      child: _buildBoosterBar(gameController, storage),
                    ),
                    const SizedBox(height: 10),
                    PopIn(
                      delay: const Duration(milliseconds: 420),
                      from: const Offset(0, 60),
                      child: _buildDock(gameController),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fill(child: GameEffectsOverlay(eventManager: _eventManager)),
            if (gameController.gameOver && _gameOverShown && !_isLevelMode) GameOverScreen(onRetry: _restart),
            if (_isLevelMode && _levelFailed) _buildLevelFailOverlay(),
            if (_isLevelMode && _levelCompleted) _buildLevelWinOverlay(gameController),
            if (_showCoach) Positioned.fill(child: CoachOverlay(steps: _coachSteps(), onDone: _finishCoach)),
          ],
        ),
      ),
    );
  }

  Widget _buildHud(BuildContext context, GameController controller) {
    final coins = 1250 + controller.score ~/ 10;
    return Row(
      children: [
        ToonIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF6A4BFF), Color(0xFF4A2FC4)],
            ),
            border: Border.all(color: Toon.outline, width: 2.5),
            boxShadow: const [BoxShadow(color: Toon.outline, offset: Offset(0, 3))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.coins,
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(Icons.monetization_on_rounded, color: Toon.gold, size: 22)),
              const SizedBox(width: 6),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: coins),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) =>
                    StrokeText('$v', size: 15, stroke: Toon.outline, strokeWidth: 4),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              StrokeText(widget.modeName.toUpperCase(), size: 12, stroke: Toon.outline, strokeWidth: 4, letterSpacing: 1.2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: ToonCounter(value: controller.score, size: 30, stroke: Toon.outline),
              ),
              if (_isLevelMode) ...[
                const SizedBox(height: 2),
                _buildLevelStatus(),
              ],
            ],
          ),
        ),
        ToonIconButton(
          icon: Icons.pause_rounded,
          color: Toon.orange,
          onTap: () => _showPauseDialog(context, controller),
        ),
      ],
    );
  }

  Widget _buildLevelStatus() {
    final warn = _timeLeft <= 10;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.timer_rounded, size: 16, color: warn ? Toon.red : Colors.white),
        const SizedBox(width: 4),
        StrokeText(
          _formatTime(_timeLeft),
          size: 14,
          color: warn ? Toon.red : Colors.white,
          stroke: Toon.outline,
          strokeWidth: 4,
        ),
        const SizedBox(width: 10),
        for (int i = 1; i <= 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              Icons.star_rounded,
              size: 18,
              color: _levelStars >= i ? Toon.gold : Colors.white.withValues(alpha: .28),
              shadows: const [Shadow(color: Toon.outline, offset: Offset(0, 1))],
            ),
          ),
      ],
    );
  }

  Widget _buildComboAndMode(GameController controller) {
    final hasCombo = controller.combo > 1;
    final boosterText = switch (_boosterMode) {
      _BoosterMode.hammer => 'HAMMER ACTIVE: tap a filled block',
      _BoosterMode.bomb => 'BOMB ACTIVE: tap a target area',
      _BoosterMode.none => null,
    };
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: hasCombo
                ? KeyedSubtree(
              key: ValueKey('combo-${controller.combo}'),
              child: _chip('COMBO x${controller.combo}!', Toon.pink),
            )
                : const SizedBox.shrink(key: ValueKey('no-combo')),
          ),
          if (hasCombo && boosterText != null) const SizedBox(width: 8),
          if (boosterText != null)
            Flexible(
              child: GestureDetector(
                onTap: () => _setBoosterMode(_BoosterMode.none),
                child: _chip(boosterText, Toon.orange),
              ),
            ),
          if (!hasCombo && boosterText == null)
            const StrokeText('Place blocks to clear rows & columns', size: 13, stroke: Toon.outline, strokeWidth: 4, letterSpacing: .3),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
    final edge = toonDarken(color, .25);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, .3)!, color],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Toon.outline, width: 2.5),
        boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 3))],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: StrokeText(text, size: 12.5, stroke: edge, strokeWidth: 4.5, maxLines: 1),
      ),
    );
  }

  // ───────────────────────── board ─────────────────────────

  Widget _buildBoard(GameController controller, StorageService storage) {
    final boosterActive = _boosterMode != _BoosterMode.none;
    return AspectRatio(
      key: _boardKey,
      aspectRatio: 1,
      child: AnimatedBuilder(
        animation: _shakeCtrl,
        builder: (_, child) {
          final t = _shakeCtrl.value;
          return Transform.translate(
            offset: Offset(math.sin(t * math.pi * 10) * 8 * (1 - t), 0),
            child: child,
          );
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: ToonPanel(
                dark: true,
                radius: 28,
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final n = controller.gridSize;
                    final cell = (constraints.maxWidth - _gap * (n - 1)) / n;
                    _cellSize = cell;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _handleBoardTap(controller, storage, d.globalPosition),
                      child: DragTarget<int>(
                        onWillAcceptWithDetails: (_) => true,
                        onMove: (details) {
                          final cellPos = _cellAt(details.offset + _anchorCenter, n);
                          _updateHover(controller, details.data, cellPos);
                        },
                        onLeave: (_) => _clearHover(),
                        onAcceptWithDetails: (details) {
                          final cellPos = _cellAt(details.offset + _anchorCenter, n);
                          _clearHover();
                          if (cellPos == null) return;
                          _place(controller, details.data, cellPos.$1, cellPos.$2);
                        },
                        builder: (context, _, _) => Stack(
                          key: _gridKey,
                          fit: StackFit.expand,
                          children: [
                            GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: n * n,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: n,
                                crossAxisSpacing: _gap,
                                mainAxisSpacing: _gap,
                              ),
                              itemBuilder: (context, index) => _buildCell(controller, index ~/ n, index % n),
                            ),
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _BurstPainter(
                                    progress: _clearCtrl,
                                    particles: _particles,
                                    cell: cell,
                                    gap: _gap,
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
            ),
            if (boosterActive)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, _) => DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Toon.gold.withValues(alpha: 0.35 + 0.55 * _pulseCtrl.value),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Toon.gold.withValues(alpha: 0.12 + 0.25 * _pulseCtrl.value),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            _buildFloat(),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(GameController ctrl, int r, int c) {
    final n = ctrl.gridSize;
    final key = r * n + c;
    final value = ctrl.board[r][c];
    final filled = value != 0;
    final ghost = !filled && _isGhostCell(ctrl, r, c);
    final glow = (filled || ghost) && (_previewRows.contains(r) || _previewCols.contains(c));

    if (!filled && !ghost) {
      final empty = BlockCell(color: null, isEmpty: true, size: _cellSize);
      final clearedColor = _clearing[key];
      if (clearedColor != null && _clearCtrl.value < 1) {
        // Cascade the clear along the line for a wave effect.
        final delay = ((r + c) % n) / n * 0.3;
        return Stack(
          fit: StackFit.expand,
          children: [
            empty,
            AnimatedBuilder(
              animation: _clearCtrl,
              builder: (_, _) {
                final t = ((_clearCtrl.value - delay) / (1 - delay)).clamp(0.0, 1.0);
                final k = Curves.easeIn.transform(t);
                final flash = t < 0.35 ? 1 - t / 0.35 : 0.0;
                return Opacity(
                  opacity: (1 - k).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 1 + 0.15 * math.sin(t * math.pi) - 0.6 * k,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        BlockCell(color: Color(clearedColor), size: _cellSize),
                        if (flash > 0)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85 * flash),
                              borderRadius: BorderRadius.circular(_cellSize * .28),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      }
      return empty;
    }

    Widget cellWidget = BlockCell(
      color: filled ? Color(value) : _ghostColor(ctrl),
      isGhost: ghost,
      size: _cellSize,
      radius: 6,
      glow: glow,
    );
    if (filled && _popKeys.contains(key)) {
      cellWidget = AnimatedBuilder(
        animation: _popCtrl,
        child: cellWidget,
        builder: (_, child) {
          final t = Curves.elasticOut.transform(_popCtrl.value);
          return Transform.scale(scale: 0.5 + 0.5 * t, child: child);
        },
      );
    }
    return cellWidget;
  }

  Widget _buildFloat() {
    if (_floatText.isEmpty) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _floatCtrl,
            builder: (_, _) {
              final t = _floatCtrl.value;
              final opacity = t < 0.65 ? 1.0 : (1 - (t - 0.65) / 0.35).clamp(0.0, 1.0);
              final pop = Curves.easeOutBack.transform((t / 0.25).clamp(0.0, 1.0));
              return Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(0, -70 * Curves.easeOut.transform(t)),
                  child: Transform.scale(
                    scale: (0.5 + 0.5 * pop) * (_floatBig ? 1.25 : 1.0),
                    child: StrokeText(_floatText, size: 36, color: _floatColor, strokeWidth: 9),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleBoardTap(GameController controller, StorageService storage, Offset global) async {
    final cellPos = _cellAt(global, controller.gridSize);
    if (cellPos == null) return;
    final (r, c) = cellPos;
    final n = controller.gridSize;

    if (_boosterMode != _BoosterMode.none) {
      if (_boosterMode == _BoosterMode.hammer) {
        final removed = controller.useHammer(r, c);
        if (removed.isEmpty) {
          _audio.play(Sfx.invalid);
          return;
        }
        _startClearFx(removed, n);
        _audio.play(Sfx.booster);
        HapticsUtils.mediumImpact();
        _eventManager.triggerPowerUpEvent('HAMMER BLAST', Icons.build_rounded, Toon.orange, AppAssets.hammer);
        await storage.setHammerCount((storage.getHammerCount() - 1).clamp(0, 999));
        if (mounted) {
          _setBoosterMode(_BoosterMode.none);
          _afterAction(controller);
        }
      } else if (_boosterMode == _BoosterMode.bomb) {
        final removed = controller.useBomb(r, c);
        if (removed.isEmpty) {
          _audio.play(Sfx.invalid);
          return;
        }
        _startClearFx(removed, n);
        _shake();
        _audio.play(Sfx.booster, rate: 0.85);
        HapticsUtils.heavyImpact();
        _eventManager.triggerPowerUpEvent('MEGA BOMB', Icons.thunderstorm_rounded, Toon.red, AppAssets.bomb);
        await storage.setBombCount((storage.getBombCount() - 1).clamp(0, 999));
        if (mounted) {
          _setBoosterMode(_BoosterMode.none);
          _afterAction(controller);
        }
      }
      return;
    }

    if (controller.selectedShapeIndex == null) {
      _audio.play(Sfx.invalid);
      HapticsUtils.lightImpact();
      _showFloat('Select a piece first', Toon.red);
      return;
    }

    final shape = controller.availableShapes[controller.selectedShapeIndex!];
    if (shape == null) return;

    if (!controller.canPlaceShape(shape, r, c)) {
      _audio.play(Sfx.invalid);
      HapticsUtils.heavyImpact();
      _showFloat("Can't place it there", Toon.red);
      return;
    }

    final res = controller.placeSelectedShape(r, c);
    if (res.placed) {
      _playMoveFx(controller, res);
    }
  }

  // ───────────────────────── boosters ─────────────────────────

  Widget _buildBoosterBar(GameController controller, StorageService storage) {
    return ToonPanel(
      key: _boosterKey,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      radius: 22,
      child: Row(
        children: [
          Expanded(
            child: _boosterButton(
              asset: AppAssets.undo,
              label: 'Undo',
              count: storage.getUndoCount(),
              active: false,
              onTap: () async {
                final ok = controller.useUndo();
                if (!ok) {
                  _audio.play(Sfx.invalid);
                  return;
                }
                _audio.play(Sfx.booster, rate: 1.2);
                _eventManager.triggerPowerUpEvent('UNDO', Icons.undo_rounded, Toon.nebulaCyan, AppAssets.undo);
                setState(() {
                  _gameOverPending = false;
                  _gameOverShown = false;
                });
                await storage.setUndoCount((storage.getUndoCount() - 1).clamp(0, 999));
                if (mounted) setState(() {});
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _boosterButton(
              asset: AppAssets.shuffle,
              label: 'Shuffle',
              count: storage.getShuffleCount(),
              active: false,
              onTap: () async {
                if (storage.getShuffleCount() <= 0) return;
                controller.useShuffle();
                _audio.play(Sfx.booster);
                _eventManager.triggerPowerUpEvent('SHUFFLE', Icons.shuffle_rounded, Toon.nebulaViolet, AppAssets.shuffle);
                await storage.setShuffleCount((storage.getShuffleCount() - 1).clamp(0, 999));
                if (mounted) {
                  _setBoosterMode(_BoosterMode.none);
                  _afterAction(controller);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _boosterButton(
              asset: AppAssets.hammer,
              label: 'Hammer',
              count: storage.getHammerCount(),
              active: _boosterMode == _BoosterMode.hammer,
              onTap: () {
                if (storage.getHammerCount() <= 0) return;
                _setBoosterMode(_boosterMode == _BoosterMode.hammer ? _BoosterMode.none : _BoosterMode.hammer);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _boosterButton(
              asset: AppAssets.bomb,
              label: 'Bomb',
              count: storage.getBombCount(),
              active: _boosterMode == _BoosterMode.bomb,
              onTap: () {
                if (storage.getBombCount() <= 0) return;
                _setBoosterMode(_boosterMode == _BoosterMode.bomb ? _BoosterMode.none : _BoosterMode.bomb);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _boosterButton({
    required String asset,
    required String label,
    required int count,
    required bool active,
    required VoidCallback onTap,
  }) {
    final disabled = count <= 0;
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: TapScale(
        onTap: disabled ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: active
                  ? const [Color(0xFFFFF0A0), Toon.gold]
                  : const [Color(0xFF8062FF), Color(0xFF5A3CE0)],
            ),
            border: Border.all(color: Toon.outline, width: 2.5),
            boxShadow: [
              BoxShadow(color: active ? const Color(0xFFC98A00) : const Color(0xFF3A22A8), offset: const Offset(0, 3)),
              if (active) BoxShadow(color: Toon.gold.withValues(alpha: 0.7), blurRadius: 14),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: active ? 1.18 : 1.0,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutBack,
                    child: Image.asset(asset,
                        width: 30,
                        height: 30,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(Icons.auto_awesome, color: Toon.gold, size: 24)),
                  ),
                  Positioned(
                    right: -10,
                    top: -7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Toon.pink,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Toon.outline, width: 2),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
                          child: child,
                        ),
                        child: Text('$count',
                            key: ValueKey(count),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              StrokeText(label, size: 11, stroke: active ? Toon.orange : Toon.outline, strokeWidth: 4, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── dock ─────────────────────────

  Widget _buildDock(GameController controller) {
    return SizedBox(
      key: _dockKey,
      height: 136,
      child: ToonPanel(
        dark: true,
        radius: 24,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: List.generate(3, (index) {
            final shape = controller.availableShapes[index];
            final isSelected = controller.selectedShapeIndex == index;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isSelected ? Toon.gold : Colors.white.withValues(alpha: .1), width: 3),
                    boxShadow: isSelected ? [BoxShadow(color: Toon.gold.withValues(alpha: 0.6), blurRadius: 14)] : null,
                  ),
                  child: GestureDetector(
                    onTap: shape == null
                        ? null
                        : () {
                      controller.selectShape(index);
                      _audio.play(Sfx.pick);
                      HapticsUtils.lightImpact();
                    },
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: shape == null
                          ? Container(
                        key: ValueKey('empty-$index'),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1.5),
                        ),
                      )
                          : Center(
                        key: ValueKey(shape.id),
                        child: FittedBox(fit: BoxFit.scaleDown, child: _buildDraggable(index, shape)),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDraggable(int index, BlockShape shape) {
    final pitch = _cellSize + _gap;
    final w = shape.colCount * pitch;
    final h = shape.rowCount * pitch;
    return Draggable<int>(
      data: index,
      maxSimultaneousDrags: 1,
      // The piece floats above the finger so it's never hidden under it.
      dragAnchorStrategy: (draggable, context, position) => Offset(w / 2, h + _lift),
      // Hit-test point = centre of the piece's top-left cell.
      feedbackOffset: Offset(pitch / 2 - w / 2, pitch / 2 - h - _lift),
      onDragStarted: () {
        _setBoosterMode(_BoosterMode.none);
        _audio.play(Sfx.pick);
        HapticsUtils.lightImpact();
      },
      onDragEnd: (_) => _clearHover(),
      onDraggableCanceled: (_, _) {
        _clearHover();
        _audio.play(Sfx.invalid, volume: 0.6);
      },
      feedback: Material(
        color: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.55, end: 1.0),
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutBack,
          builder: (_, s, child) => Transform.scale(
            scale: s,
            alignment: Alignment.bottomCenter,
            origin: const Offset(0, _lift),
            child: child,
          ),
          child: SizedBox(
            width: w,
            height: h,
            child: _boardScaleShape(shape, _cellSize),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.18, child: _buildShapeWidget(shape, cellSize: 20)),
      child: _buildShapeWidget(shape, cellSize: 20),
    );
  }

  /// Shape drawn at exactly the board's cell pitch, so it lines up with the ghost.
  Widget _boardScaleShape(BlockShape shape, double cellSize) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: shape.matrix.map((row) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: row.map((cell) {
            if (cell == 1) {
              return Padding(
                padding: EdgeInsets.all(_gap / 2),
                child: BlockCell(color: shape.color, size: cellSize, radius: 6),
              );
            }
            return SizedBox(width: cellSize + _gap, height: cellSize + _gap);
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _buildShapeWidget(BlockShape shape, {required double cellSize}) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: shape.matrix.map((row) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: row.map((cell) {
              if (cell == 1) {
                return Padding(
                  padding: const EdgeInsets.all(1.5),
                  child: BlockCell(color: shape.color, size: cellSize, radius: 5, isEmpty: false),
                );
              }
              return SizedBox(width: cellSize + 3, height: cellSize + 3);
            }).toList(),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLevelFailOverlay() {
    return Positioned.fill(
      child: Container(
        color: Toon.space0.withValues(alpha: .84),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ToonPanel(
                    radius: 30,
                    padding: const EdgeInsets.fromLTRB(20, 46, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 8),
                        const StrokeText('TIME UP!', size: 30, stroke: Toon.outline, strokeWidth: 8, color: Toon.red),
                        const SizedBox(height: 10),
                        const Text(
                          'No stars this time.\nTry again to unlock the next level.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Toon.creamBorder, fontSize: 14, fontWeight: FontWeight.w700, height: 1.3),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 1; i <= 3; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(Icons.star_rounded, size: 40,
                                    color: Colors.white.withValues(alpha: .22),
                                    shadows: const [Shadow(color: Toon.outline, offset: Offset(0, 2))]),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ToonButton(
                          label: 'RETRY',
                          icon: Icons.refresh_rounded,
                          pulse: true,
                          onTap: _restart,
                        ),
                        const SizedBox(height: 12),
                        ToonButton(
                          label: 'LEVELS',
                          icon: Icons.grid_view_rounded,
                          colors: const [Color(0xFF7AA8FF), Color(0xFF4A3BD8)],
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Positioned(
                    top: -32,
                    left: 0,
                    right: 0,
                    child: Center(child: ToonRibbon(text: 'LEVEL FAILED', width: 240, size: 24)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelWinOverlay(GameController controller) {
    final level = widget.levelNumber!;
    final stars = _levelStars.clamp(1, 3);
    final hasNext = level < 15;
    return Positioned.fill(
      child: Container(
        color: Toon.space0.withValues(alpha: .84),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ToonPanel(
                    radius: 30,
                    borderColor: Toon.gold.withValues(alpha: .9),
                    padding: const EdgeInsets.fromLTRB(20, 46, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 8),
                        StrokeText('LEVEL $level', size: 18, stroke: Toon.outline, strokeWidth: 5, letterSpacing: 1.2),
                        const SizedBox(height: 6),
                        const StrokeText('COMPLETED!', size: 30, stroke: Toon.outline, strokeWidth: 8, color: Toon.gold),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 1; i <= 3; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: 1),
                                  duration: Duration(milliseconds: 300 + i * 120),
                                  curve: Curves.elasticOut,
                                  builder: (_, v, child) => Transform.scale(scale: v, child: child),
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: i == 2 ? 54 : 44,
                                    color: stars >= i ? Toon.gold : Colors.white.withValues(alpha: .22),
                                    shadows: const [Shadow(color: Toon.outline, offset: Offset(0, 3))],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        StrokeText('SCORE ${controller.score}', size: 16, stroke: Toon.outline, strokeWidth: 4),
                        const SizedBox(height: 20),
                        if (hasNext)
                          ToonButton(
                            label: 'NEXT LEVEL',
                            icon: Icons.arrow_forward_rounded,
                            pulse: true,
                            onTap: () => Navigator.pop(context, 'next'),
                          )
                        else
                          ToonButton(
                            label: 'YOU WIN!',
                            icon: Icons.emoji_events_rounded,
                            pulse: true,
                            onTap: () => Navigator.pop(context),
                          ),
                        const SizedBox(height: 12),
                        ToonButton(
                          label: 'RETRY',
                          icon: Icons.refresh_rounded,
                          colors: const [Color(0xFFFFC14D), Toon.orange],
                          onTap: _restart,
                        ),
                        const SizedBox(height: 12),
                        ToonButton(
                          label: 'LEVELS',
                          icon: Icons.grid_view_rounded,
                          colors: const [Color(0xFF7AA8FF), Color(0xFF4A3BD8)],
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Positioned(
                    top: -32,
                    left: 0,
                    right: 0,
                    child: Center(child: ToonRibbon(text: 'LEVEL COMPLETE', width: 250, size: 22)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── pause ─────────────────────────

  Future<void> _showPauseDialog(BuildContext context, GameController controller) async {
    _pauseLevelTimer();
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Pause',
      barrierColor: Toon.space0.withValues(alpha: 0.75),
      transitionDuration: const Duration(milliseconds: 360),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: const Interval(0, .6)),
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .12), end: Offset.zero).animate(curved),
            child: ScaleTransition(scale: Tween<double>(begin: 0.7, end: 1.0).animate(curved), child: child),
          ),
        );
      },
      pageBuilder: (ctx, _, _) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ToonPanel(
                    radius: 30,
                    padding: const EdgeInsets.fromLTRB(20, 46, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PopIn(
                          delay: const Duration(milliseconds: 120),
                          child: ToonButton(
                            label: 'RESUME',
                            icon: Icons.play_arrow_rounded,
                            pulse: true,
                            onTap: () => Navigator.pop(ctx),
                          ),
                        ),
                        const SizedBox(height: 12),
                        PopIn(
                          delay: const Duration(milliseconds: 220),
                          child: ToonButton(
                            label: 'RESTART',
                            icon: Icons.refresh_rounded,
                            colors: const [Color(0xFFFFC14D), Toon.orange],
                            onTap: () {
                              Navigator.pop(ctx);
                              _restart();
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        PopIn(
                          delay: const Duration(milliseconds: 320),
                          child: ToonButton(
                            label: 'HOME',
                            icon: Icons.home_rounded,
                            colors: const [Color(0xFF5CC8FF), Toon.blue],
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Positioned(
                    top: -32,
                    left: 0,
                    right: 0,
                    child: Center(child: ToonRibbon(text: 'PAUSED', width: 220, size: 26)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (mounted) _resumeLevelTimer();
  }
}