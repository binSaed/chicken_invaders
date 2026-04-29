import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/particles.dart';

class Explosion extends ParticleSystemComponent {
  Explosion({
    required Vector2 position,
    int particleCount = 14,
    double radius = 20,
    Color color = const Color(0xFFFFC107),
    math.Random? random,
  })  : super(
          position: position.clone(),
          particle: Particle.generate(
            count: particleCount,
            lifespan: 0.45,
            generator: (i) {
              final rng = random ?? math.Random();
              final angle = rng.nextDouble() * math.pi * 2;
              final speed = 40 + rng.nextDouble() * 110;
              final velocity = Vector2(
                math.cos(angle) * speed,
                math.sin(angle) * speed,
              );
              return AcceleratedParticle(
                acceleration: Vector2(0, 60),
                speed: velocity,
                child: ComputedParticle(
                  renderer: (canvas, particle) {
                    final paint = Paint()
                      ..color = color.withValues(
                        alpha: 1 - particle.progress,
                      );
                    canvas.drawCircle(
                      Offset.zero,
                      radius * (1 - particle.progress) * 0.25 + 1,
                      paint,
                    );
                  },
                ),
              );
            },
          ),
        );
}
