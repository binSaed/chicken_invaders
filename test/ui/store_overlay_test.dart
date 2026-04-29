import 'package:chicken_invaders/models/upgrade.dart';
import 'package:chicken_invaders/services/economy_service.dart';
import 'package:chicken_invaders/services/storage_service.dart';
import 'package:chicken_invaders/ui/overlays/store_overlay.dart';
import 'package:chicken_invaders/ui/widgets/arcade_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Buy fire-rate upgrade decrements coin balance',
      (tester) async {
    final s = await StorageService.create();
    await s.setCoins(500);
    final econ = EconomyService(s);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 600,
            child: StoreOverlay(economy: econ, onClose: () {}),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('store_coin_balance')), findsOneWidget);
    expect(find.text('¤ 500'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('store_buy_button_fire_rate')));
    await tester.pump();
    expect(econ.coins, 400);
    expect(econ.upgradeTier(UpgradeKind.fireRate), 2);
  });

  testWidgets('Buy buttons are disabled when broke', (tester) async {
    final s = await StorageService.create();
    final econ = EconomyService(s);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 600,
            child: StoreOverlay(economy: econ, onClose: () {}),
          ),
        ),
      ),
    );
    final btn = tester.widget<ArcadeButton>(
      find.byKey(const ValueKey('store_buy_button_fire_rate')),
    );
    expect(btn.enabled, false);
  });
}

