import 'dart:math' as math;

import 'package:chicken_invaders/components/enemies/chicken.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/game/game_config.dart';
import 'package:chicken_invaders/systems/wave_manager.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WaveManager', () {
    testWithGame<ChickenInvadersGame>(
      'startNextWave spawns a formation full of chickens',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final manager = WaveManager(
          game: game,
          totalWaves: 5,
          baseSpeed: GameConfig.chickenBaseSpeed,
          baseDropChance: 0,
          baseHp: 1,
          random: math.Random(0),
        );
        game.add(manager);
        await game.ready();
        await manager.startNextWave();
        await game.ready();
        expect(manager.currentWave, 1);
        final formation = manager.activeFormation;
        expect(formation, isNotNull);
        expect(formation!.children.whereType<Chicken>().isNotEmpty, true);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'wave clears trigger intermission and next wave',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final manager = WaveManager(
          game: game,
          totalWaves: 5,
          baseSpeed: GameConfig.chickenBaseSpeed,
          baseDropChance: 0,
          baseHp: 1,
          bannerDuration: 0.05,
          random: math.Random(1),
        );
        game.add(manager);
        await game.ready();
        await manager.startNextWave();
        await game.ready();
        for (final c
            in manager.activeFormation!.children.whereType<Chicken>().toList()) {
          c.takeDamage(1);
        }
        await game.ready();
        game.update(0.016);
        expect(manager.inIntermission, true);
        game.update(0.1);
        await game.ready();
        expect(manager.currentWave, 2);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'final wave clear fires onAllWavesCleared',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        var cleared = false;
        final manager = WaveManager(
          game: game,
          totalWaves: 1,
          baseSpeed: GameConfig.chickenBaseSpeed,
          baseDropChance: 0,
          baseHp: 1,
          bannerDuration: 0.05,
          onAllWavesCleared: () => cleared = true,
          random: math.Random(1),
        );
        game.add(manager);
        await game.ready();
        await manager.startNextWave();
        await game.ready();
        for (final c
            in manager.activeFormation!.children.whereType<Chicken>().toList()) {
          c.takeDamage(1);
        }
        await game.ready();
        game.update(0.016);
        expect(cleared, true);
        expect(manager.isCompleted, true);
      },
    );

    test('escalation curve increases speed and drop chance per wave', () {
      final manager = WaveManager(
        game: ChickenInvadersGame(),
        totalWaves: 5,
        baseSpeed: 50,
        baseDropChance: 0.001,
        baseHp: 1,
      );
      final w1 = manager.specForWave(1);
      final w2 = manager.specForWave(2);
      final w5 = manager.specForWave(5);
      expect(w2.chickenSpeed, greaterThan(w1.chickenSpeed));
      expect(w5.chickenSpeed, greaterThan(w2.chickenSpeed));
      expect(w5.eggDropChance, greaterThan(w1.eggDropChance));
      expect(w5.chickenHp, greaterThan(w1.chickenHp));
      expect(w5.isFinalWave, true);
      expect(w1.isFinalWave, false);
    });
  });
}
