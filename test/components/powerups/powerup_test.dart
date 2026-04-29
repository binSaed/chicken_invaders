import 'package:chicken_invaders/components/powerups/powerup.dart';
import 'package:chicken_invaders/components/powerups/powerup_types.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/utils/constants.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Powerup', () {
    testWithGame<ChickenInvadersGame>(
      'falls at fixed speed and despawns off-screen',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final powerup = Powerup(
          position: Vector2(180, GameConstants.worldHeight - 5),
          spec: PowerupSpec.rapidFire,
        );
        game.world.add(powerup);
        await game.ready();
        for (var i = 0; i < 10; i++) {
          game.update(0.1);
        }
        expect(powerup.parent, isNull);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'collision with player picks up the powerup',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        game.player.position = Vector2(180, 320);
        game.update(0);
        var picked = false;
        final powerup = Powerup(
          position: Vector2(180, 320),
          spec: PowerupSpec.rapidFire,
          onPickup: (_) => picked = true,
        );
        game.world.add(powerup);
        await game.ready();
        for (var i = 0; i < 5; i++) {
          game.update(1 / 60);
        }
        expect(picked, true);
      },
    );
  });
}
