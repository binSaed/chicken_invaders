import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../components/enemies/chicken.dart';
import '../components/enemies/formation.dart';
import '../game/game_config.dart';
import '../game/chicken_invaders_game.dart';
import 'spawn_patterns.dart';

const List<Color> _kChickenPalette = <Color>[
  Color(0xFF4FC3F7),
  Color(0xFF81C784),
  Color(0xFFBA68C8),
  Color(0xFFFFB74D),
  Color(0xFFE57373),
];

class WaveSpec {
  const WaveSpec({
    required this.index,
    required this.chickenSpeed,
    required this.eggDropChance,
    required this.chickenHp,
    this.isFinalWave = false,
  });

  final int index;
  final double chickenSpeed;
  final double eggDropChance;
  final int chickenHp;
  final bool isFinalWave;
}

class WaveManager extends Component {
  WaveManager({
    required this.game,
    required this.totalWaves,
    required this.baseSpeed,
    required this.baseDropChance,
    required this.baseHp,
    this.endless = false,
    this.bannerDuration = GameConfig.waveBannerDurationSeconds,
    this.onWaveCleared,
    this.onWaveStart,
    this.onAllWavesCleared,
    math.Random? random,
  })  : _random = random ?? math.Random();

  final ChickenInvadersGame game;
  final int totalWaves;
  final double baseSpeed;
  final double baseDropChance;
  final int baseHp;
  final bool endless;
  final double bannerDuration;
  void Function(int waveIndex)? onWaveStart;
  void Function(int waveIndex)? onWaveCleared;
  void Function()? onAllWavesCleared;

  final math.Random _random;

  ChickenFormation? _activeFormation;
  int _currentWave = 0;
  bool _waveActive = false;
  bool _intermission = false;
  double _intermissionTimer = 0;
  bool _completed = false;
  bool _paused = false;

  int get currentWave => _currentWave;
  ChickenFormation? get activeFormation => _activeFormation;
  bool get waveActive => _waveActive;
  bool get inIntermission => _intermission;
  bool get isCompleted => _completed;
  bool get isPaused => _paused;

  void pauseProgression() {
    _paused = true;
  }

  void resumeProgression() {
    _paused = false;
  }

  WaveSpec specForWave(int waveIndex) {
    final extra = waveIndex - 1;
    return WaveSpec(
      index: waveIndex,
      chickenSpeed: baseSpeed + extra * GameConfig.chickenSpeedPerWave,
      eggDropChance:
          baseDropChance + extra * GameConfig.eggDropChancePerWave,
      chickenHp: 1 + (waveIndex >= 4 ? 1 : 0),
      isFinalWave: !endless && waveIndex >= totalWaves,
    );
  }

  Future<void> startNextWave() async {
    if (_completed && !endless) return;
    _currentWave += 1;
    final spec = specForWave(_currentWave);
    final positions = SpawnPatterns.positionsForWave(_currentWave);
    final formation = ChickenFormation(speed: spec.chickenSpeed);
    _activeFormation = formation;
    game.world.add(formation);
    for (var i = 0; i < positions.length; i++) {
      final pos = positions[i];
      final color = _kChickenPalette[
          (_currentWave + (pos.y / 30).round()) % _kChickenPalette.length];
      final chicken = Chicken(
        position: pos.clone(),
        hp: spec.chickenHp,
        eggDropChance: spec.eggDropChance,
        powerupDropChance: GameConfig.powerupDropChance,
        scoreValue: GameConfig.chickenScoreValue,
        coinValue: GameConfig.coinPerKill,
        bodyColor: color,
        random: math.Random(_random.nextInt(1 << 31)),
        onKilled: game.handleChickenKilled,
      );
      formation.addChicken(chicken);
    }
    _waveActive = true;
    _intermission = false;
    onWaveStart?.call(_currentWave);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_completed) return;
    if (_paused) return;
    if (_intermission) {
      _intermissionTimer -= dt;
      if (_intermissionTimer <= 0) {
        _intermission = false;
        _waveActive = false;
        startNextWave();
      }
      return;
    }
    if (!_waveActive) return;

    final formation = _activeFormation;
    if (formation == null) return;

    if (formation.isCleared) {
      onWaveCleared?.call(_currentWave);
      _waveActive = false;
      formation.removeFromParent();
      _activeFormation = null;
      if (!endless && _currentWave >= totalWaves) {
        _completed = true;
        onAllWavesCleared?.call();
      } else {
        _intermission = true;
        _intermissionTimer = bannerDuration;
      }
    }
  }

  void reset() {
    _activeFormation?.removeFromParent();
    _activeFormation = null;
    _currentWave = 0;
    _waveActive = false;
    _intermission = false;
    _intermissionTimer = 0;
    _completed = false;
  }
}
