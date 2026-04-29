import 'dart:math' as math;

import 'package:chicken_invaders/components/enemies/chicken.dart';
import 'package:chicken_invaders/components/enemies/formation.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/utils/constants.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChickenFormation', () {
    testWithGame<ChickenInvadersGame>(
      'steps down when reaching the right edge',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final formation = ChickenFormation(speed: 1000);
        game.world.add(formation);
        await game.ready();
        final chicken = Chicken(
          position: Vector2(GameConstants.worldWidth - 24, 60),
          eggDropChance: 0,
          random: math.Random(0),
        );
        formation.addChicken(chicken);
        await game.ready();
        final initialY = chicken.position.y;
        game.update(0.5);
        expect(formation.direction, -1);
        expect(chicken.position.y, greaterThan(initialY));
      },
    );

    testWithGame<ChickenInvadersGame>(
      'all chickens move synchronously while sweeping',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final formation = ChickenFormation(speed: 100);
        game.world.add(formation);
        await game.ready();
        final c1 = Chicken(
          position: Vector2(80, 80),
          eggDropChance: 0,
          random: math.Random(0),
        );
        final c2 = Chicken(
          position: Vector2(160, 80),
          eggDropChance: 0,
          random: math.Random(0),
        );
        formation.addChicken(c1);
        formation.addChicken(c2);
        await game.ready();
        game.update(0.1);
        final delta1 = c1.position.x - 80;
        final delta2 = c2.position.x - 160;
        expect(delta1, closeTo(delta2, 0.001));
      },
    );
  });
}
