import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../game/game_config.dart';
import '../../utils/constants.dart';
import '../enemies/boss_chicken.dart';
import '../enemies/chicken.dart';

class PlayerBullet extends PositionComponent with CollisionCallbacks {
  PlayerBullet({
    required Vector2 position,
    Vector2? velocity,
    this.damage = 1,
    this.color = const Color(0xFFFFEB3B),
  })  : _velocity = velocity ?? Vector2(0, -GameConfig.bulletSpeed),
        super(
          position: position,
          size: Vector2(GameConfig.bulletWidth, GameConfig.bulletHeight),
          anchor: Anchor.center,
          priority: 2,
        );

  final Vector2 _velocity;
  final int damage;
  final Color color;
  bool _consumed = false;

  bool get consumed => _consumed;

  @override
  Future<void> onLoad() async {
    add(
      RectangleHitbox(
        size: size * 0.9,
        position: size / 2,
        anchor: Anchor.center,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += _velocity * dt;
    if (position.y + size.y < 0 ||
        position.y > GameConstants.worldHeight + size.y ||
        position.x + size.x < 0 ||
        position.x > GameConstants.worldWidth + size.x) {
      removeFromParent();
    }
  }

  void consume() {
    if (_consumed) return;
    _consumed = true;
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.8, -h * 0.1, w * 2.6, h * 1.2),
        Radius.circular(w),
      ),
      glowPaint,
    );

    final corePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white,
          color,
          color.withValues(alpha: 0.6),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(2),
      ),
      corePaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(w * 0.35, 0, w * 0.3, h),
      Paint()..color = Colors.white,
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_consumed) return;
    if (other is Chicken && !other.dead) {
      other.takeDamage(damage);
      consume();
    } else if (other is BossChicken && !other.dead) {
      final hitPoint = intersectionPoints.isNotEmpty
          ? intersectionPoints.first
          : position.clone();
      other.takeDamage(damage.toDouble(), hitPoint: hitPoint);
      consume();
    }
  }
}
