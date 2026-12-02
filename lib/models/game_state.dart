import 'cell_coord.dart';
import 'difficulty.dart';

/// Single-step undo snapshot storing the grid and score prior to the last pop.
class UndoSnapshot {
  const UndoSnapshot({
    required this.grid,
    required this.score,
  });

  final List<List<int>> grid;
  final int score;
}

/// Immutable state for a Bubble Breaker game session.
class GameState {
  const GameState({
    required this.grid,
    required this.score,
    required this.difficulty,
    this.selectedCluster = const {},
    this.previewPoints = 0,
    this.undoSnapshot,
    this.isGameOver = false,
    this.endBonus = 0,
    this.highScores = const {
      Difficulty.easy: 0,
      Difficulty.medium: 0,
      Difficulty.hard: 0,
    },
    this.audioEnabled = true,
    this.hapticsEnabled = true,
  });

  final List<List<int>> grid;
  final int score;
  final Difficulty difficulty;
  final Set<CellCoord> selectedCluster;
  final int previewPoints;
  final UndoSnapshot? undoSnapshot;
  final bool isGameOver;
  final int endBonus;
  final Map<Difficulty, int> highScores;
  final bool audioEnabled;
  final bool hapticsEnabled;

  int get currentHighScore => highScores[difficulty] ?? 0;

  bool get canUndo => undoSnapshot != null && !isGameOver;

  GameState copyWith({
    List<List<int>>? grid,
    int? score,
    Difficulty? difficulty,
    Set<CellCoord>? selectedCluster,
    int? previewPoints,
    UndoSnapshot? undoSnapshot,
    bool clearUndoSnapshot = false,
    bool? isGameOver,
    int? endBonus,
    Map<Difficulty, int>? highScores,
    bool? audioEnabled,
    bool? hapticsEnabled,
  }) {
    return GameState(
      grid: grid ?? this.grid,
      score: score ?? this.score,
      difficulty: difficulty ?? this.difficulty,
      selectedCluster: selectedCluster ?? this.selectedCluster,
      previewPoints: previewPoints ?? this.previewPoints,
      undoSnapshot:
          clearUndoSnapshot ? null : (undoSnapshot ?? this.undoSnapshot),
      isGameOver: isGameOver ?? this.isGameOver,
      endBonus: endBonus ?? this.endBonus,
      highScores: highScores ?? this.highScores,
      audioEnabled: audioEnabled ?? this.audioEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
