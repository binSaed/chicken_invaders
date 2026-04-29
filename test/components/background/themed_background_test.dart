import 'package:chicken_invaders/components/background/themed_background.dart';
import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/models/level.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ThemedBackground', () {
    testWithGame<ChickenInvadersGame>(
      'changes theme when applyTheme is called',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        final bg = ThemedBackground();
        game.world.add(bg);
        await game.ready();
        expect(bg.theme, LevelTheme.pasture);
        bg.applyTheme(LevelTheme.space);
        expect(bg.theme, LevelTheme.space);
      },
    );
  });
}
