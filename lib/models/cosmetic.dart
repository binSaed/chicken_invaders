import 'package:flutter/material.dart';

import '../game/game_config.dart';

enum CosmeticSlot { ship, bullet }

enum CosmeticKind {
  shipDefault,
  shipRed,
  shipGold,
  shipAlien,
  bulletDefault,
  bulletBlue,
  bulletGreen,
}

class CosmeticSpec {
  const CosmeticSpec({
    required this.kind,
    required this.slot,
    required this.name,
    required this.color,
    this.cost = GameConfig.cosmeticPrice,
    this.defaultUnlocked = false,
  });

  final CosmeticKind kind;
  final CosmeticSlot slot;
  final String name;
  final Color color;
  final int cost;
  final bool defaultUnlocked;

  int effectiveCost() => defaultUnlocked ? 0 : cost;
}

const Map<CosmeticKind, CosmeticSpec> kCosmetics =
    <CosmeticKind, CosmeticSpec>{
  CosmeticKind.shipDefault: CosmeticSpec(
    kind: CosmeticKind.shipDefault,
    slot: CosmeticSlot.ship,
    name: 'Default Ship',
    color: Color(0xFF4FC3F7),
    cost: 0,
    defaultUnlocked: true,
  ),
  CosmeticKind.shipRed: CosmeticSpec(
    kind: CosmeticKind.shipRed,
    slot: CosmeticSlot.ship,
    name: 'Red Ship',
    color: Color(0xFFFF5252),
  ),
  CosmeticKind.shipGold: CosmeticSpec(
    kind: CosmeticKind.shipGold,
    slot: CosmeticSlot.ship,
    name: 'Gold Ship',
    color: Color(0xFFFFD54F),
  ),
  CosmeticKind.shipAlien: CosmeticSpec(
    kind: CosmeticKind.shipAlien,
    slot: CosmeticSlot.ship,
    name: 'Alien Ship',
    color: Color(0xFF66BB6A),
  ),
  CosmeticKind.bulletDefault: CosmeticSpec(
    kind: CosmeticKind.bulletDefault,
    slot: CosmeticSlot.bullet,
    name: 'White Bullet',
    color: Color(0xFFFFEB3B),
    cost: 0,
    defaultUnlocked: true,
  ),
  CosmeticKind.bulletBlue: CosmeticSpec(
    kind: CosmeticKind.bulletBlue,
    slot: CosmeticSlot.bullet,
    name: 'Blue Bullet',
    color: Color(0xFF40C4FF),
  ),
  CosmeticKind.bulletGreen: CosmeticSpec(
    kind: CosmeticKind.bulletGreen,
    slot: CosmeticSlot.bullet,
    name: 'Green Bullet',
    color: Color(0xFF69F0AE),
  ),
};

String cosmeticKindToString(CosmeticKind kind) {
  switch (kind) {
    case CosmeticKind.shipDefault:
      return 'ship_default';
    case CosmeticKind.shipRed:
      return 'ship_red';
    case CosmeticKind.shipGold:
      return 'ship_gold';
    case CosmeticKind.shipAlien:
      return 'ship_alien';
    case CosmeticKind.bulletDefault:
      return 'bullet_default';
    case CosmeticKind.bulletBlue:
      return 'bullet_blue';
    case CosmeticKind.bulletGreen:
      return 'bullet_green';
  }
}

CosmeticKind cosmeticKindFromString(String value) {
  switch (value) {
    case 'ship_red':
      return CosmeticKind.shipRed;
    case 'ship_gold':
      return CosmeticKind.shipGold;
    case 'ship_alien':
      return CosmeticKind.shipAlien;
    case 'bullet_blue':
      return CosmeticKind.bulletBlue;
    case 'bullet_green':
      return CosmeticKind.bulletGreen;
    case 'bullet_default':
      return CosmeticKind.bulletDefault;
    case 'ship_default':
    default:
      return CosmeticKind.shipDefault;
  }
}

String cosmeticSlotToString(CosmeticSlot slot) {
  switch (slot) {
    case CosmeticSlot.ship:
      return 'ship';
    case CosmeticSlot.bullet:
      return 'bullet';
  }
}

CosmeticSlot cosmeticSlotFromString(String value) {
  switch (value) {
    case 'bullet':
      return CosmeticSlot.bullet;
    case 'ship':
    default:
      return CosmeticSlot.ship;
  }
}

CosmeticKind defaultEquippedFor(CosmeticSlot slot) {
  switch (slot) {
    case CosmeticSlot.ship:
      return CosmeticKind.shipDefault;
    case CosmeticSlot.bullet:
      return CosmeticKind.bulletDefault;
  }
}
