import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/services/audio_service.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/asset_icon_button.dart';
import 'package:blockmagic/core/widgets/block_cell.dart';
import 'package:blockmagic/core/widgets/game_background.dart';
import 'package:blockmagic/core/widgets/neon_panel.dart';
import 'package:blockmagic/core/widgets/tap_scale.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/models/block_shape.dart';
import 'package:blockmagic/features/game/screens/game_over_screen.dart';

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

/// Confetti-like burst drawn over the board when cells are cleared.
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
      paint.color = p.color.withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.drawCircle(Offset(cx + dx, cy + dy), p.size * (1 - t * 0.7), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) =>
      old.particles != particles || old.cell != cell || old.gap != gap;
}

class GameScreen extends StatefulWidget {
  final String modeName;
  const GameScreen({super.key, required this.modeName});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const double _gap = 3; // spacing between board cells
  static const double _lift = 84; // how far the dragged piece floats above the finger

  _BoosterMode _boosterMode = _BoosterMode.none;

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

  AudioService get _audio => context.read<AudioService>();

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _clearCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _floatCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    _clearCtrl.dispose();
    _shakeCtrl.dispose();
    _floatCtrl.dispose();
    _pulseCtrl.dispose();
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
    if (_hoverRow != null || _hoverCol != null || _hoverShapeIndex != null || _previewRows.isNotEmpty || _previewCols.isNotEmpty) {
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
    if (idx == null) return AppColors.neonCyan;
    return controller.availableShapes[idx]?.color ?? AppColors.neonCyan;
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

  void _afterAction(GameController ctrl) {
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
        res.combo > 1 ? AppColors.pink : AppColors.goldenYellow,
        big: res.lines >= 2 || res.combo > 1,
      );
    } else if (res.gained > 0) {
      _showFloat('+${res.gained}', Colors.white);
    }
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
      _popKeys = {};
      _clearing = {};
      _floatText = '';
    });
    _setBoosterMode(_BoosterMode.none);
    ctrl.initGame();
    _audio.play(Sfx.pick);
  }

  // ───────────────────────── build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final gameController = context.watch<GameController>();
    final storage = context.read<StorageService>();
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: Stack(
        children: [
          GameBackground(
            imagePath: AppAssets.bg,
            imageOpacity: 0.22,
            gradientColors: [
              AppColors.deepPurple.withValues(alpha: 0.88),
              AppColors.deepPurple.withValues(alpha: 0.72),
              const Color(0xFF090418).withValues(alpha: 0.95),
            ],
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                child: Column(
                  children: [
                    _buildHud(context, gameController),
                    const SizedBox(height: 8),
                    _buildComboAndMode(gameController),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: size.width > 500 ? 500 : size.width),
                          child: _buildBoard(gameController, storage),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildBoosterBar(gameController, storage),
                    const SizedBox(height: 10),
                    _buildDock(gameController),
                  ],
                ),
              ),
            ),
          ),
          if (gameController.gameOver && _gameOverShown) GameOverScreen(onRetry: _restart),
        ],
      ),
    );
  }

  Widget _buildHud(BuildContext context, GameController controller) {
    return Row(
      children: [
        AssetIconButton(
          assetPath: AppAssets.btnBack,
          fallbackIcon: Icons.arrow_back_ios_new_rounded,
          size: 44,
          padding: 9,
          onTap: () => Navigator.pop(context),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                widget.modeName.toUpperCase(),
                style: TextStyle(
                  color: AppColors.neonCyan.withValues(alpha: 0.85),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: controller.score),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, _) => Text(
                    '$value',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      shadows: [Shadow(color: AppColors.electricBlue, blurRadius: 16)],
                    ),
                  ),
                ),
              ),
              Text(
                'BEST ${controller.bestScore}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        AssetIconButton(
          assetPath: AppAssets.btnPause,
          fallbackIcon: Icons.pause_rounded,
          size: 44,
          padding: 9,
          onTap: () => _showPauseDialog(context, controller),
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
      height: 34,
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
                    child: _chip('COMBO x${controller.combo}!', AppColors.pink),
                  )
                : const SizedBox.shrink(key: ValueKey('no-combo')),
          ),
          if (hasCombo && boosterText != null) const SizedBox(width: 8),
          if (boosterText != null)
            Flexible(
              child: GestureDetector(
                onTap: () => _setBoosterMode(_BoosterMode.none),
                child: _chip(boosterText, AppColors.goldenYellow),
              ),
            ),
          if (!hasCombo && boosterText == null)
            Text(
              'Place blocks to clear rows & columns',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 11, fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.7)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 10)],
      ),
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.4),
      ),
    );
  }

  // ───────────────────────── board ─────────────────────────

  Widget _buildBoard(GameController controller, StorageService storage) {
    final boosterActive = _boosterMode != _BoosterMode.none;
    return AspectRatio(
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
              child: NeonPanel(
                padding: const EdgeInsets.all(10),
                borderRadius: 28,
                borderColor: AppColors.electricBlue.withValues(alpha: 0.45),
                color: AppColors.gridBackground.withValues(alpha: 0.96),
                boxShadow: [
                  BoxShadow(color: AppColors.electricBlue.withValues(alpha: 0.22), blurRadius: 24, spreadRadius: 1),
                  BoxShadow(color: AppColors.pink.withValues(alpha: 0.08), blurRadius: 30),
                ],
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
                          color: AppColors.goldenYellow.withValues(alpha: 0.35 + 0.55 * _pulseCtrl.value),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldenYellow.withValues(alpha: 0.12 + 0.25 * _pulseCtrl.value),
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
                              borderRadius: BorderRadius.circular(6),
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
                    child: Text(
                      _floatText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _floatColor,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        shadows: [
                          Shadow(color: Colors.black.withValues(alpha: 0.8), blurRadius: 6, offset: const Offset(0, 2)),
                          Shadow(color: _floatColor.withValues(alpha: 0.8), blurRadius: 18),
                        ],
                      ),
                    ),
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
    if (_boosterMode == _BoosterMode.none) return;
    final cellPos = _cellAt(global, controller.gridSize);
    if (cellPos == null) return;
    final (r, c) = cellPos;
    final n = controller.gridSize;

    if (_boosterMode == _BoosterMode.hammer) {
      final removed = controller.useHammer(r, c);
      if (removed.isEmpty) {
        _audio.play(Sfx.invalid);
        return;
      }
      _startClearFx(removed, n);
      _audio.play(Sfx.booster);
      HapticsUtils.mediumImpact();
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
      await storage.setBombCount((storage.getBombCount() - 1).clamp(0, 999));
      if (mounted) {
        _setBoosterMode(_BoosterMode.none);
        _afterAction(controller);
      }
    }
  }

  // ───────────────────────── boosters ─────────────────────────

  Widget _buildBoosterBar(GameController controller, StorageService storage) {
    return NeonPanel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      borderRadius: 20,
      borderColor: Colors.white.withValues(alpha: 0.1),
      color: AppColors.cardDark.withValues(alpha: 0.72),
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
    final color = active ? AppColors.goldenYellow : AppColors.neonCyan;
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: TapScale(
        onTap: disabled ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: active ? color.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.04),
            border: Border.all(color: active ? color.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.08)),
            boxShadow: active ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 12)] : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: active ? 1.15 : 1.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: Image.asset(asset, width: 30, height: 30, fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(Icons.auto_awesome, color: color, size: 24)),
                  ),
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.brightOrange,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                        child: Text('$count',
                            key: ValueKey(count),
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 10, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── dock ─────────────────────────

  Widget _buildDock(GameController controller) {
    return SizedBox(
      height: 128,
      child: NeonPanel(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        borderRadius: 24,
        borderColor: AppColors.neonCyan.withValues(alpha: 0.2),
        color: AppColors.cardDark.withValues(alpha: 0.72),
        child: Row(
          children: List.generate(3, (index) {
            final shape = controller.availableShapes[index];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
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
                            color: Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                          ),
                        )
                      : Center(key: ValueKey(shape.id), child: _buildDraggable(index, shape)),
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
        color: Colors.white.withValues(alpha: 0.02),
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

  // ───────────────────────── pause ─────────────────────────

  void _showPauseDialog(BuildContext context, GameController controller) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Pause',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved), child: child),
        );
      },
      pageBuilder: (ctx, _, _) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: NeonPanel(
                padding: const EdgeInsets.all(20),
                borderRadius: 28,
                borderColor: AppColors.neonCyan.withValues(alpha: 0.35),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(AppAssets.btnPause, width: 56, height: 56,
                        errorBuilder: (_, _, _) => const Icon(Icons.pause_circle_filled_rounded, color: AppColors.neonCyan, size: 56)),
                    const SizedBox(height: 12),
                    const Text('GAME PAUSED', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 18),
                    _dialogButton('Resume', AppAssets.btnPlay, [AppColors.electricBlue, const Color(0xFF0D66D0)], () => Navigator.pop(ctx)),
                    const SizedBox(height: 10),
                    _dialogButton('Restart', AppAssets.btnRestart, [AppColors.brightOrange, const Color(0xFFD45500)], () {
                      Navigator.pop(ctx);
                      _restart();
                    }),
                    const SizedBox(height: 10),
                    _dialogButton('Home', AppAssets.btnHome, [AppColors.pink, const Color(0xFFB32588)], () {
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogButton(String label, String asset, List<Color> colors, VoidCallback onTap) {
    return TapScale(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: colors.first.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(asset, width: 24, height: 24, errorBuilder: (_, _, _) => const SizedBox()),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
