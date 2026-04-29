import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/level.dart';
import '../../utils/constants.dart';

class ThemedBackground extends PositionComponent {
  ThemedBackground({this.theme = LevelTheme.pasture, math.Random? random})
      : _random = random ?? math.Random(0xBEEF),
        super(
          size: Vector2(GameConstants.worldWidth, GameConstants.worldHeight),
          priority: -10,
        );

  LevelTheme theme;
  final math.Random _random;

  late List<_Cloud> _clouds = _generateClouds();
  late List<_Hill> _hills = _generateHills();

  void applyTheme(LevelTheme newTheme) {
    if (theme == newTheme) return;
    theme = newTheme;
    _clouds = _generateClouds();
    _hills = _generateHills();
  }

  List<_Cloud> _generateClouds() {
    return List<_Cloud>.generate(8, (i) {
      return _Cloud(
        x: _random.nextDouble() * GameConstants.worldWidth,
        y: 50 + _random.nextDouble() * 200,
        scale: 0.6 + _random.nextDouble() * 0.7,
        speed: 5 + _random.nextDouble() * 14,
      );
    });
  }

  List<_Hill> _generateHills() {
    return [
      _Hill(centerX: 60, baseY: 480, radius: 130),
      _Hill(centerX: 220, baseY: 510, radius: 160),
      _Hill(centerX: 320, baseY: 470, radius: 120),
    ];
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (theme == LevelTheme.space) return;
    for (final cloud in _clouds) {
      cloud.x += cloud.speed * dt;
      if (cloud.x > GameConstants.worldWidth + 60) {
        cloud.x = -60;
        cloud.y = 40 + _random.nextDouble() * 220;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    switch (theme) {
      case LevelTheme.pasture:
        _renderPasture(canvas);
        break;
      case LevelTheme.clouds:
        _renderClouds(canvas);
        break;
      case LevelTheme.space:
        _renderSpace(canvas);
        break;
    }
  }

  void _renderPasture(Canvas canvas) {
    final fullRect = Rect.fromLTWH(0, 0, size.x, size.y);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF4FC3F7), Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, skyPaint);

    final sunPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFFFE082), Color(0x00FFE082)],
      ).createShader(Rect.fromCircle(
        center: const Offset(290, 80),
        radius: 60,
      ));
    canvas.drawCircle(const Offset(290, 80), 60, sunPaint);
    canvas.drawCircle(
      const Offset(290, 80),
      18,
      Paint()..color = const Color(0xFFFFEE58),
    );

    for (final cloud in _clouds) {
      _drawCloud(canvas, cloud, Colors.white);
    }

    for (final hill in _hills) {
      final hillPaint = Paint()..color = const Color(0xFF66BB6A);
      canvas.drawCircle(
        Offset(hill.centerX, hill.baseY),
        hill.radius,
        hillPaint,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, 530, size.x, size.y - 530),
      Paint()..color = const Color(0xFF43A047),
    );
    final stripePaint = Paint()..color = const Color(0xFF388E3C);
    for (var x = 0.0; x < size.x; x += 14) {
      canvas.drawLine(
        Offset(x, 540),
        Offset(x + 4, 555),
        stripePaint..strokeWidth = 1.6,
      );
    }
  }

  void _renderClouds(Canvas canvas) {
    final fullRect = Rect.fromLTWH(0, 0, size.x, size.y);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1565C0), Color(0xFF42A5F5), Color(0xFF90CAF9)],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, skyPaint);

    for (final cloud in _clouds) {
      _drawCloud(canvas, cloud, Colors.white);
    }
    final hazePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0x00FFFFFF),
          Colors.white.withValues(alpha: 0.3),
        ],
      ).createShader(Rect.fromLTWH(0, size.y * 0.7, size.x, size.y * 0.3));
    canvas.drawRect(
      Rect.fromLTWH(0, size.y * 0.7, size.x, size.y * 0.3),
      hazePaint,
    );
  }

  void _renderSpace(Canvas canvas) {
    final fullRect = Rect.fromLTWH(0, 0, size.x, size.y);
    final spacePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.2, -0.4),
        radius: 1.4,
        colors: [Color(0xFF4527A0), Color(0xFF1A0033), Color(0xFF000010)],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, spacePaint);

    final nebulaPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFAB47BC), Color(0x00AB47BC)],
      ).createShader(Rect.fromCircle(
        center: const Offset(80, 200),
        radius: 160,
      ));
    canvas.drawCircle(const Offset(80, 200), 160, nebulaPaint);

    final nebulaPaint2 = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF26C6DA), Color(0x0026C6DA)],
      ).createShader(Rect.fromCircle(
        center: const Offset(280, 460),
        radius: 200,
      ));
    canvas.drawCircle(const Offset(280, 460), 200, nebulaPaint2);

    final planetPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.4, -0.4),
        colors: [Color(0xFFFFAB91), Color(0xFF6A1B9A)],
      ).createShader(Rect.fromCircle(
        center: const Offset(310, 540),
        radius: 30,
      ));
    canvas.drawCircle(const Offset(310, 540), 30, planetPaint);
  }

  void _drawCloud(Canvas canvas, _Cloud cloud, Color color) {
    final paint = Paint()..color = color.withValues(alpha: 0.9);
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final base = Offset(cloud.x, cloud.y);
    final puffs = [
      [-26.0, 0.0, 18.0],
      [-12.0, -10.0, 16.0],
      [6.0, -12.0, 18.0],
      [22.0, -2.0, 16.0],
      [-2.0, 4.0, 20.0],
    ];
    for (final puff in puffs) {
      final offset = base + Offset(puff[0] * cloud.scale, puff[1] * cloud.scale);
      canvas.drawCircle(offset.translate(2, 4), puff[2] * cloud.scale, shadowPaint);
    }
    for (final puff in puffs) {
      final offset = base + Offset(puff[0] * cloud.scale, puff[1] * cloud.scale);
      canvas.drawCircle(offset, puff[2] * cloud.scale, paint);
    }
  }
}

class _Cloud {
  _Cloud({
    required this.x,
    required this.y,
    required this.scale,
    required this.speed,
  });
  double x;
  double y;
  final double scale;
  final double speed;
}

class _Hill {
  _Hill({required this.centerX, required this.baseY, required this.radius});
  final double centerX;
  final double baseY;
  final double radius;
}
