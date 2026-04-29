import 'package:chicken_invaders/game/game_config.dart';
import 'package:chicken_invaders/models/cosmetic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cosmetic table', () {
    test('non-default cosmetics are flat 500 coins', () {
      for (final spec in kCosmetics.values) {
        if (spec.defaultUnlocked) continue;
        expect(spec.cost, GameConfig.cosmeticPrice);
      }
    });

    test('exactly one default per slot', () {
      final shipDefaults =
          kCosmetics.values.where((c) => c.slot == CosmeticSlot.ship && c.defaultUnlocked);
      final bulletDefaults =
          kCosmetics.values.where((c) => c.slot == CosmeticSlot.bullet && c.defaultUnlocked);
      expect(shipDefaults.length, 1);
      expect(bulletDefaults.length, 1);
    });

    test('kind round-trips through string', () {
      for (final kind in CosmeticKind.values) {
        expect(cosmeticKindFromString(cosmeticKindToString(kind)), kind);
      }
    });

    test('slot round-trips through string', () {
      for (final slot in CosmeticSlot.values) {
        expect(cosmeticSlotFromString(cosmeticSlotToString(slot)), slot);
      }
    });
  });
}
