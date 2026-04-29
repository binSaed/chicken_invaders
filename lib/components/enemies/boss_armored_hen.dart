import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/level.dart';
import 'boss_chicken.dart';

class BossArmoredHen extends BossChicken {
  BossArmoredHen({
    required super.position,
    required super.maxHp,
    super.random,
    super.onDefeated,
  }) : super(
          bossKind: BossKind.armoredHen,
          color: const Color(0xFFB0BEC5),
        );

  @override
  int get patternCount => 3;

  @override
  double attackCadenceSeconds(int patternIndex) {
    switch (patternIndex) {
      case 0:
        return 0.9;
      case 1:
        return 0.6;
      default:
        return 1.4;
    }
  }

  @override
  double patternDurationSeconds(int patternIndex) {
    switch (patternIndex) {
      case 0:
        return 3;
      case 1:
        return 2;
      default:
        return 2.5;
    }
  }

  @override
  void executeAttack(int patternIndex) {
    switch (patternIndex) {
      case 0:
        spawnEgg(Vector2(position.x - 16, position.y + size.y / 2));
        spawnEgg(Vector2(position.x + 16, position.y + size.y / 2));
        break;
      case 1:
        spawnEgg(Vector2(position.x, position.y + size.y / 2));
        break;
      default:
        for (final dx in [-20.0, -10.0, 0.0, 10.0, 20.0]) {
          spawnEgg(Vector2(position.x + dx, position.y + size.y / 2));
        }
        break;
    }
  }

  @override
  void decorate(Canvas canvas, double w, double h) {
    final platePaint = Paint()..color = const Color(0xFF455A64);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.5, w * 0.64, h * 0.16),
        const Radius.circular(4),
      ),
      platePaint,
    );
    final boltPaint = Paint()..color = const Color(0xFFCFD8DC);
    for (final cx in [0.25, 0.4, 0.55, 0.7]) {
      canvas.drawCircle(Offset(w * cx, h * 0.58), 1.6, boltPaint);
    }
    final helmetPath = Path()
      ..moveTo(w * 0.3, h * 0.18)
      ..quadraticBezierTo(w * 0.5, h * 0.0, w * 0.7, h * 0.18)
      ..lineTo(w * 0.65, h * 0.22)
      ..quadraticBezierTo(w * 0.5, h * 0.1, w * 0.35, h * 0.22)
      ..close();
    canvas.drawPath(helmetPath, Paint()..color = const Color(0xFF37474F));
  }
}
