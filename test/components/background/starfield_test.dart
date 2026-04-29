import 'dart:math' as math;

import 'package:chicken_invaders/components/background/starfield.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Starfield', () {
    testWithGame<ChickenInvadersGame>(
      'spawns the expected number of stars and updates positions',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final starfield = Starfield(random: math.Random(0));
        game.world.add(starfield);
        await game.ready();
        expect(starfield.children.length, 60);
        final firstStar = starfield.children.first;
        final ySnapshot = firstStar.toString();
        game.update(0.5);
        final ySnapshotAfter = firstStar.toString();
        expect(ySnapshotAfter, isNot(equals(ySnapshot)));
      },
    );
  });
}
