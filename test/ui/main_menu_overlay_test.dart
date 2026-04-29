import 'package:chicken_invaders/ui/overlays/main_menu_overlay.dart';
import 'package:chicken_invaders/ui/widgets/arcade_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool endless}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MainMenuOverlay(
            coins: 1234,
            endlessUnlocked: endless,
            onPlay: () {},
            onEndless: () {},
            onStore: () {},
            onSettings: () {},
            onHighScores: () {},
          ),
        ),
      ),
    );
  }

  testWidgets('Endless button is disabled until unlocked', (tester) async {
    await pump(tester, endless: false);
    final button = tester.widget<ArcadeButton>(
      find.byKey(const ValueKey('main_menu_endless_button')),
    );
    expect(button.enabled, false);

    await pump(tester, endless: true);
    final unlocked = tester.widget<ArcadeButton>(
      find.byKey(const ValueKey('main_menu_endless_button')),
    );
    expect(unlocked.enabled, true);
  });

  testWidgets('Coin counter shows the supplied balance', (tester) async {
    await pump(tester, endless: false);
    expect(find.text('¤ 1234'), findsOneWidget);
  });
}
