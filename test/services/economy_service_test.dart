import 'package:chicken_invaders/models/cosmetic.dart';
import 'package:chicken_invaders/models/upgrade.dart';
import 'package:chicken_invaders/services/economy_service.dart';
import 'package:chicken_invaders/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('EconomyService', () {
    test('earn increases coin balance', () async {
      final s = await StorageService.create();
      final econ = EconomyService(s);
      await econ.earn(100);
      expect(econ.coins, 100);
    });

    test('buyUpgrade advances tier and decrements coins', () async {
      final s = await StorageService.create();
      await s.setCoins(500);
      final econ = EconomyService(s);
      expect(econ.upgradeTier(UpgradeKind.fireRate), 1);
      expect(await econ.buyUpgrade(UpgradeKind.fireRate), true);
      expect(econ.upgradeTier(UpgradeKind.fireRate), 2);
      expect(econ.coins, 400);
    });

    test('buyUpgrade fails when broke', () async {
      final s = await StorageService.create();
      await s.setCoins(50);
      final econ = EconomyService(s);
      expect(await econ.buyUpgrade(UpgradeKind.fireRate), false);
      expect(econ.upgradeTier(UpgradeKind.fireRate), 1);
    });

    test('buyUpgrade caps at tier 5', () async {
      final s = await StorageService.create();
      await s.setCoins(10000);
      final econ = EconomyService(s);
      for (var i = 0; i < 4; i++) {
        await econ.buyUpgrade(UpgradeKind.damage);
      }
      expect(econ.upgradeTier(UpgradeKind.damage), 5);
      expect(await econ.buyUpgrade(UpgradeKind.damage), false);
    });

    test('buyCosmetic adds to owned set', () async {
      final s = await StorageService.create();
      await s.setCoins(500);
      final econ = EconomyService(s);
      expect(econ.isOwned(CosmeticKind.shipRed), false);
      expect(await econ.buyCosmetic(CosmeticKind.shipRed), true);
      expect(econ.isOwned(CosmeticKind.shipRed), true);
      expect(econ.coins, 0);
    });

    test('equip changes equipped slot only when owned', () async {
      final s = await StorageService.create();
      await s.setCoins(1000);
      final econ = EconomyService(s);
      await econ.buyCosmetic(CosmeticKind.bulletGreen);
      await econ.equip(CosmeticSlot.bullet, CosmeticKind.bulletGreen);
      expect(econ.equipped(CosmeticSlot.bullet), CosmeticKind.bulletGreen);
      // unowned cosmetic does not equip
      await econ.equip(CosmeticSlot.ship, CosmeticKind.shipGold);
      expect(econ.equipped(CosmeticSlot.ship), CosmeticKind.shipDefault);
    });

    test('upgrade tier modifiers reflect spec', () async {
      final s = await StorageService.create();
      await s.setCoins(10000);
      final econ = EconomyService(s);
      expect(econ.fireCooldownMultiplier(), 1);
      expect(econ.maxLivesBonus(), 0);
      for (var i = 0; i < 4; i++) {
        await econ.buyUpgrade(UpgradeKind.fireRate);
      }
      expect(econ.fireCooldownMultiplier(), closeTo(0.5, 0.001));
      for (var i = 0; i < 4; i++) {
        await econ.buyUpgrade(UpgradeKind.maxLives);
      }
      expect(econ.maxLivesBonus(), 2);
      for (var i = 0; i < 4; i++) {
        await econ.buyUpgrade(UpgradeKind.moveSpeed);
      }
      expect(econ.moveSpeedMultiplier(), closeTo(1.3, 0.001));
    });
  });
}
