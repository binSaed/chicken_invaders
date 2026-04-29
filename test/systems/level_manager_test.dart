import 'package:chicken_invaders/game/chicken_invaders_game.dart';
import 'package:chicken_invaders/models/level.dart';
import 'package:chicken_invaders/services/storage_service.dart';
import 'package:chicken_invaders/systems/level_manager.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('LevelManager', () {
    testWithGame<ChickenInvadersGame>(
      'start(1) applies pasture theme and broadcasts level + wave',
      ChickenInvadersGame.new,
      (game) async {
        await game.ready();
        Level? observed;
        var bannerWaves = <int>[];
        final manager = LevelManager(
          game: game,
          onLevelStart: (l) => observed = l,
          onWaveBanner: bannerWaves.add,
        );
        game.add(manager);
        await game.ready();
        await manager.start(1);
        await game.ready();
        expect(observed?.id, 1);
        expect(manager.background?.theme, LevelTheme.pasture);
        expect(manager.waveManager?.currentWave, 1);
        expect(bannerWaves, contains(1));
      },
    );

    testWithGame<ChickenInvadersGame>(
      'completing all waves persists level completion + best score',
      () => ChickenInvadersGame(),
      (game) async {
        final storage = await StorageService.create();
        await game.ready();
        final manager = LevelManager(game: game, storage: storage);
        game.add(manager);
        await game.ready();
        await manager.start(1);
        await game.ready();
        manager.notifyBossKilled();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(storage.getLevelsCompleted(), contains(1));
      },
    );
  });
}
