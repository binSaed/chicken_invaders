import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/game_config.dart';
import '../../utils/constants.dart';
import '../enemies/boss_chicken.dart';
import '../enemies/chicken.dart';
import '../enemies/chicken_egg.dart';
import 'player_bullet.dart';

enum PlayerKeyboardDirection { left, right, up, down }

class PlayerShip extends PositionComponent
    with KeyboardHandler, CollisionCallbacks, DragCallbacks {
  PlayerShip({
    Vector2? position,
    this.fireCooldownSeconds = GameConfig.playerBaseFireCooldown,
    this.bulletDamage = GameConfig.playerBaseDamage,
    this.moveSpeed = GameConfig.playerBaseSpeed,
    this.bulletColor = const Color(0xFFFFEB3B),
    this.shipColor = const Color(0xFF4FC3F7),
    this.onShoot,
  }) : super(
          position: position ?? Vector2(180, 580),
          size: Vector2(GameConfig.playerWidth, GameConfig.playerHeight),
          anchor: Anchor.center,
          priority: 3,
        );

  double fireCooldownSeconds;
  int bulletDamage;
  double moveSpeed;
  Color bulletColor;
  Color shipColor;
  void Function(PlayerBullet bullet)? onShoot;
  bool Function()? onHit;

  double _cooldown = 0;
  bool _firing = false;
  bool _invulnerable = false;
  double _invulnerabilityTimer = 0;
  double _blinkTimer = 0;
  double _thrusterPulse = 0;

  final Set<PlayerKeyboardDirection> _heldDirections =
      <PlayerKeyboardDirection>{};

  double _rapidFireMultiplier = 1;
  int _bulletStreams = 1;

  bool get isInvulnerable => _invulnerable;

  void setHeldDirections(Set<PlayerKeyboardDirection> directions) {
    _heldDirections
      ..clear()
      ..addAll(directions);
  }

  void setFiring(bool value) {
    _firing = value;
  }

  void applyRapidFire(double multiplier) {
    _rapidFireMultiplier = multiplier;
  }

  void clearRapidFire() {
    _rapidFireMultiplier = 1;
  }

  void applyMultiShot(int streams) {
    _bulletStreams = streams.clamp(1, 9);
  }

  void clearMultiShot() {
    _bulletStreams = 1;
  }

  void setInvulnerable(double duration) {
    _invulnerable = true;
    _invulnerabilityTimer = duration;
    _blinkTimer = 0;
  }

  @override
  Future<void> onLoad() async {
    add(
      RectangleHitbox(
        size: size * GameConfig.playerHitboxScale,
        position: size / 2,
        anchor: Anchor.center,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _thrusterPulse += dt * 12;

    if (_invulnerable) {
      _invulnerabilityTimer -= dt;
      _blinkTimer += dt;
      if (_invulnerabilityTimer <= 0) {
        _invulnerable = false;
      }
    }

    if (_heldDirections.isNotEmpty) {
      final delta = Vector2.zero();
      if (_heldDirections.contains(PlayerKeyboardDirection.left)) {
        delta.x -= 1;
      }
      if (_heldDirections.contains(PlayerKeyboardDirection.right)) {
        delta.x += 1;
      }
      if (_heldDirections.contains(PlayerKeyboardDirection.up)) {
        delta.y -= 1;
      }
      if (_heldDirections.contains(PlayerKeyboardDirection.down)) {
        delta.y += 1;
      }
      if (delta.length2 > 0) {
        delta.normalize();
        position += delta * moveSpeed * dt;
      }
    }

    _clampToWorld();

    if (_cooldown > 0) {
      _cooldown -= dt;
    }
    if (_firing) {
      _tryFire();
    }
  }

  void _clampToWorld() {
    final halfW = size.x / 2;
    final halfH = size.y / 2;
    position.x = position.x.clamp(halfW, GameConstants.worldWidth - halfW);
    position.y = position.y.clamp(halfH, GameConstants.worldHeight - halfH);
  }

  void tryFire() => _tryFire();

  void _tryFire() {
    if (_cooldown > 0) return;
    final cooldown = fireCooldownSeconds * _rapidFireMultiplier;
    _cooldown = cooldown;

    final muzzle = Vector2(position.x, position.y - size.y / 2);
    final spreadCount = _bulletStreams;
    if (spreadCount == 1) {
      _spawnBullet(muzzle, Vector2(0, -GameConfig.bulletSpeed));
    } else {
      final angles = _bulletAngles(spreadCount);
      for (final angle in angles) {
        final velocity = Vector2(
          math.sin(angle) * GameConfig.bulletSpeed,
          -math.cos(angle) * GameConfig.bulletSpeed,
        );
        _spawnBullet(muzzle, velocity);
      }
    }
  }

  List<double> _bulletAngles(int count) {
    if (count <= 1) return const [0];
    final spread = GameConfig.multiShotSpread;
    final start = -spread * (count - 1) / 2;
    return List<double>.generate(count, (i) => start + spread * i);
  }

  void _spawnBullet(Vector2 muzzle, Vector2 velocity) {
    final bullet = PlayerBullet(
      position: muzzle.clone(),
      velocity: velocity,
      damage: bulletDamage,
      color: bulletColor,
    );
    parent?.add(bullet);
    onShoot?.call(bullet);
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    final left = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    final right = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);
    final up = keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
        keysPressed.contains(LogicalKeyboardKey.keyW);
    final down = keysPressed.contains(LogicalKeyboardKey.arrowDown) ||
        keysPressed.contains(LogicalKeyboardKey.keyS);

    final directions = <PlayerKeyboardDirection>{};
    if (left) directions.add(PlayerKeyboardDirection.left);
    if (right) directions.add(PlayerKeyboardDirection.right);
    if (up) directions.add(PlayerKeyboardDirection.up);
    if (down) directions.add(PlayerKeyboardDirection.down);
    setHeldDirections(directions);

    final firing = keysPressed.contains(LogicalKeyboardKey.space) ||
        keysPressed.contains(LogicalKeyboardKey.enter);
    setFiring(firing);
    return false;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_invulnerable) return;
    if (other is ChickenEgg ||
        other is Chicken ||
        other is BossChicken) {
      final hookHandled = onHit?.call() ?? false;
      if (!hookHandled) {
        setInvulnerable(GameConfig.invulnerabilityDurationSeconds);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_invulnerable) {
      final phase = (_blinkTimer * 12).floor();
      if (phase.isOdd) return;
    }
    final w = size.x;
    final h = size.y;

    final pulse = (math.sin(_thrusterPulse) * 0.15 + 0.85);
    final flameLength = h * 0.55 * pulse;
    final flamePaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFFFD54F), Color(0x00FF6F00)],
        stops: [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.95),
        radius: flameLength,
      ));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.95 + flameLength * 0.3),
        width: w * 0.5,
        height: flameLength,
      ),
      flamePaint,
    );

    final hullDark = Color.lerp(shipColor, Colors.black, 0.5) ?? shipColor;
    final hullLight = Color.lerp(shipColor, Colors.white, 0.4) ?? shipColor;

    final wingPath = Path()
      ..moveTo(0, h * 0.62)
      ..lineTo(w * 0.32, h * 0.45)
      ..lineTo(w * 0.32, h * 0.92)
      ..lineTo(w * 0.05, h)
      ..close();
    final wingPath2 = Path()
      ..moveTo(w, h * 0.62)
      ..lineTo(w * 0.68, h * 0.45)
      ..lineTo(w * 0.68, h * 0.92)
      ..lineTo(w * 0.95, h)
      ..close();
    final wingPaint = Paint()..color = hullDark;
    canvas.drawPath(wingPath, wingPaint);
    canvas.drawPath(wingPath2, wingPaint);

    final wingTipPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawCircle(Offset(w * 0.05, h * 0.95), w * 0.06, wingTipPaint);
    canvas.drawCircle(Offset(w * 0.95, h * 0.95), w * 0.06, wingTipPaint);

    final hullPath = Path()
      ..moveTo(w * 0.5, 0)
      ..quadraticBezierTo(w * 0.85, h * 0.4, w * 0.78, h * 0.85)
      ..lineTo(w * 0.5, h * 0.95)
      ..lineTo(w * 0.22, h * 0.85)
      ..quadraticBezierTo(w * 0.15, h * 0.4, w * 0.5, 0)
      ..close();
    final hullPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [hullLight, shipColor, hullDark],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(hullPath, hullPaint);

    final cockpitPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFE0F7FA), Color(0xFF00ACC1)],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.4),
        radius: w * 0.18,
      ));
    canvas.drawCircle(Offset(w * 0.5, h * 0.4), w * 0.16, cockpitPaint);
    canvas.drawCircle(
      Offset(w * 0.46, h * 0.36),
      w * 0.04,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

    final tipPaint = Paint()..color = const Color(0xFFFFEE58);
    final tipPath = Path()
      ..moveTo(w * 0.5, h * -0.05)
      ..lineTo(w * 0.55, h * 0.12)
      ..lineTo(w * 0.45, h * 0.12)
      ..close();
    canvas.drawPath(tipPath, tipPaint);
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    setFiring(true);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    position += event.localDelta;
    _clampToWorld();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    setFiring(false);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    setFiring(false);
  }
}
