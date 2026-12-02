import 'package:bubbles/engine/grid_engine.dart';
import 'package:bubbles/models/cell_coord.dart';
import 'package:bubbles/models/difficulty.dart';
import 'package:bubbles/state/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

List<List<int>> _emptyGrid() => List<List<int>>.generate(
      GridEngine.rows,
      (_) => List<int>.filled(GridEngine.cols, GridEngine.emptyCell),
    );

void main() {
  group('GameController', () {
    test('two-tap flow selects cluster then pops and updates score', () {
      final grid = _emptyGrid();
      grid[10][9] = 0;
      grid[11][9] = 0;
      grid[11][8] = 1;
      grid[10][8] = 1;

      final controller = GameController(initialGrid: grid);

      // First tap selects cluster and shows preview points
      controller.tapCell(10, 9);
      expect(
        controller.state.selectedCluster,
        equals({const CellCoord(10, 9), const CellCoord(11, 9)}),
      );
      expect(controller.state.previewPoints, 2);
      expect(controller.state.score, 0);

      // Second tap pops cluster
      controller.tapCell(11, 9);
      expect(controller.state.selectedCluster, isEmpty);
      expect(controller.state.previewPoints, 0);
      expect(controller.state.score, 2);
      expect(controller.state.canUndo, isTrue);
    });

    test('tapping empty or singleton cell clears active selection', () {
      final grid = _emptyGrid();
      grid[10][9] = 0;
      grid[11][9] = 0;
      grid[11][8] = 2; // singleton

      final controller = GameController(initialGrid: grid);
      controller.tapCell(10, 9);
      expect(controller.state.selectedCluster, isNotEmpty);

      // Tap singleton
      controller.tapCell(11, 8);
      expect(controller.state.selectedCluster, isEmpty);
      expect(controller.state.previewPoints, 0);

      // Select again then tap empty cell
      controller.tapCell(10, 9);
      expect(controller.state.selectedCluster, isNotEmpty);
      controller.tapCell(0, 0);
      expect(controller.state.selectedCluster, isEmpty);
    });

    test('single-step undo restores previous grid and score then invalidates',
        () {
      final grid = _emptyGrid();
      grid[10][9] = 0;
      grid[11][9] = 0;
      grid[10][8] = 1;
      grid[11][8] = 1;

      final controller = GameController(initialGrid: grid);
      controller.tapCell(10, 9);
      controller.tapCell(11, 9);
      expect(controller.state.score, 2);
      expect(controller.state.canUndo, isTrue);

      controller.undo();
      expect(controller.state.score, 0);
      expect(controller.state.canUndo, isFalse);
      expect(controller.state.grid[10][9], 0);
      expect(controller.state.grid[11][9], 0);
    });

    test('detects game over and awards full-board clear bonus', () {
      final grid = _emptyGrid();
      grid[10][9] = 0;
      grid[11][9] = 0;

      final controller = GameController(initialGrid: grid);
      controller.tapCell(10, 9);
      controller.tapCell(10, 9);

      expect(controller.state.isGameOver, isTrue);
      expect(controller.state.endBonus, 500);
      expect(controller.state.score, 502);
      expect(controller.state.currentHighScore, 502);
      expect(controller.state.canUndo, isFalse);
    });

    test('setDifficulty resets game with new difficulty', () {
      final controller = GameController(initialDifficulty: Difficulty.easy);
      controller.setDifficulty(Difficulty.hard);
      expect(controller.state.difficulty, Difficulty.hard);
      expect(controller.state.score, 0);
      expect(controller.state.isGameOver, isFalse);
    });
  });
}
