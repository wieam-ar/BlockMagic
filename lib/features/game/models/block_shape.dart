import 'package:flutter/material.dart';
import 'package:blockmagic/core/constants/colors.dart';

class BlockShape {
  final String id;
  final List<List<int>> matrix;
  final Color color;
  final String name;

  const BlockShape({
    required this.id,
    required this.matrix,
    required this.color,
    required this.name,
  });

  int get rowCount => matrix.length;
  int get colCount => matrix.isEmpty ? 0 : matrix[0].length;

  int get blockCount {
    int count = 0;
    for (var row in matrix) {
      for (var val in row) {
        if (val == 1) count++;
      }
    }
    return count;
  }

  // The 5 required block shapes with exact orientations
  static List<BlockShape> get standardShapes {
    return [
      // 1. Single block (1x1)
      BlockShape(
        id: 'single_1x1',
        matrix: [[1]],
        color: AppColors.electricBlue,
        name: 'Single',
      ),
      // 2. Horizontal duo (1x2)
      BlockShape(
        id: 'domino_1x2',
        matrix: [[1, 1]],
        color: AppColors.neonCyan,
        name: 'Horizontal Duo',
      ),
      // 3. Vertical duo (2x1)
      BlockShape(
        id: 'domino_2x1',
        matrix: [[1], [1]],
        color: AppColors.neonCyan,
        name: 'Vertical Duo',
      ),
      // 4. Square 2x2
      BlockShape(
        id: 'square_2x2',
        matrix: [
          [1, 1],
          [1, 1],
        ],
        color: AppColors.green,
        name: 'Square 2x2',
      ),
      // 5. L-shaped piece
      BlockShape(
        id: 'l_shape_3',
        matrix: [
          [1, 0],
          [1, 1],
        ],
        color: AppColors.pink,
        name: 'L-Shaped',
      ),
    ];
  }
}
