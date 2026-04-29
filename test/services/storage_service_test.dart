import 'package:chicken_invaders/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('StorageService', () {
    test('levels_completed round-trips', () async {
      final s = await StorageService.create();
      expect(s.getLevelsCompleted(), isEmpty);
      await s.markLevelComplete(1);
      await s.markLevelComplete(2);
      expect(s.getLevelsCompleted(), {1, 2});
    });

    test('endless high scores sort and truncate to 10', () async {
      final s = await StorageService.create();
      for (var i = 0; i < 15; i++) {
        await s.insertEndlessHighScore({
          'name': 'P$i',
          'score': i * 100,
          'wave': i + 1,
          'dateIso': DateTime(2026, 1, 1).toIso8601String(),
        });
      }
      final stored = s.getEndlessHighScores();
      expect(stored.length, 10);
      expect(stored.first['score'], 1400);
      expect(stored.last['score'], 500);
    });

    test('best level score only updates if higher', () async {
      final s = await StorageService.create();
      await s.setLevelBestScore(1, 1000);
      await s.setLevelBestScore(1, 500);
      await s.setLevelBestScore(1, 1500);
      expect(s.getLevelBestScores()[1], 1500);
    });

    test('settings round-trip', () async {
      final s = await StorageService.create();
      await s.setMusicVolume(0.4);
      await s.setSfxVolume(0.6);
      await s.setMuted(true);
      await s.setControlScheme('keyboard');
      expect(s.getMusicVolume(), 0.4);
      expect(s.getSfxVolume(), 0.6);
      expect(s.getMuted(), true);
      expect(s.getControlScheme(), 'keyboard');
    });

    test('coins, upgrades, cosmetics round-trip', () async {
      final s = await StorageService.create();
      await s.setCoins(1234);
      await s.setUpgradesOwned({'fire_rate': 3});
      await s.setCosmeticsOwned({'ship_red'});
      await s.setEquippedCosmetics({'ship': 'ship_red'});
      expect(s.getCoins(), 1234);
      expect(s.getUpgradesOwned()['fire_rate'], 3);
      expect(s.getCosmeticsOwned(), contains('ship_red'));
      expect(s.getEquippedCosmetics()['ship'], 'ship_red');
    });
  });
}
