import 'dart:math' as math;

import 'package:flame/components.dart';

import '../../game/game_config.dart';
import '../../utils/constants.dart';
import 'chicken.dart';

class ChickenFormation extends PositionComponent {
  ChickenFormation({
    required this.speed,
    this.padding = GameConfig.formationEdgePadding,
    this.stepDown = GameConfig.formationStepDown,
    this.stepDownDuration = 0.25,
  })  : _direction = 1,
        super(priority: 1);

  double speed;
  final double padding;
  final double stepDown;
  final double stepDownDuration;

  int _direction;
  bool _pendingStepDown = false;
  double _stepDownRemaining = 0;

  int get direction => _direction;
  bool get pendingStepDown => _pendingStepDown;
  bool get isSteppingDown => _stepDownRemaining > 0;

  Iterable<Chicken> get aliveChickren =>
      children.whereType<Chicken>().where((c) => !c.dead);

  @override
  void update(double dt) {
    super.update(dt);
    final alive = aliveChickren.toList();
    if (alive.isEmpty) return;

    if (_stepDownRemaining > 0) {
      _applyStepDown(alive, dt);
      return;
    }

    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    for (final c in alive) {
      final left = c.position.x - c.size.x / 2;
      final right = c.position.x + c.size.x / 2;
      if (left < minX) minX = left;
      if (right > maxX) maxX = right;
    }

    final dx = _direction * speed * dt;
    var hitEdge = false;
    if (_direction > 0 && maxX + dx > GameConstants.worldWidth - padding) {
      hitEdge = true;
    } else if (_direction < 0 && minX + dx < padding) {
      hitEdge = true;
    }

    if (hitEdge) {
      _direction = -_direction;
      _pendingStepDown = true;
      _stepDownRemaining = stepDownDuration;
      _applyStepDown(alive, dt);
    } else {
      _pendingStepDown = false;
      for (final c in alive) {
        c.position.x += dx;
      }
    }
  }

  void _applyStepDown(List<Chicken> alive, double dt) {
    final stepSpeed = stepDown / stepDownDuration;
    final advance = math.min(_stepDownRemaining, dt);
    final dy = advance * stepSpeed;
    _stepDownRemaining -= dt;
    if (_stepDownRemaining < 0) _stepDownRemaining = 0;
    for (final c in alive) {
      c.position.y += dy;
    }
  }

  void addChicken(Chicken chicken) {
    add(chicken);
  }

  bool get isCleared => aliveChickren.isEmpty;
}
