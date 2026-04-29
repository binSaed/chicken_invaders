import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import '../components/effects/score_popup.dart';
import '../components/enemies/chicken.dart';
import '../components/player/player_ship.dart';
import '../components/player/powerup_effect_controller.dart';
import '../components/powerups/powerup.dart';
import '../components/powerups/powerup_types.dart';
import '../models/cosmetic.dart';
import '../services/economy_service.dart';
import '../services/storage_service.dart';
import '../systems/level_manager.dart';
import '../utils/constants.dart';
import 'game_config.dart';
import 'game_state.dart';

class ChickenInvadersGame extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents, DragCallbacks {
  ChickenInvadersGame({
    PlayerShip? player,
    GameState? state,
    this.storage,
    this.economy,
    math.Random? random,
    this.onWaveBanner,
    this.onLevelComplete,
    this.onGameOver,
  })  : _injectedPlayer = player,
        state = state ?? GameState(),
        random = random ?? math.Random(0xC11C1EE),
        super(
          camera: CameraComponent.withFixedResolution(
            width: GameConstants.worldWidth,
            height: GameConstants.worldHeight,
          ),
        );

  final PlayerShip? _injectedPlayer;
  final GameState state;
  final StorageService? storage;
  final EconomyService? economy;
  final math.Random random;

  void Function(int waveIndex)? onWaveBanner;
  void Function(LevelCompleteSummary summary)? onLevelComplete;
  void Function()? onGameOver;
  void Function(String sfxPath)? onSfx;

  late PlayerShip player;
  LevelManager? _levelManager;

  bool _gameOverHandled = false;

  LevelManager? get levelManager => _levelManager;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..position = Vector2.zero();
    player = _injectedPlayer ?? _buildPlayerFromEconomy();
    player.onHit ??= _handlePlayerHit;
    world.add(player);
    if (economy != null) {
      state.setCoins(economy!.coins);
      state.onEarnCoin = (amount) {
        economy!.earn(amount);
      };
    }
  }

  PlayerShip _buildPlayerFromEconomy() {
    final econ = economy;
    if (econ == null) {
      return PlayerShip(
        position: Vector2(
          GameConstants.worldWidth / 2,
          GameConstants.worldHeight - 60,
        ),
        onShoot: (_) => onSfx?.call(SfxPaths.laser),
      );
    }
    final shipKind = econ.equipped(CosmeticSlot.ship);
    final bulletKind = econ.equipped(CosmeticSlot.bullet);
    final ship = PlayerShip(
      position: Vector2(
        GameConstants.worldWidth / 2,
        GameConstants.worldHeight - 60,
      ),
      shipColor:
          kCosmetics[shipKind]?.color ?? const Color(0xFF4FC3F7),
      bulletColor:
          kCosmetics[bulletKind]?.color ?? const Color(0xFFFFEB3B),
      fireCooldownSeconds:
          GameConfig.playerBaseFireCooldown * econ.fireCooldownMultiplier(),
      bulletDamage: GameConfig.playerBaseDamage + econ.damageBonus(),
      moveSpeed: GameConfig.playerBaseSpeed * econ.moveSpeedMultiplier(),
      onShoot: (_) => onSfx?.call(SfxPaths.laser),
    );
    return ship;
  }

  bool _handlePlayerHit() {
    if (_gameOverHandled) return true;
    if (player.isInvulnerable) return true;
    final dead = state.loseLife();
    if (dead) {
      _gameOverHandled = true;
      onGameOver?.call();
    }
    player.setInvulnerable(1.5);
    onSfx?.call(SfxPaths.playerExplode);
    _shakeCamera();
    return true;
  }

  void _shakeCamera() {
    final cam = camera;
    final viewfinder = cam.viewfinder;
    final originalPosition = viewfinder.position.clone();
    const cycles = 4;
    final magnitude = GameConfig.screenShakeMagnitude;
    final cycleDuration = GameConfig.screenShakeDuration / (cycles * 2);
    Future<void> doShake() async {
      for (var i = 0; i < cycles * 2; i++) {
        final dx = (i.isEven ? magnitude : -magnitude);
        viewfinder.position = originalPosition + Vector2(dx, 0);
        await Future<void>.delayed(
          Duration(milliseconds: (cycleDuration * 1000).round()),
        );
        if (viewfinder.parent == null) return;
      }
      viewfinder.position = originalPosition;
    }
    doShake();
  }

  Future<void> startLevel(
    int levelId, {
    int? startingLives,
  }) async {
    _gameOverHandled = false;
    _clearTransientEntities();
    final lives = startingLives ?? _startingLivesFromEconomy();
    state.reset(startingLives: lives);
    if (economy != null) {
      state.setCoins(economy!.coins);
    }
    _refreshPlayerFromEconomy();
    final manager = LevelManager(
      game: this,
      storage: storage,
      onWaveBanner: (wave) => onWaveBanner?.call(wave),
      onLevelComplete: (summary) => onLevelComplete?.call(summary),
      random: math.Random(random.nextInt(1 << 31)),
    );
    _levelManager?.removeFromParent();
    _levelManager = manager;
    add(manager);
    await manager.start(levelId);
    player.position = Vector2(
      GameConstants.worldWidth / 2,
      GameConstants.worldHeight - 60,
    );
  }

  int _startingLivesFromEconomy() {
    final base = GameConfig.startingLives;
    final bonus = economy?.maxLivesBonus() ?? 0;
    return base + bonus;
  }

  void _refreshPlayerFromEconomy() {
    final econ = economy;
    if (econ == null) return;
    final shipKind = econ.equipped(CosmeticSlot.ship);
    final bulletKind = econ.equipped(CosmeticSlot.bullet);
    player
      ..shipColor = kCosmetics[shipKind]?.color ?? player.shipColor
      ..bulletColor = kCosmetics[bulletKind]?.color ?? player.bulletColor
      ..fireCooldownSeconds =
          GameConfig.playerBaseFireCooldown * econ.fireCooldownMultiplier()
      ..bulletDamage = GameConfig.playerBaseDamage + econ.damageBonus()
      ..moveSpeed = GameConfig.playerBaseSpeed * econ.moveSpeedMultiplier();
  }

  void refreshPlayerFromEconomy() => _refreshPlayerFromEconomy();

  Future<void> startEndless() async {
    _gameOverHandled = false;
    _clearTransientEntities();
    final lives = _startingLivesFromEconomy();
    state.reset(startingLives: lives);
    if (economy != null) {
      state.setCoins(economy!.coins);
    }
    _refreshPlayerFromEconomy();
    final manager = LevelManager(
      game: this,
      storage: storage,
      onWaveBanner: (wave) => onWaveBanner?.call(wave),
      random: math.Random(random.nextInt(1 << 31)),
    );
    _levelManager?.removeFromParent();
    _levelManager = manager;
    add(manager);
    await manager.startEndless();
    player.position = Vector2(
      GameConstants.worldWidth / 2,
      GameConstants.worldHeight - 60,
    );
  }

  Chicken spawnChicken({
    required Vector2 position,
    int hp = 1,
    double eggDropChance = 0,
    double powerupDropChance = 0,
    int scoreValue = 100,
    int coinValue = 1,
  }) {
    final chicken = Chicken(
      position: position,
      hp: hp,
      eggDropChance: eggDropChance,
      powerupDropChance: powerupDropChance,
      scoreValue: scoreValue,
      coinValue: coinValue,
      random: math.Random(random.nextInt(1 << 31)),
      onKilled: handleChickenKilled,
    );
    world.add(chicken);
    return chicken;
  }

  void handleChickenKilled(Chicken chicken) {
    state.registerChickenScore(chicken);
    onSfx?.call(SfxPaths.chickenDie);
    onSfx?.call(SfxPaths.coin);
    final popup = ScorePopup(
      position: chicken.position.clone(),
      amount: chicken.scoreValue,
    );
    world.add(popup);
    if (chicken.powerupDropChance > 0 &&
        chicken.random.nextDouble() < chicken.powerupDropChance) {
      _spawnPowerup(chicken.position);
    }
  }

  void _spawnPowerup(Vector2 position) {
    final kinds = [
      PowerupKind.rapidFire,
      PowerupKind.multiShot,
      PowerupKind.bomb,
      PowerupKind.extraLife,
    ];
    final weights = [4, 4, 2, 1];
    final total = weights.fold<int>(0, (a, b) => a + b);
    final pick = random.nextInt(total);
    var acc = 0;
    var chosenIndex = 0;
    for (var i = 0; i < kinds.length; i++) {
      acc += weights[i];
      if (pick < acc) {
        chosenIndex = i;
        break;
      }
    }
    final kind = kinds[chosenIndex];
    final powerup = Powerup(
      position: position.clone(),
      spec: specForKind(kind),
      onPickup: (p) => applyPowerup(p.spec.kind),
    );
    world.add(powerup);
  }

  void applyPowerup(PowerupKind kind) {
    onSfx?.call(SfxPaths.powerup);
    switch (kind) {
      case PowerupKind.rapidFire:
      case PowerupKind.multiShot:
        for (final controller
            in player.children.whereType<PowerupEffectController>().toList()) {
          controller.removeFromParent();
        }
        player.add(PowerupEffectController(player: player, kind: kind));
        break;
      case PowerupKind.bomb:
        _detonateBomb();
        break;
      case PowerupKind.extraLife:
        state.gainLife(cap: state.startingLives + 2);
        break;
    }
  }

  void _detonateBomb() {
    final chickens = world.children.whereType<Chicken>().toList();
    for (final c in chickens) {
      if (!c.dead) {
        c.takeDamage(c.hp);
      }
    }
  }

  void resetGameOverFlag() {
    _gameOverHandled = false;
  }

  void endLevel() {
    _clearTransientEntities();
    _gameOverHandled = false;
    state.setStatus(GameStatus.menu);
  }

  void _clearTransientEntities() {
    for (final c in world.children.toList()) {
      if (c is PlayerShip) continue;
      c.removeFromParent();
    }
    for (final controller
        in player.children.whereType<PowerupEffectController>().toList()) {
      controller.removeFromParent();
    }
    // The new LevelManager will rebuild its background + starfield, so let it
    // recreate them fresh rather than reusing stale references.
    _levelManager?.removeFromParent();
    _levelManager = null;
  }
}
