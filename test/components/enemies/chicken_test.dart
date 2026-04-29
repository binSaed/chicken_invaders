import 'dart:math' as math;

import 'package:chicken_invaders/components/enemies/chicken.dart';
import 'package:chicken_invaders/components/enemies/chicken_egg.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Chicken', () {
    testWithGame<ChickenInvadersGame>(
      'takeDamage decrements HP and removes when zero',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final chicken = game.spawnChicken(
          position: Vector2(180, 60),
          hp: 2,
        );
        await game.ready();
        chicken.takeDamage(1);
        expect(chicken.dead, false);
        expect(chicken.hp, 1);
        chicken.takeDamage(1);
        expect(chicken.dead, true);
        await game.ready();
        expect(chicken.parent, isNull);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'death awards score via game state',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final initialScore = game.state.score;
        final initialCoins = game.state.coins;
        final chicken = game.spawnChicken(
          position: Vector2(180, 60),
          hp: 1,
          scoreValue: 100,
          coinValue: 1,
        );
        await game.ready();
        chicken.takeDamage(1);
        expect(game.state.score, initialScore + 100);
        expect(game.state.coins, initialCoins + 1);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'egg drop is deterministic with seeded random',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final chicken = Chicken(
          position: Vector2(180, 60),
          hp: 1,
          eggDropChance: 0.5,
          random: math.Random(7),
        );
        game.world.add(chicken);
        await game.ready();
        var drops = 0;
        chicken.onEggDropped = (_) => drops++;
        for (var i = 0; i < 50; i++) {
          chicken.rollEggDrop();
        }
        await game.ready();
        expect(drops, 22);
        final droppedEggs = game.world.children.whereType<ChickenEgg>().length;
        expect(droppedEggs, drops);
      },
    );
  });
}
