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

  // Library of standard block shapes
  static List<BlockShape> get standardShapes {
    return [
      // 1x1 Single
      BlockShape(
        id: 'single_1x1',
        matrix: [[1]],
        color: AppColors.electricBlue,
        name: 'Single',
      ),
      // Domino 1x2 horizontal
      BlockShape(
        id: 'domino_1x2',
        matrix: [[1, 1]],
        color: AppColors.neonCyan,
        name: 'Domino H',
      ),
      // Domino 2x1 vertical
      BlockShape(
        id: 'domino_2x1',
        matrix: [[1], [1]],
        color: AppColors.neonCyan,
        name: 'Domino V',
      ),
      // Line 3 horizontal
      BlockShape(
        id: 'line_3h',
        matrix: [[1, 1, 1]],
        color: AppColors.brightOrange,
        name: 'Line 3H',
      ),
      // Line 3 vertical
      BlockShape(
        id: 'line_3v',
        matrix: [[1], [1], [1]],
        color: AppColors.brightOrange,
        name: 'Line 3V',
      ),
      // Line 4 horizontal
      BlockShape(
        id: 'line_4h',
        matrix: [[1, 1, 1, 1]],
        color: AppColors.goldenYellow,
        name: 'Line 4H',
      ),
      // Line 4 vertical
      BlockShape(
        id: 'line_4v',
        matrix: [[1], [1], [1], [1]],
        color: AppColors.goldenYellow,
        name: 'Line 4V',
      ),
      // Square 2x2
      BlockShape(
        id: 'square_2x2',
        matrix: [
          [1, 1],
          [1, 1],
        ],
        color: AppColors.green,
        name: 'Square 2x2',
      ),
      // Corner 3 (L small)
      BlockShape(
        id: 'corner_3_1',
        matrix: [
          [1, 0],
          [1, 1],
        ],
        color: AppColors.pink,
        name: 'Corner 3',
      ),
      // Corner 3 rotated
      BlockShape(
        id: 'corner_3_2',
        matrix: [
          [1, 1],
          [0, 1],
        ],
        color: AppColors.pink,
        name: 'Corner 3 R',
      ),
      // L shape 4
      BlockShape(
        id: 'l_shape_4',
        matrix: [
          [1, 0],
          [1, 0],
          [1, 1],
        ],
        color: AppColors.electricBlue,
        name: 'L-Shape',
      ),
      // T shape
      BlockShape(
        id: 't_shape',
        matrix: [
          [1, 1, 1],
          [0, 1, 0],
        ],
        color: AppColors.goldenYellow,
        name: 'T-Shape',
      ),
      // Z shape
      BlockShape(
        id: 'z_shape',
        matrix: [
          [1, 1, 0],
          [0, 1, 1],
        ],
        color: AppColors.brightOrange,
        name: 'Z-Shape',
      ),
    ];
  }
}
