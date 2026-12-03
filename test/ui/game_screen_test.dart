import 'package:bubbles/engine/grid_engine.dart';
import 'package:bubbles/state/game_controller.dart';
import 'package:bubbles/ui/game_board.dart';
import 'package:bubbles/ui/game_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

List<List<int>> _emptyGrid() => List<List<int>>.generate(
      GridEngine.rows,
      (_) => List<int>.filled(GridEngine.cols, GridEngine.emptyCell),
    );

Widget _appWithGrid(List<List<int>> grid) {
  return ProviderScope(
    overrides: [
      gameControllerProvider
          .overrideWith((ref) => GameController(initialGrid: grid)),
    ],
    child: const MaterialApp(home: GameScreen()),
  );
}

Offset _cellCenter(Rect board, int row, int col) {
  final cellW = board.width / GridEngine.cols;
  final cellH = board.height / GridEngine.rows;
  return Offset(
    board.left + (col + 0.5) * cellW,
    board.top + (row + 0.5) * cellH,
  );
}

void main() {
  testWidgets('board renders with playfield painter', (tester) async {
    final grid = _emptyGrid();
    grid[10][9] = 0;

    await tester.pumpWidget(_appWithGrid(grid));
    await tester.pumpAndSettle();

    expect(find.byType(GameBoardWidget), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('two-tap selects cluster showing preview then pops and updates HUD',
      (tester) async {
    final grid = _emptyGrid();
    grid[10][9] = 0;
    grid[11][9] = 0;
    grid[0][0] = 1;
    grid[0][1] = 1;

    await tester.pumpWidget(_appWithGrid(grid));
    await tester.pumpAndSettle();

    final board = tester.getRect(find.byType(GameBoardWidget));

    // First tap selects the red cluster and shows the +pts preview.
    await tester.tapAt(_cellCenter(board, 10, 9));
    await tester.pumpAndSettle();
    expect(find.text('+2'), findsOneWidget);

    // Second tap pops it; preview disappears and SCORE updates.
    await tester.tapAt(_cellCenter(board, 11, 9));
    await tester.pumpAndSettle();
    expect(find.text('+2'), findsNothing);
    expect(find.text('2'), findsOneWidget); // SCORE
    expect(find.text('0'), findsOneWidget); // BEST
  });

  testWidgets('game over modal appears and Play Again restarts',
      (tester) async {
    final grid = _emptyGrid();
    grid[10][9] = 0;
    grid[11][9] = 0;

    await tester.pumpWidget(_appWithGrid(grid));
    await tester.pumpAndSettle();

    final board = tester.getRect(find.byType(GameBoardWidget));
    await tester.tapAt(_cellCenter(board, 10, 9));
    await tester.pumpAndSettle();
    await tester.tapAt(_cellCenter(board, 10, 9));
    await tester.pumpAndSettle();

    expect(find.text('Game Over'), findsOneWidget);
    expect(find.text('502'), findsWidgets); // final score + personal best

    await tester.tap(find.text('Play Again'));
    await tester.pumpAndSettle();

    expect(find.text('Game Over'), findsNothing);
    expect(find.text('SCORE'), findsOneWidget);
  });

  testWidgets('undo is disabled before any pop and enabled after',
      (tester) async {
    final grid = _emptyGrid();
    grid[10][9] = 0;
    grid[11][9] = 0;
    grid[0][0] = 1;
    grid[0][1] = 1;

    await tester.pumpWidget(_appWithGrid(grid));
    await tester.pumpAndSettle();

    final undo = find.widgetWithIcon(IconButton, Icons.undo);
    expect(tester.widget<IconButton>(undo).onPressed, isNull);

    final board = tester.getRect(find.byType(GameBoardWidget));
    await tester.tapAt(_cellCenter(board, 10, 9));
    await tester.pumpAndSettle();
    await tester.tapAt(_cellCenter(board, 11, 9));
    await tester.pumpAndSettle();

    expect(tester.widget<IconButton>(undo).onPressed, isNotNull);
  });
}
