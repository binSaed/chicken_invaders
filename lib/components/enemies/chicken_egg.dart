import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../game/game_config.dart';
import '../../utils/constants.dart';
import '../player/player_ship.dart';

class ChickenEgg extends PositionComponent with CollisionCallbacks {
  ChickenEgg({
    required Vector2 position,
    double speed = GameConfig.eggSpeed,
  })  : _velocity = Vector2(0, speed),
        super(
          position: position,
          size: Vector2(GameConfig.eggWidth, GameConfig.eggHeight),
          anchor: Anchor.center,
          priority: 1,
        );

  final Vector2 _velocity;
  bool _consumed = false;

  bool get consumed => _consumed;

  @override
  Future<void> onLoad() async {
    add(
      CircleHitbox(
        radius: size.x * 0.5,
        position: size / 2,
        anchor: Anchor.center,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += _velocity * dt;
    if (position.y > GameConstants.worldHeight + size.y) {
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

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
    canvas.drawOval(
      Rect.fromLTWH(w * 0.05, h * 0.05, w * 0.9, h),
      shadowPaint,
    );

    final shellPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.4, -0.5),
        colors: [Color(0xFFFFFFFF), Color(0xFFFFE082), Color(0xFFFFB300)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawOval(Rect.fromLTWH(0, 0, w, h), shellPaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7);
    canvas.drawOval(
      Rect.fromLTWH(w * 0.2, h * 0.1, w * 0.35, h * 0.4),
      highlightPaint,
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_consumed) return;
    if (other is PlayerShip && !other.isInvulnerable) {
      consume();
    }
  }
}
