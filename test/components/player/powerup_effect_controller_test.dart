import 'package:chicken_invaders/components/player/powerup_effect_controller.dart';
import 'package:chicken_invaders/components/powerups/powerup_types.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/game/game_config.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PowerupEffectController', () {
    testWithGame<ChickenInvadersGame>(
      'applies rapid fire then reverts when duration ends',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final baseCooldown = game.player.fireCooldownSeconds;
        final controller = PowerupEffectController(
          player: game.player,
          kind: PowerupKind.rapidFire,
          duration: 0.2,
        );
        game.player.add(controller);
        await game.ready();
        game.update(0.001);
        game.player.tryFire();
        final firstShotCooldown = game.player.fireCooldownSeconds *
            GameConfig.rapidFireMultiplier;
        expect(firstShotCooldown, lessThan(baseCooldown));
        game.update(0.5);
        await game.ready();
        expect(controller.parent, isNull);
        game.player.tryFire();
        expect(game.player.fireCooldownSeconds, baseCooldown);
      },
    );

    testWithGame<ChickenInvadersGame>(
      'multi-shot increases bullet count for the duration',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final controller = PowerupEffectController(
          player: game.player,
          kind: PowerupKind.multiShot,
          duration: 5,
        );
        game.player.add(controller);
        await game.ready();
        game.player.tryFire();
        await game.ready();
        game.update(1 / 240);
        await game.ready();
        final bullets = game.world.children
            .whereType<dynamic>()
            .where((c) => c.runtimeType.toString() == 'PlayerBullet')
            .length;
        expect(bullets, greaterThanOrEqualTo(GameConfig.multiShotCount));
      },
    );

    testWithGame<ChickenInvadersGame>(
      'second timed powerup cancels the first one',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        game.applyPowerup(PowerupKind.rapidFire);
        await game.ready();
        var controllers = game.player.children
            .whereType<PowerupEffectController>()
            .toList();
        expect(controllers.length, 1);
        expect(controllers.single.kind, PowerupKind.rapidFire);

        game.applyPowerup(PowerupKind.multiShot);
        await game.ready();
        controllers = game.player.children
            .whereType<PowerupEffectController>()
            .toList();
        expect(controllers.length, 1);
        expect(controllers.single.kind, PowerupKind.multiShot);
      },
    );
  });
}
