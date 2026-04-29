import 'dart:math' as math;

import 'package:chicken_invaders/components/enemies/boss_armored_hen.dart';
import 'package:chicken_invaders/components/enemies/boss_giant_chicken.dart';
import 'package:chicken_invaders/components/enemies/boss_mothership.dart';
import 'package:chicken_invaders/components/enemies/chicken_egg.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BossChicken', () {
    testWithGame<ChickenInvadersGame>(
      'takes damage and removes itself when HP runs out',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        var defeated = false;
        final boss = BossGiantChicken(
          position: Vector2(180, 120),
          maxHp: 4,
          random: math.Random(0),
          onDefeated: (_) => defeated = true,
        );
        game.world.add(boss);
        await game.ready();
        boss.takeDamage(2);
        expect(boss.hpRatio, closeTo(0.5, 0.001));
        boss.takeDamage(2);
        expect(boss.dead, true);
        expect(defeated, true);
        await game.ready();
        expect(boss.parent, isNull);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'fires eggs across attack patterns',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final boss = BossGiantChicken(
          position: Vector2(180, 120),
          maxHp: 100,
          random: math.Random(0),
        );
        game.world.add(boss);
        await game.ready();
        for (var i = 0; i < 600; i++) {
          game.update(0.05);
          if (game.world.children.whereType<ChickenEgg>().isNotEmpty) break;
        }
        await game.ready();
        expect(
          game.world.children.whereType<ChickenEgg>().isNotEmpty,
          true,
          reason: 'Boss should fire eggs over time',
        );
      },
    );
  });

  group('Boss subclasses', () {
    testWithGame<ChickenInvadersGame>(
      'each boss reports its own kind',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final giant = BossGiantChicken(position: Vector2(180, 120), maxHp: 60);
        final hen = BossArmoredHen(position: Vector2(180, 120), maxHp: 90);
        final ms = BossMothership(position: Vector2(180, 120), maxHp: 120);
        game.world.addAll([giant, hen, ms]);
        await game.ready();
        expect(giant.bossKind.name, 'giantChicken');
        expect(hen.bossKind.name, 'armoredHen');
        expect(ms.bossKind.name, 'mothership');
        expect(giant.patternCount, 2);
        expect(hen.patternCount, 3);
        expect(ms.patternCount, 3);
      },
    );
  });
}
