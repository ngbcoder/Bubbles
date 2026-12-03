import 'package:bubbles/models/difficulty.dart';
import 'package:bubbles/services/persistence_service.dart';
import 'package:bubbles/state/game_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PersistenceService', () {
    test('hydrates defaults when no keys are stored', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PersistenceService(prefs);

      expect(service.audioEnabled, isTrue);
      expect(service.hapticsEnabled, isTrue);
      expect(service.highScores[Difficulty.easy], 0);
      expect(service.highScores[Difficulty.medium], 0);
      expect(service.highScores[Difficulty.hard], 0);
    });

    test('hydrates stored values', () async {
      SharedPreferences.setMockInitialValues({
        'audio_enabled': false,
        'haptics_enabled': false,
        'high_score_easy': 100,
        'high_score_medium': 250,
        'high_score_hard': 400,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = PersistenceService(prefs);

      expect(service.audioEnabled, isFalse);
      expect(service.hapticsEnabled, isFalse);
      expect(service.highScores[Difficulty.easy], 100);
      expect(service.highScores[Difficulty.medium], 250);
      expect(service.highScores[Difficulty.hard], 400);
    });

    test('saves toggles and high scores back to storage', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PersistenceService(prefs);

      await service.saveAudioEnabled(false);
      await service.saveHapticsEnabled(false);
      await service.saveHighScore(Difficulty.hard, 777);

      expect(prefs.getBool(PersistenceService.audioKey), isFalse);
      expect(prefs.getBool(PersistenceService.hapticsKey), isFalse);
      expect(prefs.getInt(Difficulty.hard.highScoreKey), 777);
    });
  });

  group('GameController persistence wiring', () {
    test('hydrates state from PersistenceService', () async {
      SharedPreferences.setMockInitialValues({
        'audio_enabled': false,
        'high_score_medium': 300,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = PersistenceService(prefs);

      final controller = GameController(persistence: service);
      expect(controller.state.audioEnabled, isFalse);
      expect(controller.state.hapticsEnabled, isTrue);
      expect(controller.state.highScores[Difficulty.medium], 300);
    });

    test('toggles are written through to PersistenceService', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PersistenceService(prefs);
      final controller = GameController(persistence: service);

      controller.toggleAudio();
      controller.toggleHaptics();
      expect(prefs.getBool(PersistenceService.audioKey), isFalse);
      expect(prefs.getBool(PersistenceService.hapticsKey), isFalse);
    });

    test('game-over high score is persisted', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PersistenceService(prefs);

      final grid = List<List<int>>.generate(
        12,
        (_) => List<int>.filled(10, -1),
      );
      grid[10][9] = 0;
      grid[11][9] = 0;

      final controller =
          GameController(initialGrid: grid, persistence: service);
      controller.tapCell(10, 9);
      controller.tapCell(10, 9);

      expect(controller.state.isGameOver, isTrue);
      expect(prefs.getInt(Difficulty.medium.highScoreKey), 502);
    });
  });

  test('provider defaults to null without an override', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(persistenceServiceProvider), isNull);
  });
}
