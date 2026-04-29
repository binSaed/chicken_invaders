import 'package:chicken_invaders/systems/spawn_patterns.dart';
import 'package:chicken_invaders/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpawnPatterns', () {
    test('Wave 1 returns a 4x8 grid', () {
      expect(SpawnPatterns.patternForWave(1), WavePattern.grid);
      final positions = SpawnPatterns.positionsForWave(1);
      expect(positions.length, 32);
    });

    test('Wave 2 returns a V-formation pattern', () {
      expect(SpawnPatterns.patternForWave(2), WavePattern.vFormation);
      final positions = SpawnPatterns.positionsForWave(2);
      expect(positions.isNotEmpty, true);
    });

    test('Wave 3 returns columns of equal length', () {
      expect(SpawnPatterns.patternForWave(3), WavePattern.columnDive);
      final positions = SpawnPatterns.positionsForWave(3);
      expect(positions.length, 30);
    });

    test('Wave 4 returns descending arcs', () {
      expect(SpawnPatterns.patternForWave(4), WavePattern.descendingArcs);
      final positions = SpawnPatterns.positionsForWave(4);
      expect(positions.length, greaterThan(15));
    });

    test('Wave 5 returns a dense swarm', () {
      expect(SpawnPatterns.patternForWave(5), WavePattern.denseSwarm);
      final positions = SpawnPatterns.positionsForWave(5);
      expect(positions.length, 45);
    });

    test('all positions are inside the world bounds', () {
      for (var w = 1; w <= 5; w++) {
        for (final p in SpawnPatterns.positionsForWave(w)) {
          expect(p.x, greaterThan(0));
          expect(p.x, lessThan(GameConstants.worldWidth));
          expect(p.y, greaterThan(0));
          expect(p.y, lessThan(GameConstants.worldHeight));
        }
      }
    });
  });
}
