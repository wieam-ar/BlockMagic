import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/features/game/logic/game_controller.dart';
import 'package:blockmagic/features/game/models/block_shape.dart';
import 'package:flutter/material.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('GameController initialization test (6x6 grid)', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 6);

    expect(controller.gridSize, 6);
    expect(controller.score, 0);
    expect(controller.gameOver, false);
    expect(controller.availableShapes.length, 3);
  });

  test('Five required piece shapes existence test', () {
    final shapes = BlockShape.standardShapes;
    expect(shapes.length, 5);
    // 1. Single block (1x1)
    expect(shapes.any((s) => s.matrix.length == 1 && s.matrix[0].length == 1), true);
    // 2. Horizontal duo (1x2)
    expect(shapes.any((s) => s.matrix.length == 1 && s.matrix[0].length == 2), true);
    // 3. Vertical duo (2x1)
    expect(shapes.any((s) => s.matrix.length == 2 && s.matrix[0].length == 1), true);
    // 4. Square 2x2
    expect(shapes.any((s) => s.matrix.length == 2 && s.matrix[0].length == 2 && s.blockCount == 4), true);
    // 5. L-shaped piece
    expect(shapes.any((s) => s.name == 'L-Shaped'), true);
  });

  test('Piece selection and placement test (scoring +1 per block)', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 6);

    final singleShape = BlockShape(
      id: 'test_1x1',
      matrix: [[1]],
      color: Colors.blue,
      name: 'Single',
    );
    controller.availableShapes[0] = singleShape;

    // Select shape 0
    controller.selectShape(0);
    expect(controller.selectedShapeIndex, 0);

    expect(controller.canPlaceShape(singleShape, 0, 0), true);

    // Place selected shape
    final res = controller.placeSelectedShape(0, 0);
    expect(res.placed, true);
    expect(controller.board[0][0], Colors.blue.toARGB32());
    expect(controller.score, 1); // +1 point for 1 successfully placed block
    expect(controller.availableShapes[0], null);
    expect(controller.selectedShapeIndex, null);
  });

  test('Row and column clearing scoring test (+5 per row, +5 per col)', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 6);

    // Fill row 0 except cell (0, 5)
    for (int c = 0; c < 5; c++) {
      controller.board[0][c] = Colors.red.toARGB32();
    }

    final singleShape = BlockShape(
      id: 'test_1x1',
      matrix: [[1]],
      color: Colors.blue,
      name: 'Single',
    );
    controller.availableShapes[0] = singleShape;

    // Place single block at (0, 5) to complete row 0
    controller.selectShape(0);
    final res = controller.placeSelectedShape(0, 5);

    expect(res.placed, true);
    expect(res.lines, 1); // 1 completed row
    // Score: 1 block placed (+1) + 1 completed row (+5) = 6 points
    expect(controller.score, 6);
  });

  test('Undo functionality test', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 6);

    final singleShape = BlockShape(
      id: 'test_1x1',
      matrix: [[1]],
      color: Colors.blue,
      name: 'Single',
    );
    controller.availableShapes[0] = singleShape;

    controller.selectShape(0);
    controller.placeSelectedShape(0, 0);
    expect(controller.board[0][0], Colors.blue.toARGB32());
    expect(controller.score, 1);

    bool undid = controller.useUndo();
    expect(undid, true);
    expect(controller.board[0][0], 0);
    expect(controller.score, 0);
  });
}
