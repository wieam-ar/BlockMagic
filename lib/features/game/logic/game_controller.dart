import 'dart:math';
import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/features/game/models/block_shape.dart';

class GameStateSnapshot {
  final List<List<int>> board;
  final List<BlockShape?> availableShapes;
  final int score;
  final int combo;

  GameStateSnapshot({
    required this.board,
    required this.availableShapes,
    required this.score,
    required this.combo,
  });
}

/// One board cell with the colour it had (used by the UI for animations).
class CellRef {
  final int row;
  final int col;
  final int color;
  const CellRef(this.row, this.col, this.color);
}

/// Everything the UI needs to animate and sound a move.
class PlaceResult {
  final bool placed;
  final List<CellRef> placedCells;
  final List<CellRef> clearedCells;
  final int lines;
  final int gained;
  final int combo;

  const PlaceResult({
    required this.placed,
    this.placedCells = const [],
    this.clearedCells = const [],
    this.lines = 0,
    this.gained = 0,
    this.combo = 0,
  });

  static const none = PlaceResult(placed: false);
}

class GameController extends ChangeNotifier {
  final StorageService _storageService;
  final int gridSize; // e.g. 8 or 10

  // 0 means empty, otherwise stores color value
  late List<List<int>> board;
  List<BlockShape?> availableShapes = [null, null, null];
  int score = 0;
  int bestScore = 0;
  int combo = 0;
  bool gameOver = false;
  bool isPaused = false;

  // Undo stack
  final List<GameStateSnapshot> _undoStack = [];

  GameController({required StorageService storageService, this.gridSize = 8})
      : _storageService = storageService {
    bestScore = _storageService.getBestScore();
    initGame();
  }

  void initGame() {
    board = List.generate(gridSize, (_) => List.generate(gridSize, (_) => 0));
    score = 0;
    combo = 0;
    gameOver = false;
    isPaused = false;
    _undoStack.clear();
    _generateNewShapes();
    notifyListeners();
  }

  void _generateNewShapes() {
    final random = Random();
    final allShapes = BlockShape.standardShapes;
    for (int i = 0; i < 3; i++) {
      final shape = allShapes[random.nextInt(allShapes.length)];
      final color = AppColors.blockColors[random.nextInt(AppColors.blockColors.length)];
      availableShapes[i] = BlockShape(
        id: '${shape.id}_${random.nextInt(10000)}',
        matrix: shape.matrix,
        color: color,
        name: shape.name,
      );
    }
    _checkGameOverCondition();
  }

  bool canPlaceShape(BlockShape shape, int targetRow, int targetCol) {
    final matrix = shape.matrix;
    final rows = shape.rowCount;
    final cols = shape.colCount;

    if (targetRow < 0 || targetCol < 0 || targetRow + rows > gridSize || targetCol + cols > gridSize) {
      return false;
    }

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (matrix[r][c] == 1 && board[targetRow + r][targetCol + c] != 0) {
          return false;
        }
      }
    }
    return true;
  }

  /// Which rows/columns would be completed if [shape] were dropped at the
  /// given cell. Used for the live "this will clear" preview.
  ({Set<int> rows, Set<int> cols}) previewClear(BlockShape shape, int tr, int tc) {
    if (!canPlaceShape(shape, tr, tc)) {
      return (rows: <int>{}, cols: <int>{});
    }
    bool filled(int r, int c) {
      final lr = r - tr;
      final lc = c - tc;
      if (lr >= 0 && lc >= 0 && lr < shape.rowCount && lc < shape.colCount && shape.matrix[lr][lc] == 1) {
        return true;
      }
      return board[r][c] != 0;
    }

    final rows = <int>{};
    final cols = <int>{};
    for (int r = 0; r < gridSize; r++) {
      if (List.generate(gridSize, (c) => c).every((c) => filled(r, c))) rows.add(r);
    }
    for (int c = 0; c < gridSize; c++) {
      if (List.generate(gridSize, (r) => r).every((r) => filled(r, c))) cols.add(c);
    }
    return (rows: rows, cols: cols);
  }

  PlaceResult placeShape(int shapeIndex, int targetRow, int targetCol) {
    if (shapeIndex < 0 || shapeIndex >= availableShapes.length) return PlaceResult.none;
    final shape = availableShapes[shapeIndex];
    if (shape == null || gameOver) return PlaceResult.none;
    if (!canPlaceShape(shape, targetRow, targetCol)) return PlaceResult.none;

    _saveStateForUndo();

    final matrix = shape.matrix;
    final colorValue = shape.color.toARGB32();
    final placedCells = <CellRef>[];

    for (int r = 0; r < shape.rowCount; r++) {
      for (int c = 0; c < shape.colCount; c++) {
        if (matrix[r][c] == 1) {
          board[targetRow + r][targetCol + c] = colorValue;
          placedCells.add(CellRef(targetRow + r, targetCol + c, colorValue));
        }
      }
    }

    final placedBlocks = shape.blockCount;
    var gained = placedBlocks * 10;
    _storageService.addBlocksPlaced(placedBlocks);

    availableShapes[shapeIndex] = null;

    final cleared = _checkAndClearLines();
    if (cleared.lines > 0) {
      combo++;
      gained += cleared.lines * 100 * combo;
      _storageService.addLinesCleared(cleared.lines);
    } else {
      combo = 0;
    }
    score += gained;

    if (score > bestScore) {
      bestScore = score;
      _storageService.setBestScore(bestScore);
    }

    if (availableShapes.every((s) => s == null)) {
      _generateNewShapes();
    } else {
      _checkGameOverCondition();
    }

    notifyListeners();
    return PlaceResult(
      placed: true,
      placedCells: placedCells,
      clearedCells: cleared.cells,
      lines: cleared.lines,
      gained: gained,
      combo: combo,
    );
  }

  ({List<CellRef> cells, int lines}) _checkAndClearLines() {
    final rowsToClear = <int>[];
    final colsToClear = <int>[];

    for (int r = 0; r < gridSize; r++) {
      if (board[r].every((v) => v != 0)) rowsToClear.add(r);
    }
    for (int c = 0; c < gridSize; c++) {
      var full = true;
      for (int r = 0; r < gridSize; r++) {
        if (board[r][c] == 0) {
          full = false;
          break;
        }
      }
      if (full) colsToClear.add(c);
    }

    final keys = <int>{};
    final cells = <CellRef>[];
    void collect(int r, int c) {
      if (keys.add(r * gridSize + c)) cells.add(CellRef(r, c, board[r][c]));
    }

    for (final r in rowsToClear) {
      for (int c = 0; c < gridSize; c++) {
        collect(r, c);
      }
    }
    for (final c in colsToClear) {
      for (int r = 0; r < gridSize; r++) {
        collect(r, c);
      }
    }
    for (final cell in cells) {
      board[cell.row][cell.col] = 0;
    }

    return (cells: cells, lines: rowsToClear.length + colsToClear.length);
  }

  void _checkGameOverCondition() {
    if (gameOver) return;
    var anyFit = false;
    for (final shape in availableShapes) {
      if (shape == null) continue;
      for (int r = 0; r < gridSize && !anyFit; r++) {
        for (int c = 0; c < gridSize; c++) {
          if (canPlaceShape(shape, r, c)) {
            anyFit = true;
            break;
          }
        }
      }
      if (anyFit) break;
    }

    if (!anyFit && availableShapes.any((s) => s != null)) {
      gameOver = true;
      _storageService.incrementTotalGames();
    }
  }

  void _saveStateForUndo() {
    _undoStack.add(GameStateSnapshot(
      board: board.map((row) => List<int>.from(row)).toList(),
      availableShapes: List<BlockShape?>.from(availableShapes),
      score: score,
      combo: combo,
    ));
    if (_undoStack.length > 5) {
      _undoStack.removeAt(0);
    }
  }

  // Boosters
  bool useUndo() {
    if (_undoStack.isEmpty) return false;
    final snapshot = _undoStack.removeLast();
    board = snapshot.board;
    availableShapes = snapshot.availableShapes;
    score = snapshot.score;
    combo = snapshot.combo;
    gameOver = false;
    notifyListeners();
    return true;
  }

  void useShuffle() {
    _generateNewShapes();
    notifyListeners();
  }

  /// Returns the removed cells (empty list = nothing happened).
  List<CellRef> useHammer(int row, int col) {
    if (row < 0 || col < 0 || row >= gridSize || col >= gridSize) return const [];
    if (board[row][col] == 0) return const [];
    final removed = [CellRef(row, col, board[row][col])];
    board[row][col] = 0;
    _checkGameOverCondition();
    notifyListeners();
    return removed;
  }

  /// Clears a 3x3 area. Returns the removed cells (empty = nothing happened).
  List<CellRef> useBomb(int centerRow, int centerCol) {
    final removed = <CellRef>[];
    for (int r = max(0, centerRow - 1); r <= min(gridSize - 1, centerRow + 1); r++) {
      for (int c = max(0, centerCol - 1); c <= min(gridSize - 1, centerCol + 1); c++) {
        if (board[r][c] != 0) {
          removed.add(CellRef(r, c, board[r][c]));
          board[r][c] = 0;
        }
      }
    }
    if (removed.isNotEmpty) {
      _checkGameOverCondition();
      notifyListeners();
    }
    return removed;
  }
}
