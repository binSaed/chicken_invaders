import 'dart:async';

import '../models/cosmetic.dart';
import '../models/upgrade.dart';
import 'storage_service.dart';

class EconomyService {
  EconomyService(this._storage);

  final StorageService _storage;

  int get coins => _storage.getCoins();

  Future<void> earn(int amount) async {
    if (amount <= 0) return;
    await _storage.setCoins(coins + amount);
  }

  Future<void> _spend(int amount) async {
    final next = (coins - amount).clamp(0, 1 << 31);
    await _storage.setCoins(next);
  }

  bool canAfford(int cost) => coins >= cost;

  int upgradeTier(UpgradeKind kind) {
    final map = _storage.getUpgradesOwned();
    final raw = map[upgradeKindToString(kind)] ?? 1;
    return raw.clamp(1, 5);
  }

  Future<bool> buyUpgrade(UpgradeKind kind) async {
    final tier = upgradeTier(kind);
    if (tier >= 5) return false;
    final cost = costForTier(tier + 1);
    if (!canAfford(cost)) return false;
    await _spend(cost);
    final map = _storage.getUpgradesOwned();
    map[upgradeKindToString(kind)] = tier + 1;
    await _storage.setUpgradesOwned(map);
    return true;
  }

  Set<CosmeticKind> ownedCosmetics() {
    final raw = _storage.getCosmeticsOwned();
    final owned = <CosmeticKind>{};
    for (final id in raw) {
      owned.add(cosmeticKindFromString(id));
    }
    for (final spec in kCosmetics.values) {
      if (spec.defaultUnlocked) owned.add(spec.kind);
    }
    return owned;
  }

  bool isOwned(CosmeticKind kind) => ownedCosmetics().contains(kind);

  Future<bool> buyCosmetic(CosmeticKind kind) async {
    if (isOwned(kind)) return false;
    final spec = kCosmetics[kind];
    if (spec == null) return false;
    final cost = spec.effectiveCost();
    if (!canAfford(cost)) return false;
    await _spend(cost);
    final owned = _storage.getCosmeticsOwned();
    owned.add(cosmeticKindToString(kind));
    await _storage.setCosmeticsOwned(owned);
    return true;
  }

  Future<void> equip(CosmeticSlot slot, CosmeticKind kind) async {
    if (!isOwned(kind)) return;
    final spec = kCosmetics[kind];
    if (spec == null || spec.slot != slot) return;
    final map = _storage.getEquippedCosmetics();
    map[cosmeticSlotToString(slot)] = cosmeticKindToString(kind);
    await _storage.setEquippedCosmetics(map);
  }

  CosmeticKind equipped(CosmeticSlot slot) {
    final map = _storage.getEquippedCosmetics();
    final raw = map[cosmeticSlotToString(slot)];
    if (raw == null) return defaultEquippedFor(slot);
    return cosmeticKindFromString(raw);
  }

  int maxLivesBonus() => maxLivesBonusForTier(upgradeTier(UpgradeKind.maxLives));

  double fireCooldownMultiplier() {
    final tier = upgradeTier(UpgradeKind.fireRate);
    return 1 - (tier - 1) * 0.125;
  }

  int damageBonus() {
    final tier = upgradeTier(UpgradeKind.damage);
    return tier >= 5 ? 1 : 0;
  }

  double moveSpeedMultiplier() {
    final tier = upgradeTier(UpgradeKind.moveSpeed);
    return 1 + (tier - 1) * 0.075;
  }
}
