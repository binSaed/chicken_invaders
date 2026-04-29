import 'package:chicken_invaders/models/settings.dart';
import 'package:chicken_invaders/ui/overlays/settings_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('changing the mute toggle emits a new settings object',
      (tester) async {
    GameSettings? captured;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsOverlay(
            initial: GameSettings(),
            onClose: () {},
            onChanged: (s) => captured = s,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('settings_mute_toggle')));
    await tester.pump();
    expect(captured, isNotNull);
    expect(captured!.muted, true);
  });
}
