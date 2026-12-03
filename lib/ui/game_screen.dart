import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/difficulty.dart';
import '../models/game_state.dart';
import '../state/game_controller.dart';
import 'bottom_bar.dart';
import 'game_board.dart';
import 'game_over_modal.dart';
import 'hud_bar.dart';

/// Single-screen portrait layout: app bar, HUD, playfield, toggles.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    ref.listen(gameControllerProvider, (previous, next) {
      if (next.isGameOver && !(previous?.isGameOver ?? false)) {
        _showGameOver(next, controller);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bubble Breaker',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Undo',
            icon: const Icon(Icons.undo),
            onPressed: state.canUndo ? controller.undo : null,
          ),
          PopupMenuButton<Difficulty>(
            tooltip: 'Difficulty',
            onSelected: controller.setDifficulty,
            itemBuilder: (_) => [
              for (final difficulty in Difficulty.values)
                PopupMenuItem(
                  value: difficulty,
                  child: Text(difficulty.label),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.difficulty.label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, size: 20),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'New game',
            icon: const Icon(Icons.refresh),
            onPressed: controller.newGame,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            HudBar(state: state),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const GameBoardWidget(),
                ),
              ),
            ),
            BottomBar(
              state: state,
              onToggleAudio: controller.toggleAudio,
              onToggleHaptics: controller.toggleHaptics,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _showGameOver(GameState state, GameController controller) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => GameOverModal(
        state: state,
        onPlayAgain: () {
          Navigator.of(dialogContext).pop();
          controller.newGame();
        },
      ),
    );
  }
}
