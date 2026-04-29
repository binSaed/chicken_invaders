import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/particles.dart';

class HitSpark extends ParticleSystemComponent {
  HitSpark({
    required Vector2 position,
    int particleCount = 8,
    double radius = 12,
    Color color = const Color(0xFFFFEB3B),
    math.Random? random,
  }) : super(
          position: position.clone(),
          priority: 6,
          particle: Particle.generate(
            count: particleCount,
            lifespan: 0.25,
            generator: (i) {
              final rng = random ?? math.Random();
              final angle = rng.nextDouble() * math.pi * 2;
              final speed = 80 + rng.nextDouble() * 140;
              final velocity = Vector2(
                math.cos(angle) * speed,
                math.sin(angle) * speed,
              );
              return AcceleratedParticle(
                acceleration: Vector2.zero(),
                speed: velocity,
                child: ComputedParticle(
                  renderer: (canvas, particle) {
                    final t = particle.progress;
                    final paint = Paint()
                      ..color = Color.lerp(
                            const Color(0xFFFFFFFF),
                            color,
                            t,
                          )?.withValues(alpha: 1 - t) ??
                          color;
                    canvas.drawCircle(
                      Offset.zero,
                      radius * (1 - t) * 0.35 + 1.4,
                      paint,
                    );
                  },
                ),
              );
            },
          ),
        );

  factory HitSpark.flash({
    required Vector2 position,
    Color color = const Color(0xFFFFFFFF),
  }) {
    return HitSpark(
      position: position,
      particleCount: 6,
      radius: 8,
      color: color,
    );
  }
}
