import 'package:chicken_invaders/game/levels/level_definitions.dart';
import 'package:chicken_invaders/models/level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Level definitions', () {
    test('IDs are unique and sequential', () {
      final ids = kLevels.map((l) => l.id).toList();
      expect(ids.toSet().length, ids.length);
      for (var i = 0; i < ids.length; i++) {
        expect(ids[i], i + 1);
      }
    });

    test('every level has a wave count of 5 and a unique boss', () {
      expect(kLevels.length, 3);
      for (final l in kLevels) {
        expect(l.waveCount, 5);
      }
      final bosses = kLevels.map((l) => l.boss).toSet();
      expect(bosses.length, kLevels.length);
    });

    test('themes map to the expected level', () {
      expect(kLevels[0].theme, LevelTheme.pasture);
      expect(kLevels[1].theme, LevelTheme.clouds);
      expect(kLevels[2].theme, LevelTheme.space);
    });

    test('levelById returns the matching level', () {
      expect(levelById(2).name, 'Sky Patrol');
      expect(levelById(99).id, 1);
    });
  });
}
