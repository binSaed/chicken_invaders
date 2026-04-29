import '../game/game_config.dart';

enum UpgradeKind { fireRate, damage, maxLives, moveSpeed }

String upgradeKindToString(UpgradeKind kind) {
  switch (kind) {
    case UpgradeKind.fireRate:
      return 'fire_rate';
    case UpgradeKind.damage:
      return 'damage';
    case UpgradeKind.maxLives:
      return 'max_lives';
    case UpgradeKind.moveSpeed:
      return 'move_speed';
  }
}

UpgradeKind upgradeKindFromString(String value) {
  switch (value) {
    case 'damage':
      return UpgradeKind.damage;
    case 'max_lives':
      return UpgradeKind.maxLives;
    case 'move_speed':
      return UpgradeKind.moveSpeed;
    case 'fire_rate':
    default:
      return UpgradeKind.fireRate;
  }
}

class UpgradeSpec {
  const UpgradeSpec({
    required this.kind,
    required this.name,
    required this.description,
  });

  final UpgradeKind kind;
  final String name;
  final String description;
}

const Map<UpgradeKind, UpgradeSpec> kUpgradeSpecs = <UpgradeKind, UpgradeSpec>{
  UpgradeKind.fireRate: UpgradeSpec(
    kind: UpgradeKind.fireRate,
    name: 'Fire Rate',
    description: 'Faster reload between shots',
  ),
  UpgradeKind.damage: UpgradeSpec(
    kind: UpgradeKind.damage,
    name: 'Damage',
    description: 'Bullets hit harder',
  ),
  UpgradeKind.maxLives: UpgradeSpec(
    kind: UpgradeKind.maxLives,
    name: 'Max Lives',
    description: '+1 / +2 starting lives at higher tiers',
  ),
  UpgradeKind.moveSpeed: UpgradeSpec(
    kind: UpgradeKind.moveSpeed,
    name: 'Move Speed',
    description: 'Ship moves faster',
  ),
};

int costForTier(int tier) {
  if (tier <= 0) return 0;
  if (tier > GameConfig.maxUpgradeTier) return 0;
  return GameConfig.upgradeTierCosts[tier - 1];
}

int totalCostToMaxAll() {
  final perTrack = GameConfig.upgradeTierCosts.fold<int>(0, (a, b) => a + b);
  return perTrack * UpgradeKind.values.length;
}

int maxLivesBonusForTier(int tier) {
  if (tier >= 5) return 2;
  if (tier >= 3) return 1;
  return 0;
}
