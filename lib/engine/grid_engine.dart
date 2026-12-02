import 'dart:collection';
import 'dart:math';

import '../models/cell_coord.dart';

/// Pure game-board algorithms for the 12x10 Bubble Breaker grid.
abstract final class GridEngine {
  static const int rows = 12;
  static const int cols = 10;
  static const int emptyCell = -1;

  /// Generates a fresh 12x10 grid with random colors in `0 .. colorCount - 1`.
  static List<List<int>> generateGrid({
    required int colorCount,
    Random? random,
  }) {
    final rng = random ?? Random();
    return List<List<int>>.generate(
      rows,
      (_) => List<int>.generate(cols, (_) => rng.nextInt(colorCount)),
    );
  }

  /// Returns a deep copy of [grid].
  static List<List<int>> cloneGrid(List<List<int>> grid) {
    return List<List<int>>.generate(
      grid.length,
      (r) => List<int>.from(grid[r]),
    );
  }

  /// Runs orthogonal BFS from ([startRow], [startCol]).
  /// Returns the connected cluster if its size is >= 2; otherwise empty set.
  static Set<CellCoord> findCluster(
    List<List<int>> grid,
    int startRow,
    int startCol,
  ) {
    if (startRow < 0 || startRow >= rows || startCol < 0 || startCol >= cols) {
      return const {};
    }

    final targetColor = grid[startRow][startCol];
    if (targetColor == emptyCell) return const {};

    final cluster = <CellCoord>{};
    final visited = <CellCoord>{};
    final queue = Queue<CellCoord>()..add(CellCoord(startRow, startCol));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (!visited.add(current)) continue;

      if (grid[current.row][current.col] != targetColor) continue;

      cluster.add(current);
      const deltas = [
        (-1, 0),
        (1, 0),
        (0, -1),
        (0, 1),
      ];
      for (final (dr, dc) in deltas) {
        final nr = current.row + dr;
        final nc = current.col + dc;
        if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
          final next = CellCoord(nr, nc);
          if (!visited.contains(next)) {
            queue.add(next);
          }
        }
      }
    }

    return cluster.length >= 2 ? cluster : const {};
  }

  /// Quadratic scoring: n * (n - 1) for a popped cluster of size n.
  static int calculateClusterScore(int clusterSize) {
    if (clusterSize < 2) return 0;
    return clusterSize * (clusterSize - 1);
  }

  /// End-of-board clearance bonus:
  /// +500 for 0 remaining bubbles, +250 for 1..4 remaining bubbles, 0 otherwise.
  static int calculateEndBonus(int remainingBubbles) {
    if (remainingBubbles == 0) return 500;
    if (remainingBubbles >= 1 && remainingBubbles <= 4) return 250;
    return 0;
  }

  /// Counts the number of non-empty bubbles remaining in [grid].
  static int countRemainingBubbles(List<List<int>> grid) {
    var count = 0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (grid[r][c] != emptyCell) count++;
      }
    }
    return count;
  }

  /// Removes [cluster] from [grid] and applies two-phase gravity:
  /// 1. Vertical drop within each column.
  /// 2. Right-aligned horizontal column shift to close empty columns.
  static List<List<int>> popAndApplyGravity(
    List<List<int>> grid,
    Set<CellCoord> cluster,
  ) {
    final next = cloneGrid(grid);
    for (final cell in cluster) {
      next[cell.row][cell.col] = emptyCell;
    }

    // Phase 1: Vertical drop per column.
    for (var c = 0; c < cols; c++) {
      var writeRow = rows - 1;
      for (var r = rows - 1; r >= 0; r--) {
        if (next[r][c] != emptyCell) {
          next[writeRow][c] = next[r][c];
          if (writeRow != r) {
            next[r][c] = emptyCell;
          }
          writeRow--;
        }
      }
    }

    // Phase 2: Right-aligned horizontal column shift.
    var writeCol = cols - 1;
    for (var c = cols - 1; c >= 0; c--) {
      final hasBubble = _columnHasBubble(next, c);
      if (hasBubble) {
        if (writeCol != c) {
          for (var r = 0; r < rows; r++) {
            next[r][writeCol] = next[r][c];
            next[r][c] = emptyCell;
          }
        }
        writeCol--;
      }
    }

    return next;
  }

  static bool _columnHasBubble(List<List<int>> grid, int col) {
    for (var r = 0; r < rows; r++) {
      if (grid[r][col] != emptyCell) return true;
    }
    return false;
  }

  /// Scans the grid for any adjacent orthogonal matching pair.
  static bool hasValidMoves(List<List<int>> grid) {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final color = grid[r][c];
        if (color == emptyCell) continue;
        if (r + 1 < rows && grid[r + 1][c] == color) return true;
        if (c + 1 < cols && grid[r][c + 1] == color) return true;
      }
    }
    return false;
  }
}
