import 'package:chicken_invaders/game/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameState', () {
    test('addScore increments score and notifies listeners', () {
      final state = GameState();
      var notifications = 0;
      state.addListener(() => notifications++);
      state.addScore(150);
      expect(state.score, 150);
      expect(notifications, 1);
      state.addScore(50);
      expect(state.score, 200);
      expect(notifications, 2);
    });

    test('loseLife decrements and triggers gameOver at 0', () {
      final state = GameState(startingLives: 2);
      var notifications = 0;
      state.addListener(() => notifications++);
      expect(state.loseLife(), false);
      expect(state.lives, 1);
      expect(state.status, isNot(GameStatus.gameOver));
      expect(state.loseLife(), true);
      expect(state.lives, 0);
      expect(state.status, GameStatus.gameOver);
      expect(state.diedThisLevel, true);
      expect(notifications, 2);
    });

    test('earnCoin increases coins and run accumulator', () {
      final state = GameState();
      state.earnCoin(10);
      state.earnCoin(5);
      expect(state.coins, 15);
      expect(state.coinsEarnedThisRun, 15);
    });

    test('reset returns state to defaults', () {
      final state = GameState();
      state.addScore(500);
      state.loseLife();
      state.earnCoin(20);
      state.reset();
      expect(state.score, 0);
      expect(state.lives, 3);
      expect(state.coins, 20);
      expect(state.coinsEarnedThisRun, 0);
      expect(state.status, GameStatus.menu);
    });

    test('startLevel sets level fields and clears per-run counters', () {
      final state = GameState();
      state.earnCoin(50);
      state.startLevel(levelId: 2, startingLives: 4);
      expect(state.currentLevel, 2);
      expect(state.currentWave, 1);
      expect(state.lives, 4);
      expect(state.startingLives, 4);
      expect(state.coinsEarnedThisRun, 0);
      expect(state.coins, 50);
      expect(state.status, GameStatus.playing);
    });
  });
}
