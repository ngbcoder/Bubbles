import 'dart:math';

import 'package:bubbles/engine/grid_engine.dart';
import 'package:bubbles/models/cell_coord.dart';
import 'package:flutter_test/flutter_test.dart';

List<List<int>> _emptyGrid() => List<List<int>>.generate(
      GridEngine.rows,
      (_) => List<int>.filled(GridEngine.cols, GridEngine.emptyCell),
    );

void main() {
  group('GridEngine.generateGrid', () {
    test('creates 12x10 grid with colors in 0..colorCount-1', () {
      final grid = GridEngine.generateGrid(colorCount: 5, random: Random(42));
      expect(grid.length, 12);
      for (final row in grid) {
        expect(row.length, 10);
        for (final cell in row) {
          expect(cell, inInclusiveRange(0, 4));
        }
      }
    });
  });

  group('GridEngine.findCluster', () {
    test('returns empty set for empty cell or out-of-bounds', () {
      final grid = _emptyGrid();
      expect(GridEngine.findCluster(grid, 0, 0), isEmpty);
      expect(GridEngine.findCluster(grid, -1, 0), isEmpty);
      expect(GridEngine.findCluster(grid, 12, 0), isEmpty);
      expect(GridEngine.findCluster(grid, 0, 10), isEmpty);
    });

    test('returns empty set for singleton bubble and ignores diagonals', () {
      final grid = _emptyGrid();
      grid[5][5] = 1;
      grid[6][6] = 1; // diagonal only
      expect(GridEngine.findCluster(grid, 5, 5), isEmpty);
    });

    test('finds connected orthogonal cluster of size >= 2', () {
      final grid = _emptyGrid();
      grid[10][2] = 2;
      grid[10][3] = 2;
      grid[11][3] = 2;
      grid[11][4] = 2;
      grid[9][2] = 0; // different color

      final cluster = GridEngine.findCluster(grid, 10, 2);
      expect(
        cluster,
        equals({
          const CellCoord(10, 2),
          const CellCoord(10, 3),
          const CellCoord(11, 3),
          const CellCoord(11, 4),
        }),
      );
    });
  });

  group('GridEngine scoring & bonus', () {
    test('quadratic scoring matches n * (n - 1)', () {
      expect(GridEngine.calculateClusterScore(0), 0);
      expect(GridEngine.calculateClusterScore(1), 0);
      expect(GridEngine.calculateClusterScore(2), 2);
      expect(GridEngine.calculateClusterScore(5), 20);
      expect(GridEngine.calculateClusterScore(10), 90);
      expect(GridEngine.calculateClusterScore(20), 380);
      expect(GridEngine.calculateClusterScore(30), 870);
    });

    test('end-of-board bonus awards +500 for 0 and +250 for 1..4', () {
      expect(GridEngine.calculateEndBonus(0), 500);
      expect(GridEngine.calculateEndBonus(1), 250);
      expect(GridEngine.calculateEndBonus(4), 250);
      expect(GridEngine.calculateEndBonus(5), 0);
      expect(GridEngine.calculateEndBonus(12), 0);
    });
  });

  group('GridEngine.popAndApplyGravity', () {
    test('drops bubbles vertically within a column', () {
      final grid = _emptyGrid();
      grid[8][9] = 3;
      grid[9][9] = 1;
      grid[10][9] = 1;
      grid[11][9] = 2;

      final after = GridEngine.popAndApplyGravity(
        grid,
        {const CellCoord(9, 9), const CellCoord(10, 9)},
      );

      expect(after[11][9], 2);
      expect(after[10][9], 3);
      expect(after[9][9], GridEngine.emptyCell);
      expect(after[8][9], GridEngine.emptyCell);
    });

    test('shifts non-empty columns rightward when a column becomes empty', () {
      final grid = _emptyGrid();
      // Column 7 has one bubble at bottom
      grid[11][7] = 0;
      // Column 8 has a cluster of two bubbles that will be popped
      grid[10][8] = 1;
      grid[11][8] = 1;
      // Column 9 has one bubble at bottom
      grid[11][9] = 2;

      final after = GridEngine.popAndApplyGravity(
        grid,
        {const CellCoord(10, 8), const CellCoord(11, 8)},
      );

      // Column 9 stays at 9, column 7 shifts right into column 8, column 7 becomes empty
      expect(after[11][9], 2);
      expect(after[11][8], 0);
      expect(after[11][7], GridEngine.emptyCell);
    });
  });

  group('GridEngine.hasValidMoves', () {
    test('returns true when orthogonal pair exists, false otherwise', () {
      final grid = _emptyGrid();
      expect(GridEngine.hasValidMoves(grid), isFalse);

      grid[11][8] = 0;
      grid[11][9] = 1;
      grid[10][9] = 0;
      expect(GridEngine.hasValidMoves(grid), isFalse);

      grid[10][8] = 0;
      expect(GridEngine.hasValidMoves(grid), isTrue);
    });
  });
}
