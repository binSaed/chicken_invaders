import 'package:chicken_invaders/components/player/player_bullet.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/game/game_config.dart';
import 'package:chicken_invaders/utils/constants.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

ChickenInvadersGame _buildGame() => ChickenInvadersGame();

void main() {
  group('PlayerShip', () {
    testWithGame<ChickenInvadersGame>(
      'moves right when right arrow is held',
      _buildGame,
      (game) async {
        await game.ready();
        final start = game.player.position.clone();
        game.player.onKeyEvent(
          const KeyDownEvent(
            physicalKey: PhysicalKeyboardKey.arrowRight,
            logicalKey: LogicalKeyboardKey.arrowRight,
            timeStamp: Duration.zero,
          ),
          {LogicalKeyboardKey.arrowRight},
        );
        game.update(0.5);
        expect(game.player.position.x, greaterThan(start.x));
      },
    );

    testWithGame<ChickenInvadersGame>(
      'is clamped within world bounds',
      _buildGame,
      (game) async {
        await game.ready();
        game.player.position.setValues(-50, -50);
        game.update(0.016);
        expect(
          game.player.position.x,
          greaterThanOrEqualTo(GameConfig.playerWidth / 2),
        );
        expect(
          game.player.position.y,
          greaterThanOrEqualTo(GameConfig.playerHeight / 2),
        );

        game.player.position.setValues(
          GameConstants.worldWidth + 100,
          GameConstants.worldHeight + 100,
        );
        game.update(0.016);
        expect(
          game.player.position.x,
          lessThanOrEqualTo(
            GameConstants.worldWidth - GameConfig.playerWidth / 2,
          ),
        );
        expect(
          game.player.position.y,
          lessThanOrEqualTo(
            GameConstants.worldHeight - GameConfig.playerHeight / 2,
          ),
        );
      },
    );

    testWithGame<ChickenInvadersGame>(
      'firing spawns a PlayerBullet',
      _buildGame,
      (game) async {
        await game.ready();
        game.player.tryFire();
        await game.ready();
        game.update(0.016);
        final bullets = game.world.children.whereType<PlayerBullet>();
        expect(bullets, isNotEmpty);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'cooldown prevents back-to-back fires',
      _buildGame,
      (game) async {
        await game.ready();
        game.player.tryFire();
        game.player.tryFire();
        await game.ready();
        game.update(0.001);
        final bullets =
            game.world.children.whereType<PlayerBullet>().toList();
        expect(bullets.length, 1);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'multi-shot spawns the configured number of streams',
      _buildGame,
      (game) async {
        await game.ready();
        game.player.applyMultiShot(3);
        game.player.tryFire();
        await game.ready();
        game.update(0.001);
        final bullets =
            game.world.children.whereType<PlayerBullet>().toList();
        expect(bullets.length, 3);
      },
    );
  });
}
