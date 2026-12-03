import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/grid_engine.dart';
import '../models/bubble_palette.dart';
import '../models/cell_coord.dart';
import '../models/game_state.dart';
import '../state/game_controller.dart';

/// The 10:12 playfield: renders bubbles, selection, and pop/gravity animation,
/// and maps taps back to grid cells.
class GameBoardWidget extends ConsumerStatefulWidget {
  const GameBoardWidget({super.key});

  @override
  ConsumerState<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends ConsumerState<GameBoardWidget>
    with TickerProviderStateMixin {
  late final AnimationController _popController;
  late final AnimationController _pulseController;
  List<BubbleAnim>? _transitions;

  static const Duration _popDuration = Duration(milliseconds: 320);
  static const Duration _pulseDuration = Duration(milliseconds: 600);

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(vsync: this, duration: _popDuration);
    _pulseController =
        AnimationController(vsync: this, duration: _pulseDuration);
  }

  @override
  void dispose() {
    _popController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _handleStateChange(GameState? previous, GameState next) {
    if (previous == null) return;
    final oldCount = _countBubbles(previous.grid);
    final newCount = _countBubbles(next.grid);

    // Only a pop strictly shrinks the board; resets/undo grow it back and snap.
    if (newCount < oldCount) {
      _transitions = _buildTransitions(previous.grid, next.grid);
      _popController.forward(from: 0);
    } else {
      _transitions = null;
      _popController.stop();
      _popController.value = 0;
    }

    final selectionChanged = previous.selectedCluster != next.selectedCluster;
    if (next.selectedCluster.isNotEmpty && selectionChanged) {
      _pulseController.forward(from: 0);
    } else if (next.selectedCluster.isEmpty) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  void _handleTap(Offset position, Size boardSize) {
    final cellW = boardSize.width / GridEngine.cols;
    final cellH = boardSize.height / GridEngine.rows;
    final col = (position.dx / cellW).floor();
    final row = (position.dy / cellH).floor();
    if (row < 0 ||
        row >= GridEngine.rows ||
        col < 0 ||
        col >= GridEngine.cols) {
      return;
    }
    ref.read(gameControllerProvider.notifier).tapCell(row, col);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider);
    ref.listen(gameControllerProvider, _handleStateChange);

    return AspectRatio(
      aspectRatio: GridEngine.cols / GridEngine.rows,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boardSize = constraints.biggest;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) =>
                _handleTap(details.localPosition, boardSize),
            child: AnimatedBuilder(
              animation: Listenable.merge([_popController, _pulseController]),
              builder: (context, _) {
                return CustomPaint(
                  size: boardSize,
                  painter: GameBoardPainter(
                    grid: state.grid,
                    selected: state.selectedCluster,
                    transitions: _transitions,
                    progress: _popController.value,
                    pulse: _pulseController.value,
                    boardSize: boardSize,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

int _countBubbles(List<List<int>> grid) {
  var count = 0;
  for (final row in grid) {
    for (final cell in row) {
      if (cell != GridEngine.emptyCell) count++;
    }
  }
  return count;
}

/// A single bubble's animation between the pre-pop and post-gravity board.
class BubbleAnim {
  const BubbleAnim({
    required this.color,
    required this.fromRow,
    required this.fromCol,
    required this.toRow,
    required this.toCol,
    required this.popped,
  });

  final int color;
  final int fromRow;
  final int fromCol;
  final int toRow;
  final int toCol;
  final bool popped;
}

class _Cell {
  const _Cell(this.color, this.row, this.col);
  final int color;
  final int row;
  final int col;
}

/// Builds source→destination mappings for every surviving bubble plus the set
/// of popped bubbles, by matching the two grids column-major (gravity preserves
/// bubble order within a column, and column shift preserves column order).
List<BubbleAnim> _buildTransitions(
  List<List<int>> oldGrid,
  List<List<int>> newGrid,
) {
  final oldCells = _columnMajor(oldGrid);
  final newCells = _columnMajor(newGrid);
  final used = List<bool>.filled(oldCells.length, false);
  final anims = <BubbleAnim>[];

  var cursor = 0;
  for (final target in newCells) {
    while (cursor < oldCells.length &&
        (used[cursor] || oldCells[cursor].color != target.color)) {
      cursor++;
    }
    if (cursor >= oldCells.length) break;
    used[cursor] = true;
    anims.add(BubbleAnim(
      color: target.color,
      fromRow: oldCells[cursor].row,
      fromCol: oldCells[cursor].col,
      toRow: target.row,
      toCol: target.col,
      popped: false,
    ));
    cursor++;
  }

  for (var i = 0; i < oldCells.length; i++) {
    if (!used[i]) {
      anims.add(BubbleAnim(
        color: oldCells[i].color,
        fromRow: oldCells[i].row,
        fromCol: oldCells[i].col,
        toRow: oldCells[i].row,
        toCol: oldCells[i].col,
        popped: true,
      ));
    }
  }
  return anims;
}

List<_Cell> _columnMajor(List<List<int>> grid) {
  final cells = <_Cell>[];
  for (var c = 0; c < GridEngine.cols; c++) {
    for (var r = 0; r < GridEngine.rows; r++) {
      final value = grid[r][c];
      if (value != GridEngine.emptyCell) {
        cells.add(_Cell(value, r, c));
      }
    }
  }
  return cells;
}

class GameBoardPainter extends CustomPainter {
  GameBoardPainter({
    required this.grid,
    required this.selected,
    required this.transitions,
    required this.progress,
    required this.pulse,
    required this.boardSize,
  });

  final List<List<int>> grid;
  final Set<CellCoord> selected;
  final List<BubbleAnim>? transitions;
  final double progress;
  final double pulse;
  final Size boardSize;

  double get _cellW => boardSize.width / GridEngine.cols;
  double get _cellH => boardSize.height / GridEngine.rows;
  double get _radius => math.min(_cellW, _cellH) / 2 * 0.88;

  Offset _center(int row, int col) =>
      Offset(col * _cellW + _cellW / 2, row * _cellH + _cellH / 2);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & boardSize;
    final rrect = RRect.fromRectAndRadius(bounds, const Radius.circular(16));

    canvas.drawRRect(
      rrect,
      Paint()..color = BubblePalette.playfieldBackground,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = BubblePalette.playfieldBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final animating = transitions != null && progress < 1;
    if (animating) {
      final eased = Curves.easeOutCubic.transform(progress);
      for (final anim in transitions!) {
        final from = _center(anim.fromRow, anim.fromCol);
        final to = _center(anim.toRow, anim.toCol);
        final center = Offset.lerp(from, to, eased)!;
        final scale = anim.popped
            ? math.max(0.0, 1 - progress * 1.4)
            : 1.0;
        if (scale <= 0.01) continue;
        _drawBubble(canvas, center, _radius * scale, anim.color);
      }
    } else {
      for (var r = 0; r < GridEngine.rows; r++) {
        for (var c = 0; c < GridEngine.cols; c++) {
          final value = grid[r][c];
          if (value == GridEngine.emptyCell) continue;
          _drawBubble(canvas, _center(r, c), _radius, value);
        }
      }
    }

    if (selected.isNotEmpty) {
      final scale = 1 + 0.05 * math.sin(math.pi * pulse);
      for (final cell in selected) {
        _drawSelection(canvas, _center(cell.row, cell.col), _radius * scale);
      }
    }
  }

  void _drawBubble(Canvas canvas, Offset center, double radius, int color) {
    final spec = BubblePalette.specFor(color);
    final dark = Color.lerp(spec.base, const Color(0xFF000000), 0.35)!;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 0.95,
          colors: [spec.highlight, spec.base, dark],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.34, center.dy - radius * 0.4),
        width: radius * 0.4,
        height: radius * 0.22,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, radius * 0.04),
    );
  }

  void _drawSelection(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius * 1.06,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.3,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = BubblePalette.selectionBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant GameBoardPainter oldDelegate) => true;
}
