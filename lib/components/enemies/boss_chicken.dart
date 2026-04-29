import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../game/game_config.dart';
import '../../models/level.dart';
import '../../utils/constants.dart';
import '../effects/explosion.dart';
import '../effects/hit_spark.dart';
import 'chicken_egg.dart';

abstract class BossChicken extends PositionComponent with CollisionCallbacks {
  BossChicken({
    required Vector2 position,
    required this.maxHp,
    required this.bossKind,
    this.color = const Color(0xFFFFCDD2),
    math.Random? random,
    this.onDefeated,
    this.onProjectile,
  })  : _random = random ?? math.Random(),
        _hp = maxHp,
        super(
          position: position,
          size: Vector2(GameConfig.bossWidth, GameConfig.bossHeight),
          anchor: Anchor.center,
          priority: 2,
        );

  final double maxHp;
  final BossKind bossKind;
  final Color color;
  final math.Random _random;
  void Function(BossChicken boss)? onDefeated;
  void Function(ChickenEgg egg)? onProjectile;
  void Function(BossChicken boss)? onHit;

  double _hp;
  bool _dead = false;
  double _patternTimer = 0;
  double _attackTimer = 0;
  int _patternIndex = 0;
  double _xVelocity = 60;
  double _wingTime = 0;
  double _hitFlash = 0;
  double _knockback = 0;

  double get hp => _hp;
  bool get dead => _dead;
  double get hpRatio => maxHp <= 0 ? 0 : (_hp / maxHp).clamp(0, 1);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      RectangleHitbox(
        size: size * 0.85,
        position: size / 2,
        anchor: Anchor.center,
      ),
    );
  }

  void takeDamage(double amount, {Vector2? hitPoint}) {
    if (_dead) return;
    _hp -= amount;
    final spark = hitPoint ?? position;
    parent?.add(
      HitSpark(
        position: spark.clone(),
        random: _random,
      ),
    );
    _hitFlash = 0.14;
    _knockback = 0.16;
    onHit?.call(this);
    if (_hp <= 0) {
      _dead = true;
      parent?.add(Explosion(
        position: position.clone(),
        color: color,
        random: _random,
      ));
      // Bigger secondary blast
      parent?.add(Explosion(
        position: position.clone(),
        color: const Color(0xFFFFEB3B),
        radius: 36,
        particleCount: 22,
        random: _random,
      ));
      onDefeated?.call(this);
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_dead) return;
    _wingTime += dt * 5;
    if (_hitFlash > 0) _hitFlash -= dt;
    if (_knockback > 0) _knockback -= dt;
    _patternTimer += dt;
    _attackTimer += dt;

    position.x += _xVelocity * dt;
    if (position.x > GameConstants.worldWidth - size.x / 2) {
      position.x = GameConstants.worldWidth - size.x / 2;
      _xVelocity = -_xVelocity;
    } else if (position.x < size.x / 2) {
      position.x = size.x / 2;
      _xVelocity = -_xVelocity;
    }

    final cadence = attackCadenceSeconds(_patternIndex);
    if (_attackTimer >= cadence) {
      _attackTimer = 0;
      executeAttack(_patternIndex);
    }
    if (_patternTimer >= patternDurationSeconds(_patternIndex)) {
      _patternTimer = 0;
      _patternIndex = (_patternIndex + 1) % patternCount;
    }
  }

  int get patternCount;
  double attackCadenceSeconds(int patternIndex);
  double patternDurationSeconds(int patternIndex);
  void executeAttack(int patternIndex);

  void spawnEgg(Vector2 position) {
    final egg = ChickenEgg(position: position.clone());
    parent?.add(egg);
    onProjectile?.call(egg);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;
    final wingFlap = math.sin(_wingTime) * 0.06;
    if (_knockback > 0) {
      final shake = math.sin(_knockback * 80) * 2.5;
      canvas.translate(shake, 0);
    }

    final feetPaint = Paint()..color = const Color(0xFFFF8F00);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.32, h * 0.95, w * 0.12, h * 0.05),
      feetPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.56, h * 0.95, w * 0.12, h * 0.05),
      feetPaint,
    );

    final bodyHighlight = Color.lerp(color, Colors.white, 0.5) ?? color;
    final bodyShadow = Color.lerp(color, Colors.black, 0.35) ?? color;

    final bodyRect = Rect.fromLTWH(w * 0.08, h * 0.32, w * 0.84, h * 0.62);
    canvas.drawOval(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bodyHighlight, color, bodyShadow],
        ).createShader(bodyRect),
    );

    final wingPaint = Paint()..color = Colors.white;
    final leftWing = Rect.fromLTWH(
      -w * 0.05,
      h * 0.4 + wingFlap * h,
      w * 0.4,
      h * 0.34,
    );
    final rightWing = Rect.fromLTWH(
      w * 0.65,
      h * 0.4 + wingFlap * h,
      w * 0.4,
      h * 0.34,
    );
    canvas.drawOval(leftWing, wingPaint);
    canvas.drawOval(rightWing, wingPaint);

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.3),
      w * 0.24,
      Paint()..color = Colors.white,
    );

    final combPaint = Paint()..color = const Color(0xFFD32F2F);
    canvas.drawCircle(Offset(w * 0.42, h * 0.12), w * 0.06, combPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.08), w * 0.07, combPaint);
    canvas.drawCircle(Offset(w * 0.58, h * 0.12), w * 0.06, combPaint);

    final beakPath = Path()
      ..moveTo(w * 0.7, h * 0.3)
      ..lineTo(w * 0.95, h * 0.34)
      ..lineTo(w * 0.7, h * 0.4)
      ..close();
    canvas.drawPath(beakPath, Paint()..color = const Color(0xFFFF8F00));

    canvas.drawCircle(
      Offset(w * 0.6, h * 0.25),
      w * 0.04,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      Offset(w * 0.62, h * 0.235),
      w * 0.015,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.4, h * 0.25),
      w * 0.04,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      Offset(w * 0.42, h * 0.235),
      w * 0.015,
      Paint()..color = Colors.white,
    );

    decorate(canvas, w, h);

    if (_hitFlash > 0) {
      final intensity = (_hitFlash / 0.14).clamp(0.0, 1.0);
      final overlayPaint = Paint()
        ..color = Colors.white.withValues(alpha: intensity * 0.65)
        ..blendMode = BlendMode.srcATop;
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), overlayPaint);
    }
  }

  void decorate(Canvas canvas, double w, double h) {}
}
