import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/level.dart';
import 'boss_chicken.dart';

class BossMothership extends BossChicken {
  BossMothership({
    required super.position,
    required super.maxHp,
    super.random,
    super.onDefeated,
  }) : super(
          bossKind: BossKind.mothership,
          color: const Color(0xFFCE93D8),
        );

  @override
  int get patternCount => 3;

  @override
  double attackCadenceSeconds(int patternIndex) {
    switch (patternIndex) {
      case 0:
        return 0.6;
      case 1:
        return 0.35;
      default:
        return 1.2;
    }
  }

  @override
  double patternDurationSeconds(int patternIndex) {
    switch (patternIndex) {
      case 0:
        return 2.5;
      case 1:
        return 1.8;
      default:
        return 3;
    }
  }

  @override
  void executeAttack(int patternIndex) {
    switch (patternIndex) {
      case 0:
        spawnEgg(Vector2(position.x, position.y + size.y / 2));
        break;
      case 1:
        for (final dx in [-22.0, -7.0, 7.0, 22.0]) {
          spawnEgg(Vector2(position.x + dx, position.y + size.y / 2));
        }
        break;
      default:
        for (final dx in [-30.0, -15.0, 0.0, 15.0, 30.0]) {
          spawnEgg(Vector2(position.x + dx, position.y + size.y / 2));
        }
        break;
    }
  }

  @override
  void decorate(Canvas canvas, double w, double h) {
    final ringPaint = Paint()
      ..color = const Color(0xFF7E57C2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.78),
        width: w * 1.05,
        height: h * 0.22,
      ),
      ringPaint,
    );
    final domePaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFE1BEE7), Color(0xFF6A1B9A)],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.4),
        radius: w * 0.3,
      ));
    canvas.drawCircle(Offset(w * 0.5, h * 0.42), w * 0.16, domePaint);
    final glowPaint = Paint()
      ..color = const Color(0xFFFFEB3B).withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    for (final cx in [0.2, 0.4, 0.6, 0.8]) {
      canvas.drawCircle(Offset(w * cx, h * 0.78), 2.4, glowPaint);
    }
  }
}
