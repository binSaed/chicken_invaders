import 'package:chicken_invaders/components/enemies/chicken_egg.dart';
import 'package:chicken_invaders/components/player/player_bullet.dart';
import 'package:chicken_invaders/components/player/player_ship.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/game/game_state.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Collisions', () {
    testWithGame<ChickenInvadersGame>(
      'bullet damages chicken on overlap',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final chicken = game.spawnChicken(
          position: Vector2(180, 80),
          hp: 1,
        );
        await game.ready();
        final bullet = PlayerBullet(position: Vector2(180, 80));
        game.world.add(bullet);
        await game.ready();
        for (var i = 0; i < 10; i++) {
          game.update(1 / 60);
        }
        await game.ready();
        expect(chicken.dead, true);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'egg colliding with player drains a life',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        game.state.startLevel(levelId: 1, startingLives: 3);
        final initialLives = game.state.lives;
        game.player.position = Vector2(180, 320);
        game.update(0);
        final egg = ChickenEgg(position: Vector2(180, 318));
        game.world.add(egg);
        await game.ready();
        for (var i = 0; i < 5; i++) {
          game.update(1 / 60);
        }
        expect(game.state.lives, initialLives - 1);
        expect(game.state.status, isNot(GameStatus.gameOver));
      },
    );

    testWithGame<ChickenInvadersGame>(
      'invulnerable player ignores subsequent egg hits',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        game.state.startLevel(levelId: 1, startingLives: 3);
        game.player.position = Vector2(180, 320);
        game.update(0);
        final firstEgg = ChickenEgg(position: Vector2(180, 318));
        game.world.add(firstEgg);
        await game.ready();
        for (var i = 0; i < 5; i++) {
          game.update(1 / 60);
        }
        expect(game.player.isInvulnerable, true);
        final livesAfterFirstHit = game.state.lives;
        final secondEgg = ChickenEgg(position: Vector2(180, 320));
        game.world.add(secondEgg);
        await game.ready();
        for (var i = 0; i < 5; i++) {
          game.update(1 / 60);
        }
        expect(game.state.lives, livesAfterFirstHit);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'PlayerShip is a singleton in the world',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final ships = game.world.children.whereType<PlayerShip>().toList();
        expect(ships.length, 1);
      },
    );
  });
}
