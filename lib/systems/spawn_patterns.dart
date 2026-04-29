import 'dart:math' as math;

import 'package:flame/components.dart';

import '../utils/constants.dart';

enum WavePattern { grid, vFormation, columnDive, descendingArcs, denseSwarm }

class SpawnPatterns {
  static WavePattern patternForWave(int waveIndex) {
    switch (waveIndex) {
      case 1:
        return WavePattern.grid;
      case 2:
        return WavePattern.vFormation;
      case 3:
        return WavePattern.columnDive;
      case 4:
        return WavePattern.descendingArcs;
      default:
        return WavePattern.denseSwarm;
    }
  }

  static List<Vector2> positionsForWave(int waveIndex) {
    switch (patternForWave(waveIndex)) {
      case WavePattern.grid:
        return _grid(rows: 4, cols: 8, hSpacing: 36, vSpacing: 30, top: 60);
      case WavePattern.vFormation:
        return _vFormation(arms: 5, spacing: 24);
      case WavePattern.columnDive:
        return _columns(cols: 6, perCol: 5, spacing: 28);
      case WavePattern.descendingArcs:
        return _arcs(rows: 3, spacing: 22);
      case WavePattern.denseSwarm:
        return _grid(rows: 5, cols: 9, hSpacing: 32, vSpacing: 26, top: 50);
    }
  }

  static List<Vector2> _grid({
    required int rows,
    required int cols,
    required double hSpacing,
    required double vSpacing,
    required double top,
  }) {
    final positions = <Vector2>[];
    final totalWidth = (cols - 1) * hSpacing;
    final startX = (GameConstants.worldWidth - totalWidth) / 2;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        positions.add(Vector2(startX + c * hSpacing, top + r * vSpacing));
      }
    }
    return positions;
  }

  static List<Vector2> _vFormation({required int arms, required double spacing}) {
    final centerX = GameConstants.worldWidth / 2;
    final positions = <Vector2>[];
    for (var i = 0; i < arms; i++) {
      final y = 60 + i * spacing;
      final dx = (i + 1) * spacing;
      if (i == 0) {
        positions.add(Vector2(centerX, y));
      } else {
        positions.add(Vector2(centerX - dx, y));
        positions.add(Vector2(centerX + dx, y));
      }
    }
    return positions;
  }

  static List<Vector2> _columns({
    required int cols,
    required int perCol,
    required double spacing,
  }) {
    final positions = <Vector2>[];
    final totalWidth = (cols - 1) * spacing * 1.4;
    final startX = (GameConstants.worldWidth - totalWidth) / 2;
    for (var c = 0; c < cols; c++) {
      for (var r = 0; r < perCol; r++) {
        positions.add(Vector2(startX + c * spacing * 1.4, 50 + r * spacing));
      }
    }
    return positions;
  }

  static List<Vector2> _arcs({required int rows, required double spacing}) {
    final positions = <Vector2>[];
    final centerX = GameConstants.worldWidth / 2;
    for (var r = 0; r < rows; r++) {
      final radius = 90 + r * 22;
      final count = 7 + r * 2;
      final yOffset = 70 + r * spacing * 1.6;
      for (var i = 0; i < count; i++) {
        final t = (i + 1) / (count + 1);
        final angle = math.pi * t;
        final x = centerX + math.cos(angle) * radius;
        final y = yOffset + math.sin(angle) * spacing * 0.4;
        positions.add(Vector2(x, y));
      }
    }
    return positions;
  }
}
