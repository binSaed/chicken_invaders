import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/level.dart';
import 'boss_chicken.dart';

class BossGiantChicken extends BossChicken {
  BossGiantChicken({
    required super.position,
    required super.maxHp,
    super.random,
    super.onDefeated,
  }) : super(
          bossKind: BossKind.giantChicken,
          color: const Color(0xFFFFB74D),
        );

  @override
  int get patternCount => 2;

  @override
  double attackCadenceSeconds(int patternIndex) =>
      patternIndex == 0 ? 1.2 : 0.5;

  @override
  double patternDurationSeconds(int patternIndex) =>
      patternIndex == 0 ? 3.5 : 2.5;

  @override
  void executeAttack(int patternIndex) {
    if (patternIndex == 0) {
      spawnEgg(Vector2(position.x, position.y + size.y / 2));
    } else {
      for (final dx in [-12.0, 0.0, 12.0]) {
        spawnEgg(Vector2(position.x + dx, position.y + size.y / 2));
      }
    }
  }

  @override
  void decorate(Canvas canvas, double w, double h) {
    final glintPaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    canvas.drawCircle(Offset(w * 0.3, h * 0.45), w * 0.06, glintPaint);
    final crownPaint = Paint()..color = const Color(0xFFFFC400);
    final crownPath = Path()
      ..moveTo(w * 0.32, h * 0.18)
      ..lineTo(w * 0.4, h * 0.04)
      ..lineTo(w * 0.5, h * 0.16)
      ..lineTo(w * 0.6, h * 0.04)
      ..lineTo(w * 0.68, h * 0.18)
      ..close();
    canvas.drawPath(crownPath, crownPaint);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.32, h * 0.16, w * 0.36, h * 0.04),
      crownPaint,
    );
  }
}
