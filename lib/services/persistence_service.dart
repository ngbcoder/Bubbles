import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/difficulty.dart';

/// Riverpod provider for the persistence layer. Overridden in `main()` with a
/// fully-loaded instance; defaults to `null` so widgets/tests that do not care
/// about persistence still build cleanly.
final persistenceServiceProvider = Provider<PersistenceService?>((ref) => null);

/// Local storage for high scores and user toggles.
class PersistenceService {
  PersistenceService(this._prefs)
      : audioEnabled = _prefs.getBool(audioKey) ?? true,
        hapticsEnabled = _prefs.getBool(hapticsKey) ?? true,
        highScores = {
          for (final difficulty in Difficulty.values)
            difficulty: _prefs.getInt(difficulty.highScoreKey) ?? 0,
        };

  static const String audioKey = 'audio_enabled';
  static const String hapticsKey = 'haptics_enabled';

  final SharedPreferences _prefs;

  /// Hydrated-once values, read synchronously by `GameController` at startup.
  final bool audioEnabled;
  final bool hapticsEnabled;
  final Map<Difficulty, int> highScores;

  Future<void> saveAudioEnabled(bool value) => _prefs.setBool(audioKey, value);

  Future<void> saveHapticsEnabled(bool value) =>
      _prefs.setBool(hapticsKey, value);

  Future<void> saveHighScore(Difficulty difficulty, int score) =>
      _prefs.setInt(difficulty.highScoreKey, score);
}
