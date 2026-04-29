import 'package:chicken_invaders/components/player/player_bullet.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/game/game_config.dart';
import 'package:chicken_invaders/utils/constants.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlayerBullet', () {
    testWithGame<ChickenInvadersGame>(
      'travels upward at the configured speed',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final bullet = PlayerBullet(position: Vector2(180, 400));
        game.world.add(bullet);
        await game.ready();
        final start = bullet.position.y;
        game.update(0.5);
        expect(bullet.position.y, lessThan(start));
        final delta = (start - bullet.position.y).abs();
        expect(delta, closeTo(GameConfig.bulletSpeed * 0.5, 1.0));
      },
    );

    testWithGame<ChickenInvadersGame>(
      'removes itself when above the world',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final bullet = PlayerBullet(position: Vector2(180, -200));
        game.world.add(bullet);
        await game.ready();
        game.update(0.05);
        await game.ready();
        expect(bullet.parent, isNull);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'removes itself when below the world',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final bullet = PlayerBullet(
          position: Vector2(180, GameConstants.worldHeight + 100),
        );
        game.world.add(bullet);
        await game.ready();
        game.update(0.05);
        await game.ready();
        expect(bullet.parent, isNull);
      },
    );
  });
}
