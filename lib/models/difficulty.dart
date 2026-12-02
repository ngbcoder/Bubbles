/// Difficulty levels controlling the number of distinct bubble colors.
enum Difficulty {
  easy(colorCount: 4, label: 'Easy', highScoreKey: 'high_score_easy'),
  medium(colorCount: 5, label: 'Medium', highScoreKey: 'high_score_medium'),
  hard(colorCount: 6, label: 'Hard', highScoreKey: 'high_score_hard');

  const Difficulty({
    required this.colorCount,
    required this.label,
    required this.highScoreKey,
  });

  final int colorCount;
  final String label;
  final String highScoreKey;
}
