import 'dart:math' as math;

import 'package:flame/components.dart';

import '../components/background/starfield.dart';
import '../components/background/themed_background.dart';
import '../components/enemies/boss_armored_hen.dart';
import '../components/enemies/boss_chicken.dart';
import '../components/enemies/boss_giant_chicken.dart';
import '../components/enemies/boss_mothership.dart';
import '../game/chicken_invaders_game.dart';
import '../game/game_config.dart';
import '../game/levels/level_definitions.dart';
import '../models/level.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import 'wave_manager.dart';

class LevelManager extends Component {
  LevelManager({
    required this.game,
    this.storage,
    this.onLevelStart,
    this.onWaveBanner,
    this.onLevelComplete,
    math.Random? random,
  }) : _random = random ?? math.Random();

  final ChickenInvadersGame game;
  final StorageService? storage;
  void Function(Level level)? onLevelStart;
  void Function(int waveIndex)? onWaveBanner;
  void Function(LevelCompleteSummary summary)? onLevelComplete;

  final math.Random _random;

  Level? _activeLevel;
  WaveManager? _waveManager;
  ThemedBackground? _background;
  Starfield? _starfield;
  BossChicken? _activeBoss;
  bool _bossSpawned = false;
  DateTime? _levelStartTime;

  Level? get activeLevel => _activeLevel;
  WaveManager? get waveManager => _waveManager;
  ThemedBackground? get background => _background;
  BossChicken? get activeBoss => _activeBoss;
  bool get bossSpawned => _bossSpawned;

  Future<void> start(int levelId) async {
    final level = levelById(levelId);
    _activeLevel = level;
    _levelStartTime = DateTime.now();
    _bossSpawned = false;
    _activeBoss?.removeFromParent();
    _activeBoss = null;

    final bg = _background ?? ThemedBackground(theme: level.theme);
    if (_background == null) {
      _background = bg;
      game.world.add(bg);
    } else {
      bg.applyTheme(level.theme);
    }
    _ensureStarfield(level.theme == LevelTheme.space);

    _waveManager?.removeFromParent();

    final waveManager = WaveManager(
      game: game,
      totalWaves: level.waveCount,
      baseSpeed:
          GameConfig.chickenBaseSpeed +
              (level.id - 1) * GameConfig.chickenSpeedPerLevel,
      baseDropChance: GameConfig.chickenEggDropChance +
          (level.id - 1) * GameConfig.eggDropChancePerLevel,
      baseHp: 1,
      endless: false,
      onWaveStart: (w) {
        game.state.setCurrentWave(w);
        onWaveBanner?.call(w);
      },
      onAllWavesCleared: _onAllWavesCleared,
      random: math.Random(_random.nextInt(1 << 31)),
    );
    _waveManager = waveManager;
    add(waveManager);
    game.state.startLevel(
      levelId: level.id,
      startingLives: game.state.startingLives,
    );
    game.state.setCurrentWave(1);
    onLevelStart?.call(level);
    await waveManager.startNextWave();
  }

  Future<void> startEndless({double extraSpeed = 0}) async {
    _activeLevel = null;
    _ensureStarfield(true);
    final waveManager = WaveManager(
      game: game,
      totalWaves: 9999,
      baseSpeed: GameConfig.chickenBaseSpeed +
          (kLevels.length - 1) * GameConfig.chickenSpeedPerLevel +
          extraSpeed,
      baseDropChance: GameConfig.chickenEggDropChance +
          (kLevels.length - 1) * GameConfig.eggDropChancePerLevel,
      baseHp: 1,
      endless: true,
      onWaveStart: (w) {
        game.state.setCurrentWave(w);
        onWaveBanner?.call(w);
      },
      onWaveCleared: _handleEndlessWaveCleared,
      random: math.Random(_random.nextInt(1 << 31)),
    );
    _waveManager?.removeFromParent();
    _waveManager = waveManager;
    add(waveManager);
    await waveManager.startNextWave();
  }

  void _handleEndlessWaveCleared(int waveIndex) {
    if (waveIndex % 5 != 0) return;
    final wm = _waveManager;
    if (wm == null) return;
    wm.pauseProgression();
    final bossKind = BossKind.values[(waveIndex ~/ 5 - 1) % BossKind.values.length];
    final hp = GameConfig.bossBaseHp +
        (waveIndex ~/ 5) * GameConfig.bossHpPerEndlessWave * 5;
    final boss = _bossForKind(
      bossKind,
      maxHp: hp,
      random: math.Random(_random.nextInt(1 << 31)),
    );
    _activeBoss = boss;
    game.world.add(boss);
  }

  void _onAllWavesCleared() {
    _bossSpawned = true;
    _spawnBoss();
  }

  void _ensureStarfield(bool enabled) {
    if (enabled && _starfield == null) {
      final s = Starfield(random: math.Random(_random.nextInt(1 << 31)));
      _starfield = s;
      game.world.add(s);
    } else if (!enabled && _starfield != null) {
      _starfield!.removeFromParent();
      _starfield = null;
    }
  }

  void _spawnBoss() {
    final level = _activeLevel;
    if (level == null) {
      _onBossDefeated();
      return;
    }
    final boss = _bossForKind(
      level.boss,
      maxHp: GameConfig.bossBaseHp +
          (level.id - 1) * GameConfig.bossHpPerLevel,
      random: math.Random(_random.nextInt(1 << 31)),
    );
    _activeBoss = boss;
    game.world.add(boss);
  }

  BossChicken _bossForKind(
    BossKind kind, {
    required double maxHp,
    required math.Random random,
  }) {
    final position = Vector2(
      GameConstants.worldWidth / 2,
      120,
    );
    void onDefeated(BossChicken b) {
      _activeBoss = null;
      if (_activeLevel == null) {
        // endless mode — boss done, resume waves
        _waveManager?.resumeProgression();
        game.state.registerBossKill(score: GameConfig.bossScoreValue);
        game.state.earnCoin(GameConfig.coinBossBonus);
      } else {
        _onBossDefeated();
      }
    }

    void onHit(BossChicken b) {
      game.onSfx?.call(SfxPaths.hit);
    }

    switch (kind) {
      case BossKind.giantChicken:
        return BossGiantChicken(
          position: position,
          maxHp: maxHp,
          random: random,
          onDefeated: onDefeated,
        )..onHit = onHit;
      case BossKind.armoredHen:
        return BossArmoredHen(
          position: position,
          maxHp: maxHp,
          random: random,
          onDefeated: onDefeated,
        )..onHit = onHit;
      case BossKind.mothership:
        return BossMothership(
          position: position,
          maxHp: maxHp,
          random: random,
          onDefeated: onDefeated,
        )..onHit = onHit;
    }
  }

  void _onBossDefeated() {
    final level = _activeLevel;
    if (level == null) {
      return;
    }
    if (level.id == kLevels.last.id) {
      // last level cleared
    }
    final timeSeconds = _levelStartTime == null
        ? 0
        : DateTime.now().difference(_levelStartTime!).inMilliseconds / 1000;
    final timeBonus = math.max(0, (300 - timeSeconds.round()) * 5).toInt();
    final livesBonus = game.state.lives * 500;
    final killScore = game.state.score;
    final totalScore = killScore + livesBonus + timeBonus;

    final clearBonus = GameConfig.coinClearBonus;
    final noDeathBonus =
        game.state.diedThisLevel ? 0 : GameConfig.coinNoDeathBonus;
    final bossBonus = GameConfig.coinBossBonus;
    game.state
      ..earnCoin(clearBonus)
      ..earnCoin(noDeathBonus)
      ..earnCoin(bossBonus);

    final summary = LevelCompleteSummary(
      level: level,
      killScore: killScore,
      livesBonus: livesBonus,
      timeBonus: timeBonus,
      totalScore: totalScore,
      coinClearBonus: clearBonus,
      coinNoDeathBonus: noDeathBonus,
      coinBossBonus: bossBonus,
    );

    storage?.markLevelComplete(level.id);
    storage?.setLevelBestScore(level.id, totalScore);
    if (level.id == kLevels.last.id) {
      storage?.setEndlessUnlocked(true);
    }

    game.state.completeLevel();
    onLevelComplete?.call(summary);
  }

  void notifyBossKilled() {
    _onBossDefeated();
  }

  void clearBoss() {
    _activeBoss?.removeFromParent();
    _activeBoss = null;
  }

  void clear() {
    _waveManager?.removeFromParent();
    _waveManager = null;
    _activeLevel = null;
  }
}

class LevelCompleteSummary {
  const LevelCompleteSummary({
    required this.level,
    required this.killScore,
    required this.livesBonus,
    required this.timeBonus,
    required this.totalScore,
    required this.coinClearBonus,
    required this.coinNoDeathBonus,
    required this.coinBossBonus,
  });

  final Level level;
  final int killScore;
  final int livesBonus;
  final int timeBonus;
  final int totalScore;
  final int coinClearBonus;
  final int coinNoDeathBonus;
  final int coinBossBonus;

  int get totalCoinBonus => coinClearBonus + coinNoDeathBonus + coinBossBonus;
}
