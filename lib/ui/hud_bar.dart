import 'package:material_ui/material_ui.dart';

import '../models/game_state.dart';

/// Score / preview / best strip above the board.
class HudBar extends StatelessWidget {
  const HudBar({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Metric(label: 'SCORE', value: '${state.score}'),
          if (state.previewPoints > 0)
            Text(
              '+${state.previewPoints}',
              style: const TextStyle(
                color: Color(0xFF4ADE80),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            const SizedBox(width: 48),
          _Metric(label: 'BEST', value: '${state.currentHighScore}'),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
