import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../game/game_config.dart';
import '../../game/game_state.dart';
import '../../utils/constants.dart';
import '../effects/explosion.dart';
import 'chicken_egg.dart';

class Chicken extends PositionComponent with CollisionCallbacks {
  Chicken({
    required Vector2 position,
    this.hp = 1,
    this.scoreValue = GameConfig.chickenScoreValue,
    this.coinValue = GameConfig.coinPerKill,
    this.eggDropChance = GameConfig.chickenEggDropChance,
    this.powerupDropChance = 0,
    this.color = const Color(0xFFFFFFFF),
    this.bodyColor = const Color(0xFF4FC3F7),
    math.Random? random,
    this.onKilled,
    this.onEggDropped,
  })  : _random = random ?? math.Random(),
        super(
          position: position,
          size: Vector2(GameConfig.chickenWidth, GameConfig.chickenHeight),
          anchor: Anchor.center,
          priority: 1,
        );

  int hp;
  final int scoreValue;
  final int coinValue;
  final double eggDropChance;
  final double powerupDropChance;
  final Color color;
  final Color bodyColor;
  final math.Random _random;
  void Function(Chicken chicken)? onKilled;
  void Function(ChickenEgg egg)? onEggDropped;

  math.Random get random => _random;

  bool _dead = false;
  double _wingTime = 0;

  bool get dead => _dead;

  @override
  Future<void> onLoad() async {
    _wingTime = (position.x * 0.13 + position.y * 0.09) % (math.pi * 2);
    add(
      RectangleHitbox(
        size: size * 0.78,
        position: size / 2,
        anchor: Anchor.center,
      ),
    );
  }

  void takeDamage(int amount) {
    if (_dead) return;
    hp -= amount;
    if (hp <= 0) {
      _dead = true;
      _spawnExplosion();
      onKilled?.call(this);
      removeFromParent();
    }
  }

  void _spawnExplosion() {
    final p = parent;
    if (p == null) return;
    p.add(
      Explosion(
        position: position.clone(),
        color: color,
        random: _random,
      ),
    );
  }

  void rollEggDrop({double extraChance = 0}) {
    if (_dead) return;
    final chance = (eggDropChance + extraChance).clamp(0, 1).toDouble();
    if (_random.nextDouble() >= chance) return;
    final egg = ChickenEgg(position: position.clone());
    parent?.add(egg);
    onEggDropped?.call(egg);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _wingTime += dt * 6;
    if (!_dead && eggDropChance > 0) {
      rollEggDrop();
    }
    if (position.y > GameConstants.worldHeight + size.y) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;
    final wingFlap = (math.sin(_wingTime) * 0.18) - 0.05;

    final feetPaint = Paint()..color = const Color(0xFFFF8F00);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.32, h * 0.93, w * 0.1, h * 0.07),
      feetPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.58, h * 0.93, w * 0.1, h * 0.07),
      feetPaint,
    );

    final bodyHighlight = Color.lerp(bodyColor, Colors.white, 0.55) ?? bodyColor;
    final bodyShadow = Color.lerp(bodyColor, Colors.black, 0.25) ?? bodyColor;

    final bodyRect = Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.84, h * 0.55);
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [bodyHighlight, bodyColor, bodyShadow],
      ).createShader(bodyRect);
    canvas.drawOval(bodyRect, bodyPaint);

    final wingPaint = Paint()..color = Colors.white;
    final wingShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15);
    final leftWing = Rect.fromLTWH(
      -w * 0.04,
      h * 0.46 + wingFlap * h,
      w * 0.42,
      h * 0.32,
    );
    final rightWing = Rect.fromLTWH(
      w * 0.62,
      h * 0.46 + wingFlap * h,
      w * 0.42,
      h * 0.32,
    );
    canvas.drawOval(leftWing.shift(const Offset(0, 1)), wingShadowPaint);
    canvas.drawOval(rightWing.shift(const Offset(0, 1)), wingShadowPaint);
    canvas.drawOval(leftWing, wingPaint);
    canvas.drawOval(rightWing, wingPaint);

    final headPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.5, h * 0.32), w * 0.28, headPaint);

    final combPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawCircle(Offset(w * 0.4, h * 0.1), w * 0.07, combPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.06), w * 0.08, combPaint);
    canvas.drawCircle(Offset(w * 0.6, h * 0.1), w * 0.07, combPaint);

    final beakPath = Path()
      ..moveTo(w * 0.7, h * 0.32)
      ..lineTo(w * 0.95, h * 0.36)
      ..lineTo(w * 0.7, h * 0.42)
      ..close();
    canvas.drawPath(beakPath, Paint()..color = const Color(0xFFFF8F00));

    canvas.drawCircle(
      Offset(w * 0.6, h * 0.27),
      w * 0.045,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      Offset(w * 0.61, h * 0.255),
      w * 0.018,
      Paint()..color = Colors.white,
    );

    final waddlePath = Path()
      ..moveTo(w * 0.65, h * 0.43)
      ..quadraticBezierTo(w * 0.7, h * 0.5, w * 0.62, h * 0.52)
      ..quadraticBezierTo(w * 0.58, h * 0.48, w * 0.6, h * 0.43)
      ..close();
    canvas.drawPath(waddlePath, Paint()..color = const Color(0xFFE53935));
  }
}

extension ChickenStateBridge on GameState {
  void registerChickenScore(Chicken chicken) {
    registerChickenKill(score: chicken.scoreValue);
    earnCoin(chicken.coinValue);
  }
}
