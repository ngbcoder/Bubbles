import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/grid_engine.dart';
import '../models/cell_coord.dart';
import '../models/difficulty.dart';
import '../models/game_state.dart';
import '../services/persistence_service.dart';

final gameControllerProvider =
    StateNotifierProvider<GameController, GameState>((ref) {
  return GameController(persistence: ref.read(persistenceServiceProvider));
});

/// Manages Bubble Breaker gameplay state, two-tap selection/popping, and undo.
class GameController extends StateNotifier<GameState> {
  GameController({
    Difficulty initialDifficulty = Difficulty.medium,
    List<List<int>>? initialGrid,
    Random? random,
    PersistenceService? persistence,
  })  : _random = random ?? Random(),
        _persistence = persistence,
        super(
          GameState(
            grid: initialGrid != null
                ? GridEngine.cloneGrid(initialGrid)
                : GridEngine.generateGrid(
                    colorCount: initialDifficulty.colorCount,
                    random: random,
                  ),
            score: 0,
            difficulty: initialDifficulty,
            highScores:
                persistence?.highScores ?? const {
              Difficulty.easy: 0,
              Difficulty.medium: 0,
              Difficulty.hard: 0,
            },
            audioEnabled: persistence?.audioEnabled ?? true,
            hapticsEnabled: persistence?.hapticsEnabled ?? true,
          ),
        );

  final Random _random;
  final PersistenceService? _persistence;

  /// Starts a fresh game, optionally switching [difficulty].
  void newGame([Difficulty? difficulty]) {
    final targetDifficulty = difficulty ?? state.difficulty;
    state = GameState(
      grid: GridEngine.generateGrid(
        colorCount: targetDifficulty.colorCount,
        random: _random,
      ),
      score: 0,
      difficulty: targetDifficulty,
      highScores: state.highScores,
      audioEnabled: state.audioEnabled,
      hapticsEnabled: state.hapticsEnabled,
    );
  }

  /// Switches difficulty and starts a new game.
  void setDifficulty(Difficulty difficulty) {
    newGame(difficulty);
  }

  /// Handles a user tap on ([row], [col]) using the two-tap interaction model.
  void tapCell(int row, int col) {
    if (state.isGameOver) return;
    if (row < 0 ||
        row >= GridEngine.rows ||
        col < 0 ||
        col >= GridEngine.cols) {
      _clearSelection();
      return;
    }

    if (state.grid[row][col] == GridEngine.emptyCell) {
      _clearSelection();
      return;
    }

    final tapped = CellCoord(row, col);
    if (state.selectedCluster.contains(tapped)) {
      _executePop();
      return;
    }

    final cluster = GridEngine.findCluster(state.grid, row, col);
    if (cluster.isEmpty) {
      _clearSelection();
    } else {
      state = state.copyWith(
        selectedCluster: cluster,
        previewPoints: GridEngine.calculateClusterScore(cluster.length),
      );
    }
  }

  /// Restores the board and score from the single-step undo snapshot.
  void undo() {
    final snapshot = state.undoSnapshot;
    if (!state.canUndo || snapshot == null) return;

    state = state.copyWith(
      grid: GridEngine.cloneGrid(snapshot.grid),
      score: snapshot.score,
      selectedCluster: const {},
      previewPoints: 0,
      clearUndoSnapshot: true,
    );
  }

  void toggleAudio() {
    state = state.copyWith(audioEnabled: !state.audioEnabled);
    _persistence?.saveAudioEnabled(state.audioEnabled);
  }

  void toggleHaptics() {
    state = state.copyWith(hapticsEnabled: !state.hapticsEnabled);
    _persistence?.saveHapticsEnabled(state.hapticsEnabled);
  }

  void _clearSelection() {
    if (state.selectedCluster.isEmpty && state.previewPoints == 0) return;
    state = state.copyWith(
      selectedCluster: const {},
      previewPoints: 0,
    );
  }

  void _executePop() {
    final cluster = state.selectedCluster;
    if (cluster.length < 2) return;

    final snapshot = UndoSnapshot(
      grid: GridEngine.cloneGrid(state.grid),
      score: state.score,
    );

    final points = GridEngine.calculateClusterScore(cluster.length);
    final nextGrid = GridEngine.popAndApplyGravity(state.grid, cluster);
    final hasMoves = GridEngine.hasValidMoves(nextGrid);

    if (!hasMoves) {
      final remaining = GridEngine.countRemainingBubbles(nextGrid);
      final bonus = GridEngine.calculateEndBonus(remaining);
      final finalScore = state.score + points + bonus;
      final updatedHighScores = Map<Difficulty, int>.from(state.highScores);
      if (finalScore > (updatedHighScores[state.difficulty] ?? 0)) {
        updatedHighScores[state.difficulty] = finalScore;
        _persistence?.saveHighScore(state.difficulty, finalScore);
      }

      state = state.copyWith(
        grid: nextGrid,
        score: finalScore,
        selectedCluster: const {},
        previewPoints: 0,
        undoSnapshot: snapshot,
        isGameOver: true,
        endBonus: bonus,
        highScores: updatedHighScores,
      );
    } else {
      state = state.copyWith(
        grid: nextGrid,
        score: state.score + points,
        selectedCluster: const {},
        previewPoints: 0,
        undoSnapshot: snapshot,
      );
    }
  }
}
