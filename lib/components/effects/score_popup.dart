import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

class ScorePopup extends TextComponent {
  ScorePopup({
    required Vector2 position,
    required int amount,
    Color color = const Color(0xFFFFEB3B),
  }) : super(
          position: position,
          text: '+$amount',
          anchor: Anchor.center,
          priority: 5,
          textRenderer: TextPaint(
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(MoveByEffect(
      Vector2(0, -28),
      EffectController(duration: 0.6, curve: Curves.easeOut),
    ));
    add(RemoveEffect(delay: 0.6));
  }
}
