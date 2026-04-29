import 'package:flutter/material.dart';

enum PowerupKind { rapidFire, multiShot, bomb, extraLife }

class PowerupSpec {
  const PowerupSpec({
    required this.kind,
    required this.label,
    required this.color,
    required this.duration,
  });

  final PowerupKind kind;
  final String label;
  final Color color;
  final double duration;

  static const PowerupSpec rapidFire = PowerupSpec(
    kind: PowerupKind.rapidFire,
    label: 'R',
    color: Color(0xFFE040FB),
    duration: 10,
  );

  static const PowerupSpec multiShot = PowerupSpec(
    kind: PowerupKind.multiShot,
    label: 'M',
    color: Color(0xFF40C4FF),
    duration: 10,
  );

  static const PowerupSpec bomb = PowerupSpec(
    kind: PowerupKind.bomb,
    label: 'B',
    color: Color(0xFFFF5252),
    duration: 0,
  );

  static const PowerupSpec extraLife = PowerupSpec(
    kind: PowerupKind.extraLife,
    label: 'L',
    color: Color(0xFF69F0AE),
    duration: 0,
  );
}

PowerupSpec specForKind(PowerupKind kind) {
  switch (kind) {
    case PowerupKind.rapidFire:
      return PowerupSpec.rapidFire;
    case PowerupKind.multiShot:
      return PowerupSpec.multiShot;
    case PowerupKind.bomb:
      return PowerupSpec.bomb;
    case PowerupKind.extraLife:
      return PowerupSpec.extraLife;
  }
}
