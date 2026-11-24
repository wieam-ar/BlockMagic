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

  test('GameController initialization test', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 8);

    expect(controller.gridSize, 8);
    expect(controller.score, 0);
    expect(controller.gameOver, false);
    expect(controller.availableShapes.length, 3);
  });

  test('Shape placement and scoring test', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 8);

    // Force a known shape (e.g., 1x1 Single) into availableShapes[0]
    final singleShape = BlockShape(
      id: 'test_1x1',
      matrix: [[1]],
      color: Colors.blue,
      name: 'Single',
    );
    controller.availableShapes[0] = singleShape;

    expect(controller.canPlaceShape(singleShape, 0, 0), true);

    controller.placeShape(0, 0, 0);

    expect(controller.board[0][0], Colors.blue.toARGB32());
    expect(controller.score, 10);
    expect(controller.availableShapes[0], null);
  });

  test('Undo functionality test', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 8);

    final singleShape = BlockShape(
      id: 'test_1x1',
      matrix: [[1]],
      color: Colors.blue,
      name: 'Single',
    );
    controller.availableShapes[0] = singleShape;

    controller.placeShape(0, 0, 0);
    expect(controller.board[0][0], Colors.blue.toARGB32());
    expect(controller.score, 10);

    bool undid = controller.useUndo();
    expect(undid, true);
    expect(controller.board[0][0], 0);
    expect(controller.score, 0);
  });

  test('Hammer booster test', () async {
    final storage = StorageService();
    await storage.init();
    final controller = GameController(storageService: storage, gridSize: 8);

    controller.board[2][2] = Colors.red.toARGB32();
    expect(controller.board[2][2], Colors.red.toARGB32());

    controller.useHammer(2, 2);
    expect(controller.board[2][2], 0);
  });
}
