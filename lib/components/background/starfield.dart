import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../utils/constants.dart';

class _Star extends PositionComponent {
  _Star({
    required Vector2 position,
    required this.speed,
    required this.size_,
    required this.color,
  }) : super(position: position, anchor: Anchor.center, priority: -9);

  final double speed;
  final double size_;
  final Color color;
  late final Paint _paint = Paint()..color = color;

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(Offset.zero, size_, _paint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += speed * dt;
    if (position.y > GameConstants.worldHeight + size_) {
      position.y = -size_;
      position.x = math.Random().nextDouble() * GameConstants.worldWidth;
    }
  }
}

class Starfield extends Component {
  Starfield({math.Random? random}) : _random = random ?? math.Random(42);

  final math.Random _random;

  final List<_StarLayerSpec> _layers = const [
    _StarLayerSpec(count: 30, speed: 20, size: 1, color: Color(0xFF7E7E7E)),
    _StarLayerSpec(count: 20, speed: 40, size: 1.6, color: Color(0xFFB0B0B0)),
    _StarLayerSpec(count: 10, speed: 80, size: 2.4, color: Color(0xFFFFFFFF)),
  ];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    for (final layer in _layers) {
      for (var i = 0; i < layer.count; i++) {
        add(_Star(
          position: Vector2(
            _random.nextDouble() * GameConstants.worldWidth,
            _random.nextDouble() * GameConstants.worldHeight,
          ),
          speed: layer.speed,
          size_: layer.size,
          color: layer.color,
        ));
      }
    }
  }
}

class _StarLayerSpec {
  const _StarLayerSpec({
    required this.count,
    required this.speed,
    required this.size,
    required this.color,
  });

  final int count;
  final double speed;
  final double size;
  final Color color;
}
