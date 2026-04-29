import 'package:chicken_invaders/game/game_config.dart';
import 'package:chicken_invaders/models/upgrade.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Upgrade tables', () {
    test('costForTier matches spec', () {
      expect(costForTier(1), 0);
      expect(costForTier(2), 100);
      expect(costForTier(3), 250);
      expect(costForTier(4), 500);
      expect(costForTier(5), 1000);
      expect(costForTier(6), 0);
    });

    test('total cost to max all tracks is 7,400', () {
      expect(totalCostToMaxAll(), 7400);
    });

    test('max-lives bonus is stepped', () {
      expect(maxLivesBonusForTier(1), 0);
      expect(maxLivesBonusForTier(2), 0);
      expect(maxLivesBonusForTier(3), 1);
      expect(maxLivesBonusForTier(4), 1);
      expect(maxLivesBonusForTier(5), 2);
    });

    test('upgrade kind round-trips through string', () {
      for (final kind in UpgradeKind.values) {
        expect(upgradeKindFromString(upgradeKindToString(kind)), kind);
      }
    });

    test('config table aligns with the spec', () {
      expect(GameConfig.upgradeTierCosts, [0, 100, 250, 500, 1000]);
    });
  });
}
