import 'package:material_ui/material_ui.dart';

import '../models/game_state.dart';

/// Audio / haptics toggles below the board.
class BottomBar extends StatelessWidget {
  const BottomBar({
    super.key,
    required this.state,
    required this.onToggleAudio,
    required this.onToggleHaptics,
  });

  final GameState state;
  final VoidCallback onToggleAudio;
  final VoidCallback onToggleHaptics;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Toggle(
            label: 'Audio',
            value: state.audioEnabled,
            onChanged: onToggleAudio,
          ),
          _Toggle(
            label: 'Haptics',
            value: state.hapticsEnabled,
            onChanged: onToggleHaptics,
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: (_) => onChanged(),
          activeThumbColor: const Color(0xFF06B6D4),
        ),
      ],
    );
  }
}
