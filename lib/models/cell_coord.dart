/// Immutable (row, col) coordinate on the 12x10 game board.
class CellCoord {
  const CellCoord(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CellCoord &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'CellCoord($row, $col)';
}
