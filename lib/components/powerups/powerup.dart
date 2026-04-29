import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../game/game_config.dart';
import '../../utils/constants.dart';
import '../player/player_ship.dart';
import 'powerup_types.dart';

class Powerup extends PositionComponent with CollisionCallbacks {
  Powerup({
    required Vector2 position,
    required this.spec,
    this.onPickup,
    double speed = GameConfig.powerupSpeed,
  })  : _velocity = Vector2(0, speed),
        super(
          position: position,
          size: Vector2.all(GameConfig.powerupSize),
          anchor: Anchor.center,
          priority: 1,
        );

  final PowerupSpec spec;
  final Vector2 _velocity;
  void Function(Powerup powerup)? onPickup;
  bool _picked = false;
  double _time = 0;

  bool get picked => _picked;

  @override
  Future<void> onLoad() async {
    add(
      CircleHitbox(
        radius: size.x / 2,
        position: size / 2,
        anchor: Anchor.center,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    position += _velocity * dt;
    if (position.y > GameConstants.worldHeight + size.y) {
      removeFromParent();
    }
  }

  void _consume() {
    if (_picked) return;
    _picked = true;
    onPickup?.call(this);
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;
    final pulse = math.sin(_time * 5) * 0.08 + 0.92;
    final wobble = math.sin(_time * 3) * 0.04;

    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(wobble);
    canvas.translate(-w / 2, -h / 2);

    final glowPaint = Paint()
      ..color = spec.color.withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(
      Offset(w / 2, h / 2),
      w * 0.65 * pulse,
      glowPaint,
    );

    final boxRect = Rect.fromLTWH(0, h * 0.18, w, h * 0.82);
    final boxLight = Color.lerp(spec.color, Colors.white, 0.45) ?? spec.color;
    final boxShadow = Color.lerp(spec.color, Colors.black, 0.35) ?? spec.color;
    final boxPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [boxLight, spec.color, boxShadow],
      ).createShader(boxRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(3)),
      boxPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1, h * 0.22, w * 0.32, h * 0.12),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );

    final ribbonPaint = Paint()..color = const Color(0xFFFFEB3B);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.42, h * 0.18, w * 0.16, h * 0.82),
      ribbonPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.5, w, h * 0.13),
      ribbonPaint,
    );

    final bowPaint = Paint()..color = const Color(0xFFFFC107);
    final bowShadow = Paint()..color = const Color(0xFFFF8F00);
    final leftBow = Rect.fromLTWH(w * 0.05, 0, w * 0.4, h * 0.26);
    final rightBow = Rect.fromLTWH(w * 0.55, 0, w * 0.4, h * 0.26);
    canvas.drawOval(leftBow, bowShadow);
    canvas.drawOval(rightBow, bowShadow);
    canvas.drawOval(
      leftBow.deflate(1.2),
      bowPaint,
    );
    canvas.drawOval(
      rightBow.deflate(1.2),
      bowPaint,
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.16),
      w * 0.1,
      Paint()..color = const Color(0xFFE53935),
    );
    canvas.drawCircle(
      Offset(w * 0.47, h * 0.13),
      w * 0.04,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );

    _drawIcon(canvas, w, h);

    final sparkPaint = Paint()..color = Colors.white;
    final sparklePos = Offset(
      w / 2 + math.cos(_time * 2.4) * w * 0.55,
      h / 2 + math.sin(_time * 2.4) * h * 0.55,
    );
    canvas.drawCircle(sparklePos, 1.4, sparkPaint);

    canvas.restore();
  }

  void _drawIcon(Canvas canvas, double w, double h) {
    final iconCenter = Offset(w / 2, h * 0.7);
    final iconColor = Colors.white;
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35);
    switch (spec.kind) {
      case PowerupKind.rapidFire:
        _drawLightning(canvas, iconCenter, w, shadowPaint, iconColor);
        break;
      case PowerupKind.multiShot:
        _drawTripleArrow(canvas, iconCenter, w, shadowPaint, iconColor);
        break;
      case PowerupKind.bomb:
        _drawBomb(canvas, iconCenter, w, shadowPaint);
        break;
      case PowerupKind.extraLife:
        _drawHeart(canvas, iconCenter, w, shadowPaint, iconColor);
        break;
    }
  }

  void _drawLightning(
    Canvas canvas,
    Offset c,
    double w,
    Paint shadow,
    Color fill,
  ) {
    final s = w * 0.32;
    final path = Path()
      ..moveTo(c.dx + s * 0.05, c.dy - s)
      ..lineTo(c.dx - s * 0.6, c.dy + s * 0.1)
      ..lineTo(c.dx - s * 0.05, c.dy + s * 0.1)
      ..lineTo(c.dx - s * 0.4, c.dy + s)
      ..lineTo(c.dx + s * 0.55, c.dy - s * 0.1)
      ..lineTo(c.dx + s * 0.05, c.dy - s * 0.1)
      ..lineTo(c.dx + s * 0.5, c.dy - s)
      ..close();
    canvas.drawPath(path.shift(const Offset(0.6, 0.6)), shadow);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFEE58)],
        ).createShader(path.getBounds()),
    );
  }

  void _drawTripleArrow(
    Canvas canvas,
    Offset c,
    double w,
    Paint shadow,
    Color fill,
  ) {
    final s = w * 0.18;
    void arrow(Offset center) {
      final path = Path()
        ..moveTo(center.dx, center.dy - s)
        ..lineTo(center.dx + s * 0.7, center.dy + s * 0.3)
        ..lineTo(center.dx + s * 0.25, center.dy + s * 0.2)
        ..lineTo(center.dx + s * 0.25, center.dy + s * 0.8)
        ..lineTo(center.dx - s * 0.25, center.dy + s * 0.8)
        ..lineTo(center.dx - s * 0.25, center.dy + s * 0.2)
        ..lineTo(center.dx - s * 0.7, center.dy + s * 0.3)
        ..close();
      canvas.drawPath(path.shift(const Offset(0.6, 0.6)), shadow);
      canvas.drawPath(path, Paint()..color = fill);
    }

    arrow(c.translate(-s * 1.0, 0));
    arrow(c);
    arrow(c.translate(s * 1.0, 0));
  }

  void _drawBomb(Canvas canvas, Offset c, double w, Paint shadow) {
    final r = w * 0.22;
    canvas.drawCircle(
      c.translate(0.6, 0.6),
      r,
      shadow,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.4),
          colors: [Color(0xFF616161), Color(0xFF000000)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final fusePath = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.6, c.dy - r * 1.4, c.dx + r * 0.5, c.dy - r * 1.8);
    canvas.drawPath(
      fusePath,
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset(c.dx + r * 0.5, c.dy - r * 1.8),
      2.4,
      Paint()..color = const Color(0xFFFF6F00),
    );
    canvas.drawCircle(
      Offset(c.dx + r * 0.5, c.dy - r * 1.8),
      1.2,
      Paint()..color = const Color(0xFFFFEE58),
    );
  }

  void _drawHeart(
    Canvas canvas,
    Offset c,
    double w,
    Paint shadow,
    Color fill,
  ) {
    final s = w * 0.22;
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.85)
      ..cubicTo(
        c.dx - s * 1.4,
        c.dy - s * 0.2,
        c.dx - s * 0.6,
        c.dy - s * 1.1,
        c.dx,
        c.dy - s * 0.3,
      )
      ..cubicTo(
        c.dx + s * 0.6,
        c.dy - s * 1.1,
        c.dx + s * 1.4,
        c.dy - s * 0.2,
        c.dx,
        c.dy + s * 0.85,
      )
      ..close();
    canvas.drawPath(path.shift(const Offset(0.8, 0.8)), shadow);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFF8A80), Color(0xFFD32F2F)],
        ).createShader(path.getBounds()),
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is PlayerShip) {
      _consume();
    }
  }
}
